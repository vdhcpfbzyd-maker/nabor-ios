import AppIntents

struct ClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Часы"
    static var description = IntentDescription("Крупные, строка или тонкие.")

    @Parameter(title: "Лицо", default: .giant) var look: ClockLook
    @Parameter(title: "Цвет", default: .chalk) var ink: Ink
}

struct DayIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Дата"
    static var description = IntentDescription("Число и день недели.")

    @Parameter(title: "Цвет", default: .chalk) var ink: Ink
}

struct MonthIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Месяц"
    static var description = IntentDescription("Сетка текущего месяца.")

    @Parameter(title: "Цвет", default: .fog) var ink: Ink
}

struct WeatherIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Погода"
    static var description = IntentDescription("Город и температура.")

    @Parameter(title: "Город", default: "Москва") var city: String
    @Parameter(title: "Цвет", default: .sea) var ink: Ink
}

struct BatteryIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Заряд"
    static var description = IntentDescription("Кольцо или цифры. Обновляется ступеньками.")

    @Parameter(title: "Вид", default: .ring) var look: BatteryLook
    @Parameter(title: "Цвет", default: .moss) var ink: Ink
}

struct CountdownIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Отсчёт"
    static var description = IntentDescription("Сколько осталось до даты.")

    @Parameter(title: "Название", default: "До даты") var titleText: String
    @Parameter(title: "Дата") var when: Date?
    @Parameter(title: "Цвет", default: .ember) var ink: Ink
}

struct NoteIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Заметка"
    static var description = IntentDescription("Свой текст на экране.")

    @Parameter(title: "Текст", default: "Напиши своё") var text: String
    @Parameter(title: "Цвет", default: .fog) var ink: Ink
}

struct PhotoIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Фото"
    static var description = IntentDescription("Один из трёх слотов, выбранных в приложении.")

    @Parameter(title: "Слот", default: .one) var slot: PhotoSlotChoice
    @Parameter(title: "Цвет", default: .chalk) var ink: Ink
}
