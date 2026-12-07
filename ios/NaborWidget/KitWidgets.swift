import SwiftUI
import UIKit
import WidgetKit
import WidgetDevelopmentKit

private typealias WDKClock = WidgetDevelopmentKit.ClockWidget
private typealias WDKCalendar = WidgetDevelopmentKit.CalendarWidget
private typealias WDKCountdown = WidgetDevelopmentKit.CountdownWidget
private typealias WDKWeather = WidgetDevelopmentKit.WeatherWidget
private typealias WDKBattery = WidgetDevelopmentKit.BatteryWidget
private typealias WDKNotes = WidgetDevelopmentKit.NotesWidget
private typealias WDKQuote = WidgetDevelopmentKit.QuoteWidget
private typealias WDKHabits = WidgetDevelopmentKit.HabitTrackerWidget
private typealias WDKTodo = WidgetDevelopmentKit.TodoWidget
private typealias WDKWater = WidgetDevelopmentKit.WaterTrackerWidget
private typealias WDKFitness = WidgetDevelopmentKit.FitnessWidget

private struct KitClockEntry: TimelineEntry {
    let date: Date
}

private struct KitClockProvider: WidgetKit.TimelineProvider {
    func placeholder(in context: Context) -> KitClockEntry { KitClockEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (KitClockEntry) -> Void) {
        completion(KitClockEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KitClockEntry>) -> Void) {
        let start = Calendar.current.dateInterval(of: .minute, for: .now)?.start ?? .now
        let entries = (0..<60).compactMap { offset -> KitClockEntry? in
            guard let date = Calendar.current.date(byAdding: .minute, value: offset, to: start) else { return nil }
            return KitClockEntry(date: date)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct KitClockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.clock", provider: KitClockProvider()) { entry in
            WDKClock(date: entry.date, style: .digital, showSeconds: false)
        }
        .configurationDisplayName("Часы")
        .description("Цифровые, из WidgetDevelopmentKit.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct KitAnalogWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.analog", provider: KitClockProvider()) { entry in
            WDKClock(date: entry.date, style: .analog, showSeconds: false)
        }
        .configurationDisplayName("Циферблат")
        .description("Стрелки, из WidgetDevelopmentKit.")
        .supportedFamilies([.systemSmall])
    }
}

private struct KitDateEntry: TimelineEntry { let date: Date }

private struct KitDateProvider: WidgetKit.TimelineProvider {
    func placeholder(in context: Context) -> KitDateEntry { KitDateEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (KitDateEntry) -> Void) {
        completion(KitDateEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KitDateEntry>) -> Void) {
        let entry = KitDateEntry(date: .now)
        let next = Calendar.current.nextDate(
            after: .now,
            matching: DateComponents(hour: 0, minute: 1),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(60 * 60 * 12)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct KitCalendarWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.calendar", provider: KitDateProvider()) { entry in
            WDKCalendar(date: entry.date, events: [])
        }
        .configurationDisplayName("Дата")
        .description("День и месяц.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private let newYear = DateComponents(calendar: .current, year: 2027, month: 1, day: 1).date ?? Date().addingTimeInterval(86400 * 24)

struct KitCountdownWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.countdown", provider: KitClockProvider()) { entry in
            WDKCountdown(
                title: "Новый год",
                targetDate: newYear,
                referenceDate: entry.date,
                icon: "sparkles",
                accentColor: .orange
            )
        }
        .configurationDisplayName("Отсчёт")
        .description("До 1 января 2027.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct KitWeatherEntry: TimelineEntry {
    let date: Date
    let snap: WeatherSnapshot
}

private struct KitWeatherProvider: WidgetKit.TimelineProvider {
    func placeholder(in context: Context) -> KitWeatherEntry {
        KitWeatherEntry(date: .now, snap: WeatherSnapshot(city: "Москва", temp: 0, low: -4, high: 1, code: 3))
    }

    func getSnapshot(in context: Context, completion: @escaping (KitWeatherEntry) -> Void) {
        Task {
            let entry = KitWeatherEntry(date: .now, snap: await WeatherClient.load(city: "Москва"))
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KitWeatherEntry>) -> Void) {
        Task {
            let entry = KitWeatherEntry(date: .now, snap: await WeatherClient.load(city: "Москва"))
            completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(30 * 60))))
        }
    }
}

private func kitCondition(_ code: Int?) -> WDKWeather.Condition {
    switch code ?? -1 {
    case 0: return .sunny
    case 1, 2: return .partlyCloudy
    case 3: return .cloudy
    case 45, 48: return .foggy
    case 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82: return .rainy
    case 71, 73, 75, 77, 85, 86: return .snowy
    case 95, 96, 99: return .stormy
    default: return .cloudy
    }
}

