import SwiftUI
import WidgetKit

@main
struct WorkBoundWidgetBundle: WidgetBundle {
    var body: some Widget {
        WorkBoundStatusWidget()
        WorkTimerLiveActivity()
    }
}
