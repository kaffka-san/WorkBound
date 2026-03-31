import ActivityKit
import SwiftUI
import WidgetKit
import WorkBoundShared

/// Lilac live activity — compact Dynamic Island stays narrow; lock screen matches app palette.
struct WorkTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkTimerAttributes.self) { context in
            lockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WORKBOUND")
                            .font(.system(size: 10, weight: .heavy, design: .default))
                            .tracking(1.2)
                            .foregroundStyle(WorkBoundAppearance.liveActivityMutedText)
                        Text(context.state.isOvertime ? "OVERTIME" : "WORKDAY")
                            .font(.system(.subheadline, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(lilacChip)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("LEAVE")
                            .font(.system(size: 9, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveActivityMutedText)
                        Text(context.state.endDate, style: .time)
                            .font(.system(.title3, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .background(lilacChip)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isOvertime {
                        Text("PAST GOAL")
                            .font(.system(.title3, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(lilacChip)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 40, weight: .black, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.3)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity)
                            .background(lilacChip)
                    }
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                    .frame(width: 22, height: 22)
                    .background(Capsule().fill(WorkBoundAppearance.liveActivityBackground.opacity(0.55)))
            } compactTrailing: {
                Group {
                    if context.state.isOvertime {
                        Text("OT")
                            .font(.system(size: 11, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 11, weight: .black, design: .default))
                            .monospacedDigit()
                            .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(WorkBoundAppearance.liveActivityBackground.opacity(0.55)))
            } minimal: {
                Circle()
                    .fill(WorkBoundAppearance.purpleAccent)
                    .frame(width: 7, height: 7)
            }
        }
    }

    private var lilacChip: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        WorkBoundAppearance.liveActivityBackgroundSecondary.opacity(0.95),
                        WorkBoundAppearance.liveActivityBackground.opacity(0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<WorkTimerAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("WORKBOUND")
                    .font(.system(size: 11, weight: .heavy, design: .default))
                    .tracking(1.6)
                    .foregroundStyle(WorkBoundAppearance.liveActivityMutedText)
                Spacer()
            }

            if context.state.isOvertime {
                Text("OVERTIME")
                    .font(.system(.caption, design: .default).weight(.heavy))
                    .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                Text("Past your planned end")
                    .font(.system(.title2, design: .default).weight(.black))
                    .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
            } else {
                Text("TIME LEFT")
                    .font(.system(size: 10, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveActivityMutedText)
                Text(context.state.endDate, style: .timer)
                    .font(.system(size: 52, weight: .black, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
                    .monospacedDigit()
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
            }

            HStack {
                Text("END")
                    .font(.system(size: 9, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveActivityMutedText)
                Spacer()
                Text(context.state.endDate, style: .time)
                    .font(.system(.title3, design: .default).weight(.black))
                    .foregroundStyle(WorkBoundAppearance.liveActivityPrimaryText)
            }
            .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            WorkBoundAppearance.liveActivityBackgroundSecondary,
                            WorkBoundAppearance.liveActivityBackground
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(WorkBoundAppearance.purpleAccent.opacity(0.4), lineWidth: 1)
        }
    }
}
