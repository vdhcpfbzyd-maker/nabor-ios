import AppIntents
import SwiftUI

public enum Ink: String, AppEnum {
    case chalk
    case fog
    case ember
    case moss
    case sea

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Цвет")
    public static var caseDisplayRepresentations: [Ink: DisplayRepresentation] = [
        .chalk: "Мел",
        .fog: "Туман",
        .ember: "Уголь",
        .moss: "Мох",
        .sea: "Море",
    ]

    public var background: Color {
        switch self {
        case .chalk: Color(red: 0.07, green: 0.07, blue: 0.08)
        case .fog: Color(red: 0.11, green: 0.12, blue: 0.15)
        case .ember: Color(red: 0.12, green: 0.08, blue: 0.07)
        case .moss: Color(red: 0.08, green: 0.11, blue: 0.09)
        case .sea: Color(red: 0.07, green: 0.10, blue: 0.13)
        }
    }

    public var foreground: Color {
        switch self {
        case .chalk: Color(red: 0.96, green: 0.95, blue: 0.92)
        case .fog: Color(red: 0.79, green: 0.82, blue: 0.86)
        case .ember: Color(red: 0.91, green: 0.63, blue: 0.56)
        case .moss: Color(red: 0.78, green: 0.84, blue: 0.72)
        case .sea: Color(red: 0.72, green: 0.82, blue: 0.89)
        }
    }
}

public enum ClockLook: String, AppEnum {
    case giant
    case line
    case thin

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Лицо")
    public static var caseDisplayRepresentations: [ClockLook: DisplayRepresentation] = [
        .giant: "Крупные",
        .line: "Строка",
        .thin: "Тонкие",
    ]
}

public enum BatteryLook: String, AppEnum {
    case ring
    case digits

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Вид")
    public static var caseDisplayRepresentations: [BatteryLook: DisplayRepresentation] = [
        .ring: "Кольцо",
        .digits: "Цифры",
    ]
}

public enum PhotoSlotChoice: Int, AppEnum {
    case one = 1
    case two = 2
    case three = 3

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Слот")
    public static var caseDisplayRepresentations: [PhotoSlotChoice: DisplayRepresentation] = [
        .one: "Фото 1",
        .two: "Фото 2",
        .three: "Фото 3",
    ]
}
