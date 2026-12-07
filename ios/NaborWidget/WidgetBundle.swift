import SwiftUI
import WidgetKit

@main
struct NaborWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        DayWidget()
        MonthWidget()
        WeatherWidget()
        BatteryWidget()
        CountdownWidget()
        NoteWidget()
        PhotoWidget()
    }
}
