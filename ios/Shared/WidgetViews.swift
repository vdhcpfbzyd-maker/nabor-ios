import AppIntents
import SwiftUI
import UIKit
import WidgetKit

struct ClockEntry: TimelineEntry {
    let date: Date
    let look: ClockLook
    let ink: Ink
}

struct ClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: .now, look: .giant, ink: .chalk)
    }
    func recommendations() -> [AppIntentRecommendation<ClockIntent>] {
        [AppIntentRecommendation(intent: ClockIntent(), description: "Часы")]
    }
    func snapshot(for configuration: ClockIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: .now, look: configuration.look, ink: configuration.ink)
    }
    func timeline(for configuration: ClockIntent, in context: Context) async -> Timeline<ClockEntry> {
        let entry = ClockEntry(date: .now, look: configuration.look, ink: configuration.ink)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(30 * 60)))
    }
}

struct ClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "clock", intent: ClockIntent.self, provider: ClockProvider()) { entry in
            ClockFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Часы")
        .description("Крупные, строка или тонкие.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct ClockFaceView: View {
    let entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let size: CGFloat = family == .systemSmall ? 34 : (family == .systemMedium ? 56 : 86)
        let weight: Font.Weight = entry.look == .thin ? .ultraLight : .semibold
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.date, style: .time)
                .font(.system(size: size, weight: weight, design: .rounded))
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .unredacted()
            if entry.look == .line {
                Text(entry.date, style: .date)
                    .font(.system(size: family == .systemSmall ? 12 : 16, weight: .medium))
                    .lineLimit(1)
                    .unredacted()
            }
        }
        .foregroundStyle(entry.ink.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .unredacted()
    }
}

struct DayEntry: TimelineEntry {
    let date: Date
    let ink: Ink
}

struct DayProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: .now, ink: .chalk) }
    func recommendations() -> [AppIntentRecommendation<DayIntent>] {
        [AppIntentRecommendation(intent: DayIntent(), description: "Дата")]
    }
    func snapshot(for configuration: DayIntent, in context: Context) async -> DayEntry {
        DayEntry(date: .now, ink: configuration.ink)
    }
    func timeline(for configuration: DayIntent, in context: Context) async -> Timeline<DayEntry> {
        let days = (0..<8).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Calendar.current.startOfDay(for: .now)) }
        let entries = days.map { DayEntry(date: $0, ink: configuration.ink) }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "day", intent: DayIntent.self, provider: DayProvider()) { entry in
            DayFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Дата")
        .description("Число и день недели.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct DayFaceView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let day = Calendar.current.component(.day, from: entry.date)
        VStack(alignment: .leading, spacing: 2) {
            Text("\(day)")
                .font(.system(size: family == .systemSmall ? 64 : 92, weight: .light, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(entry.date.formatted(.dateTime.weekday(.wide).locale(Locale(identifier: "ru_RU"))))
                .font(.system(size: family == .systemSmall ? 14 : 20, weight: .medium))
                .lineLimit(1)
            Text(entry.date.formatted(.dateTime.month(.wide).locale(Locale(identifier: "ru_RU"))))
                .font(.system(size: 13, weight: .regular))
                .opacity(0.7)
        }
        .foregroundStyle(entry.ink.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct MonthEntry: TimelineEntry {
    let date: Date
    let ink: Ink
}

struct MonthProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> MonthEntry { MonthEntry(date: .now, ink: .fog) }
    func recommendations() -> [AppIntentRecommendation<MonthIntent>] {
        [AppIntentRecommendation(intent: MonthIntent(), description: "Месяц")]
    }
    func snapshot(for configuration: MonthIntent, in context: Context) async -> MonthEntry {
        MonthEntry(date: .now, ink: configuration.ink)
    }
    func timeline(for configuration: MonthIntent, in context: Context) async -> Timeline<MonthEntry> {
        let days = (0..<8).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Calendar.current.startOfDay(for: .now)) }
        return Timeline(entries: days.map { MonthEntry(date: $0, ink: configuration.ink) }, policy: .atEnd)
    }
}

struct MonthWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "month", intent: MonthIntent.self, provider: MonthProvider()) { entry in
            MonthFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Месяц")
        .description("Сетка текущего месяца.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct MonthFaceView: View {
    let entry: MonthEntry

    var body: some View {
        let cal = Calendar.current
        let title = entry.date.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "ru_RU")))
        VStack(alignment: .leading, spacing: 8) {
            Text(title.prefix(1).uppercased() + title.dropFirst())
                .font(.system(size: 15, weight: .semibold))
            HStack(spacing: 0) {
                ForEach(["пн", "вт", "ср", "чт", "пт", "сб", "вс"], id: \.self) { mark in
                    Text(mark).frame(maxWidth: .infinity)
                }
            }
            .font(.system(size: 10, weight: .medium))
            .opacity(0.55)
            VStack(spacing: 3) {
                let rows = monthRows(entry.date)
                ForEach(rows.indices, id: \.self) { index in
                    HStack(spacing: 0) {
                        ForEach(0..<7, id: \.self) { column in
                            dayCell(rows[index][column], today: cal.component(.day, from: entry.date))
                        }
                    }
                }
            }
        }
        .foregroundStyle(entry.ink.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func dayCell(_ day: Int?, today: Int) -> some View {
        ZStack {
            if day == today {
                Circle().fill(entry.ink.foreground.opacity(0.18))
            }
            Text(day.map(String.init) ?? "")
                .font(.system(size: 12, weight: day == today ? .bold : .regular))
        }
        .frame(maxWidth: .infinity, minHeight: 18)
    }

    private func monthRows(_ date: Date) -> [[Int?]] {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: date),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: date))
        else { return [] }
        let weekday = cal.component(.weekday, from: first)
        let lead = (weekday + 5) % 7
        var cells: [Int?] = Array(repeating: nil, count: lead)
        cells.append(contentsOf: range.map { Optional($0) })
        while cells.count % 7 != 0 { cells.append(nil) }
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }
}