struct KitWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.weather", provider: KitWeatherProvider()) { entry in
            WDKWeather(
                temperature: entry.snap.temp ?? 0,
                condition: kitCondition(entry.snap.code),
                location: entry.snap.city,
                high: entry.snap.high ?? entry.snap.temp ?? 0,
                low: entry.snap.low ?? entry.snap.temp ?? 0
            )
        }
        .configurationDisplayName("Погода")
        .description("Москва, Open-Meteo.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct KitBatteryEntry: TimelineEntry {
    let date: Date
    let level: Double
    let charging: Bool
}

private struct KitBatteryProvider: WidgetKit.TimelineProvider {
    func placeholder(in context: Context) -> KitBatteryEntry {
        KitBatteryEntry(date: .now, level: 0.76, charging: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (KitBatteryEntry) -> Void) {
        Task { completion(await current()) }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KitBatteryEntry>) -> Void) {
        Task {
            let entry = await current()
            completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(20 * 60))))
        }
    }

    private func current() async -> KitBatteryEntry {
        let reading = await MainActor.run { () -> (Double, Bool) in
            UIDevice.current.isBatteryMonitoringEnabled = true
            let raw = UIDevice.current.batteryLevel
            let level = raw < 0 ? 0 : Double(min(max(raw, 0), 1))
            let state = UIDevice.current.batteryState
            return (level, state == .charging || state == .full)
        }
        return KitBatteryEntry(date: .now, level: reading.0, charging: reading.1)
    }
}

struct KitBatteryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.battery", provider: KitBatteryProvider()) { entry in
            WDKBattery(devices: [
                WDKBattery.Device(name: "iPhone", icon: "iphone", batteryLevel: entry.level, isCharging: entry.charging)
            ])
        }
        .configurationDisplayName("Заряд")
        .description("Уровень батареи.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct KitStaticEntry: TimelineEntry { let date: Date }

private struct KitStaticProvider: WidgetKit.TimelineProvider {
    func placeholder(in context: Context) -> KitStaticEntry { KitStaticEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (KitStaticEntry) -> Void) {
        completion(KitStaticEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KitStaticEntry>) -> Void) {
        completion(Timeline(entries: [KitStaticEntry(date: .now)], policy: .never))
    }
}

struct KitNotesWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.notes", provider: KitStaticProvider()) { _ in
            WDKNotes(notes: [
                WDKNotes.Note(title: "Набор", preview: "Виджеты с экрана «Домой».", color: .yellow),
                WDKNotes.Note(title: "Погода", preview: "Город пока Москва.", color: .blue)
            ])
        }
        .configurationDisplayName("Заметки")
        .description("Две короткие заметки.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct KitQuoteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.quote", provider: KitStaticProvider()) { _ in
            WDKQuote(quote: "Тише едешь — дальше будешь.", author: "поговорка", category: "слово")
        }
        .configurationDisplayName("Цитата")
        .description("Короткая строка.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct KitHabitWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.habits", provider: KitStaticProvider()) { _ in
            WDKHabits(habits: [
                WDKHabits.Habit(name: "Вода", icon: "drop.fill", color: .cyan, completedDays: [true, true, false, true, true, false, true]),
                WDKHabits.Habit(name: "Сон", icon: "moon.fill", color: .indigo, completedDays: [true, false, true, true, false, true, false])
            ])
        }
        .configurationDisplayName("Привычки")
        .description("Сетка на неделю.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct KitTodoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.todo", provider: KitStaticProvider()) { _ in
            WDKTodo(tasks: [
                WDKTodo.Task(title: "Поставить виджет", isCompleted: true, priority: .low),
                WDKTodo.Task(title: "Проверить погоду", isCompleted: false, priority: .medium),
                WDKTodo.Task(title: "Заряд не на нуле", isCompleted: false, priority: .high)
            ], listName: "Дела")
        }
        .configurationDisplayName("Дела")
        .description("Короткий список.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct KitWaterWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.water", provider: KitStaticProvider()) { _ in
            WDKWater(currentIntake: 1250, dailyGoal: 2000, glassSize: 250)
        }
        .configurationDisplayName("Вода")
        .description("Пример: 1.25 из 2 литров.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct KitFitnessWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "kit.fitness", provider: KitStaticProvider()) { _ in
            WDKFitness(calories: 240, caloriesGoal: 500, exercise: 18, exerciseGoal: 30, standing: 8, standingGoal: 12)
        }
        .configurationDisplayName("Кольца")
        .description("Пример колец, не данные Здоровья.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
