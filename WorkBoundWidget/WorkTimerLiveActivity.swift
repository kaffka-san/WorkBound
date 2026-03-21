import ActivityKit
import SwiftUI
import WidgetKit
import WorkBoundShared

struct WorkTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkTimerAttributes.self) { context in
            lockScreen(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WorkBound")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.textSecondary)
                        Text(context.state.isOvertime ? "Workday overtime" : "Workday ends in")
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.accentDeep)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Leave by")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.textSecondary)
                        Text(context.state.endDate, style: .time)
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.accentDeep)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isOvertime {
                        Text("Overtime")
                            .font(.system(.title3, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.overtime)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(.title2, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.accentDeep)
                            .monospacedDigit()
                    }
                }
            } compactLeading: {
                Image(systemName: "heart.fill")
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
            } compactTrailing: {
                if context.state.isOvertime {
                    Text("OT")
                        .font(.system(.caption2, design: .rounded).weight(.bold))
                        .foregroundStyle(WorkBoundAppearance.overtime)
                } else {
                    Text(context.state.endDate, style: .timer)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(WorkBoundAppearance.accentDeep)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
            }
        }
    }

    @ViewBuilder
    private func lockScreen(context: ActivityViewContext<WorkTimerAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                Text("WorkBound")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                Spacer()
            }
            .foregroundStyle(WorkBoundAppearance.textSecondary)
            Text(context.state.isOvertime ? "Workday overtime" : "Workday ends in")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(WorkBoundAppearance.accentDeep)
            if context.state.isOvertime {
                Text("Past your planned end")
                    .font(.system(.title2, design: .rounded).weight(.semibold))
                    .foregroundStyle(WorkBoundAppearance.overtime)
            } else {
                Text(context.state.endDate, style: .timer)
                    .font(.system(.title2, design: .rounded).weight(.semibold))
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                    .monospacedDigit()
            }
            HStack {
                Text("End time")
                Spacer()
                Text(context.state.endDate, style: .time)
            }
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(WorkBoundAppearance.textSecondary)
        }
        .padding()
        .activityBackgroundTint(WorkBoundAppearance.accent.opacity(0.22))
    }
}