struct WeatherEntry: TimelineEntry {
    let date: Date
    let ink: Ink
    let snapshot: WeatherSnapshot
}

struct WeatherProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: .now, ink: .sea, snapshot: WeatherSnapshot(city: "Москва", temp: 0, low: -3, high: 2, code: 3))
    }
    func recommendations() -> [AppIntentRecommendation<WeatherIntent>] {
        [AppIntentRecommendation(intent: WeatherIntent(), description: "Погода")]
    }
    func snapshot(for configuration: WeatherIntent, in context: Context) async -> WeatherEntry {
        let snap = context.isPreview ? placeholder(in: context).snapshot : await WeatherClient.load(city: configuration.city)
        return WeatherEntry(date: .now, ink: configuration.ink, snapshot: snap)
    }
    func timeline(for configuration: WeatherIntent, in context: Context) async -> Timeline<WeatherEntry> {
        let snap = await WeatherClient.load(city: configuration.city)
        let entry = WeatherEntry(date: .now, ink: configuration.ink, snapshot: snap)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(30 * 60)))
    }
}

struct WeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "weather", intent: WeatherIntent.self, provider: WeatherProvider()) { entry in
            WeatherFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Погода")
        .description("Город пишется в изменении виджета.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WeatherFaceView: View {
    let entry: WeatherEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let snap = entry.snapshot
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: WeatherClient.symbol(for: snap.code))
                    .font(.system(size: family == .systemSmall ? 22 : 28, weight: .light))
                Spacer()
                Text(WeatherClient.phrase(for: snap.code))
                    .font(.system(size: 12, weight: .medium))
                    .opacity(0.75)
            }
            Text(snap.temp.map { "\($0)°" } ?? "—")
                .font(.system(size: family == .systemSmall ? 42 : 56, weight: .light, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(snap.city.isEmpty ? "Город" : snap.city)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(1)
            if family != .systemSmall, let low = snap.low, let high = snap.high {
                Text("\(low)°  /  \(high)°")
                    .font(.system(size: 13, weight: .regular))
                    .opacity(0.7)
            }
        }
        .foregroundStyle(entry.ink.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct BatteryEntry: TimelineEntry {
    let date: Date
    let look: BatteryLook
    let ink: Ink
    let percent: Int?
}

struct BatteryProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> BatteryEntry {
        BatteryEntry(date: .now, look: .ring, ink: .moss, percent: 76)
    }
    func recommendations() -> [AppIntentRecommendation<BatteryIntent>] {
        [AppIntentRecommendation(intent: BatteryIntent(), description: "Заряд")]
    }
    func snapshot(for configuration: BatteryIntent, in context: Context) async -> BatteryEntry {
        let percent = await readPercent()
        return BatteryEntry(date: .now, look: configuration.look, ink: configuration.ink, percent: percent)
    }
    func timeline(for configuration: BatteryIntent, in context: Context) async -> Timeline<BatteryEntry> {
        let percent = await readPercent()
        let entry = BatteryEntry(date: .now, look: configuration.look, ink: configuration.ink, percent: percent)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(20 * 60)))
    }

    @MainActor
    private func readPercent() -> Int? {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        let level = device.batteryLevel
        guard level >= 0 else { return nil }
        return Int((level * 100).rounded())
    }
}

