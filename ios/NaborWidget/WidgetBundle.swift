import SwiftUI
import WidgetKit

@main
struct NaborWidgetBundle: WidgetBundle {
    var body: some Widget {
        KitClockWidget()
        KitAnalogWidget()
        KitCalendarWidget()
        KitCountdownWidget()
        KitWeatherWidget()
        KitBatteryWidget()
        KitNotesWidget()
        KitQuoteWidget()
        KitHabitWidget()
        KitTodoWidget()
        KitWaterWidget()
        KitFitnessWidget()
    }
}
