import AppIntents

public struct ClockIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Часы"
    public static var description = IntentDescription("Крупные, строка или тонкие.")

    @Parameter(title: "Лицо", default: .giant) public var look: ClockLook
    @Parameter(title: "Цвет", default: .chalk) public var ink: Ink

    public init() {}
}

public struct DayIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Дата"
    public static var description = IntentDescription("Число и день недели.")

    @Parameter(title: "Цвет", default: .chalk) public var ink: Ink

    public init() {}
}

public struct MonthIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Месяц"
    public static var description = IntentDescription("Сетка текущего месяца.")

    @Parameter(title: "Цвет", default: .fog) public var ink: Ink

    public init() {}
}

public struct WeatherIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Погода"
    public static var description = IntentDescription("Город и температура.")

    @Parameter(title: "Город", default: "Москва") public var city: String
    @Parameter(title: "Цвет", default: .sea) public var ink: Ink

    public init() {}
}

public struct BatteryIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Заряд"
    public static var description = IntentDescription("Кольцо или цифры. Обновляется ступеньками.")

    @Parameter(title: "Вид", default: .ring) public var look: BatteryLook
    @Parameter(title: "Цвет", default: .moss) public var ink: Ink

    public init() {}
}

public struct CountdownIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Отсчёт"
    public static var description = IntentDescription("Сколько осталось до даты.")

    @Parameter(title: "Название", default: "До даты") public var titleText: String
    @Parameter(title: "Дата") public var when: Date?
    @Parameter(title: "Цвет", default: .ember) public var ink: Ink

    public init() {}
}

public struct NoteIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Заметка"
    public static var description = IntentDescription("Свой текст на экране.")

    @Parameter(title: "Текст", default: "Напиши своё") public var text: String
    @Parameter(title: "Цвет", default: .fog) public var ink: Ink

    public init() {}
}

public struct PhotoIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Фото"
    public static var description = IntentDescription("Один из трёх слотов, выбранных в приложении.")

    @Parameter(title: "Слот", default: .one) public var slot: PhotoSlotChoice
    @Parameter(title: "Цвет", default: .chalk) public var ink: Ink

    public init() {}
}