struct BatteryWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "battery", intent: BatteryIntent.self, provider: BatteryProvider()) { entry in
            BatteryFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Заряд")
        .description("Кольцо или цифры. Не каждую минуту.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct BatteryFaceView: View {
    let entry: BatteryEntry

    var body: some View {
        let value = entry.percent
        Group {
            if entry.look == .digits {
                VStack(alignment: .leading, spacing: 4) {
                    Text(value.map { "\($0)" } ?? "—")
                        .font(.system(size: 64, weight: .light, design: .rounded))
                        .minimumScaleFactor(0.5)
                    Text("заряд")
                        .font(.system(size: 14, weight: .medium))
                        .opacity(0.7)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                ZStack {
                    Circle().stroke(entry.ink.foreground.opacity(0.18), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: CGFloat(value ?? 0) / 100)
                        .stroke(entry.ink.foreground, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(value.map { "\($0)" } ?? "—")
                        .font(.system(size: 28, weight: .medium, design: .rounded))
                }
                .padding(8)
            }
        }
        .foregroundStyle(entry.ink.foreground)
    }
}

struct CountdownEntry: TimelineEntry {
    let date: Date
    let titleText: String
    let when: Date?
    let ink: Ink
}

struct CountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: .now, titleText: "До даты", when: Date().addingTimeInterval(86400 * 12), ink: .ember)
    }
    func recommendations() -> [AppIntentRecommendation<CountdownIntent>] {
        [AppIntentRecommendation(intent: CountdownIntent(), description: "Отсчёт")]
    }
    func snapshot(for configuration: CountdownIntent, in context: Context) async -> CountdownEntry {
        CountdownEntry(date: .now, titleText: configuration.titleText, when: configuration.when, ink: configuration.ink)
    }
    func timeline(for configuration: CountdownIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let entry = CountdownEntry(date: .now, titleText: configuration.titleText, when: configuration.when, ink: configuration.ink)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(6 * 60 * 60)))
    }
}

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "countdown", intent: CountdownIntent.self, provider: CountdownProvider()) { entry in
            CountdownFaceView(entry: entry)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Отсчёт")
        .description("Название и дата в изменении виджета.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct CountdownFaceView: View {
    let entry: CountdownEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.titleText.isEmpty ? "До даты" : entry.titleText)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(2)
                .opacity(0.75)
            if let when = entry.when {
                Text(when, style: .relative)
                    .font(.system(size: 28, weight: .light, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(2)
                    .unredacted()
            } else {
                Text("Поставь дату")
                    .font(.system(size: 22, weight: .light))
            }
        }
        .foregroundStyle(entry.ink.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .unredacted()
    }
}

struct NoteEntry: TimelineEntry {
    let date: Date
    let text: String
    let ink: Ink
}

struct NoteProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(date: .now, text: "Напиши своё", ink: .fog)
    }
    func recommendations() -> [AppIntentRecommendation<NoteIntent>] {
        [AppIntentRecommendation(intent: NoteIntent(), description: "Заметка")]
    }
    func snapshot(for configuration: NoteIntent, in context: Context) async -> NoteEntry {
        NoteEntry(date: .now, text: configuration.text, ink: configuration.ink)
    }
    func timeline(for configuration: NoteIntent, in context: Context) async -> Timeline<NoteEntry> {
        let entry = NoteEntry(date: .now, text: configuration.text, ink: configuration.ink)
        return Timeline(entries: [entry], policy: .never)
    }
}

struct NoteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "note", intent: NoteIntent.self, provider: NoteProvider()) { entry in
            NoteFaceView(text: entry.text, ink: entry.ink)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Заметка")
        .description("Свой текст. Меняется в виджете.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct NoteFaceView: View {
    let text: String
    let ink: Ink
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Text(text.isEmpty ? "Напиши своё" : text)
            .font(.system(size: family == .systemLarge ? 28 : 18, weight: .medium, design: .rounded))
            .minimumScaleFactor(0.6)
            .lineLimit(family == .systemSmall ? 4 : 8)
            .foregroundStyle(ink.foreground)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct PhotoEntry: TimelineEntry {
    let date: Date
    let slot: Int
    let ink: Ink
}

struct PhotoProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> PhotoEntry { PhotoEntry(date: .now, slot: 1, ink: .chalk) }
    func recommendations() -> [AppIntentRecommendation<PhotoIntent>] {
        [AppIntentRecommendation(intent: PhotoIntent(), description: "Фото")]
    }
    func snapshot(for configuration: PhotoIntent, in context: Context) async -> PhotoEntry {
        PhotoEntry(date: .now, slot: configuration.slot.rawValue, ink: configuration.ink)
    }
    func timeline(for configuration: PhotoIntent, in context: Context) async -> Timeline<PhotoEntry> {
        let entry = PhotoEntry(date: .now, slot: configuration.slot.rawValue, ink: configuration.ink)
        return Timeline(entries: [entry], policy: .never)
    }
}

struct PhotoWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "photo", intent: PhotoIntent.self, provider: PhotoProvider()) { entry in
            PhotoFaceView(slot: entry.slot, ink: entry.ink)
                .containerBackground(entry.ink.background, for: .widget)
        }
        .configurationDisplayName("Фото")
        .description("Слот выбирается здесь, снимок — в приложении.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

struct PhotoFaceView: View {
    let slot: Int
    let ink: Ink

    var body: some View {
        if let image = PhotoStore.load(slot: slot) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            VStack(spacing: 8) {
                Image(systemName: "photo")
                    .font(.system(size: 28, weight: .light))
                Text("Фото \(slot)\nв приложении")
                    .font(.system(size: 13, weight: .medium))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(ink.foreground)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
