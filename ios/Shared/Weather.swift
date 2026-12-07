import Foundation

struct WeatherSnapshot {
    var city: String
    var temp: Int?
    var low: Int?
    var high: Int?
    var code: Int?
}

enum WeatherClient {
    static func load(city: String) async -> WeatherSnapshot {
        let name = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return WeatherSnapshot(city: city) }
        guard let encoded = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let geoURL = URL(string: "https://geocoding-api.open-meteo.com/v1/search?count=1&language=ru&format=json&name=\(encoded)")
        else { return WeatherSnapshot(city: name) }

        do {
            let (geoData, _) = try await URLSession.shared.data(from: geoURL)
            let geo = try JSONDecoder().decode(GeoBody.self, from: geoData)
            guard let place = geo.results?.first else { return WeatherSnapshot(city: name) }
            var parts = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
            parts.queryItems = [
                URLQueryItem(name: "latitude", value: String(place.latitude)),
                URLQueryItem(name: "longitude", value: String(place.longitude)),
                URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
                URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
                URLQueryItem(name: "timezone", value: "auto"),
                URLQueryItem(name: "forecast_days", value: "1"),
            ]
            let (data, _) = try await URLSession.shared.data(from: parts.url!)
            let body = try JSONDecoder().decode(ForecastBody.self, from: data)
            return WeatherSnapshot(
                city: place.name,
                temp: Int(body.current.temperature_2m.rounded()),
                low: body.daily.temperature_2m_min.first.map { Int($0.rounded()) },
                high: body.daily.temperature_2m_max.first.map { Int($0.rounded()) },
                code: body.current.weather_code
            )
        } catch {
            return WeatherSnapshot(city: name)
        }
    }

    static func symbol(for code: Int?) -> String {
        switch code ?? -1 {
        case 0: return "sun.max"
        case 1, 2: return "cloud.sun"
        case 3: return "cloud"
        case 45, 48: return "cloud.fog"
        case 51, 53, 55, 56, 57: return "cloud.drizzle"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "cloud.rain"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow"
        case 95, 96, 99: return "cloud.bolt"
        default: return "cloud"
        }
    }

    static func phrase(for code: Int?) -> String {
        switch code ?? -1 {
        case 0: return "ясно"
        case 1, 2: return "переменная"
        case 3: return "пасмурно"
        case 45, 48: return "туман"
        case 51, 53, 55, 56, 57: return "морось"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "дождь"
        case 71, 73, 75, 77, 85, 86: return "снег"
        case 95, 96, 99: return "гроза"
        default: return "нет данных"
        }
    }
}

private struct GeoBody: Decodable {
    struct Place: Decodable {
        let name: String
        let latitude: Double
        let longitude: Double
    }
    let results: [Place]?
}

private struct ForecastBody: Decodable {
    struct Current: Decodable {
        let temperature_2m: Double
        let weather_code: Int
    }
    struct Daily: Decodable {
        let temperature_2m_max: [Double]
        let temperature_2m_min: [Double]
    }
    let current: Current
    let daily: Daily
}
