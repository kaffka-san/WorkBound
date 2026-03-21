import ActivityKit
import SwiftUI
import WidgetKit
import WorkBoundShared

/// TASK TIMER style: solid black panels, white type, violet accents — readable on Liquid Glass.
struct WorkTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkTimerAttributes.self) { context in
            lockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("WORKBOUND")
                            .font(.system(size: 11, weight: .heavy, design: .default))
                            .tracking(1.5)
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackMuted)
                        Text(context.state.isOvertime ? "OVERTIME" : "WORKDAY")
                            .font(.system(.subheadline, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(blackChip)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("LEAVE")
                            .font(.system(size: 10, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackMuted)
                        Text(context.state.endDate, style: .time)
                            .font(.system(.title3, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .background(blackChip)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isOvertime {
                        Text("PAST GOAL")
                            .font(.system(.title2, design: .default).weight(.heavy))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(blackChip)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 38, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.35)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity)
                            .background(blackChip)
                    }
                }
            } compactLeading: {
                Text("WB")
                    .font(.system(size: 11, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(WorkBoundAppearance.liveBackground))
            } compactTrailing: {
                Group {
                    if context.state.isOvertime {
                        Text("OT")
                            .font(.system(size: 12, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 12, weight: .heavy, design: .default))
                            .monospacedDigit()
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(WorkBoundAppearance.liveBackground))
            } minimal: {
                Circle()
                    .fill(WorkBoundAppearance.purpleAccent)
                    .frame(width: 8, height: 8)
            }
        }
    }

    private var blackChip: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(WorkBoundAppearance.liveBackground)
    }

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<WorkTimerAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("WORKBOUND")
                    .font(.system(size: 12, weight: .heavy, design: .default))
                    .tracking(2)
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackMuted)
                Spacer()
            }

            if context.state.isOvertime {
                Text("OVERTIME")
                    .font(.system(.caption, design: .default).weight(.heavy))
                    .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                Text("Past your planned end")
                    .font(.system(.title2, design: .default).weight(.heavy))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
            } else {
                Text("TIME LEFT")
                    .font(.system(size: 11, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackMuted)
                Text(context.state.endDate, style: .timer)
                    .font(.system(size: 44, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
            }

            HStack {
                Text("END")
                    .font(.system(size: 10, weight: .heavy, design: .default))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackMuted)
                Spacer()
                Text(context.state.endDate, style: .time)
                    .font(.system(.body, design: .default).weight(.heavy))
                    .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
            }
            .padding(.top, 4)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(0..<5, id: \.self) { i in
                    let h: CGFloat = [0.4, 0.7, 0.5, 0.95, 0.55][i]
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(i % 2 == 0 ? WorkBoundAppearance.purpleBarLight : WorkBoundAppearance.purpleBarDark)
                        .frame(width: 14, height: 36 * h)
                }
            }
            .padding(.top, 6)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(WorkBoundAppearance.liveBackground)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(WorkBoundAppearance.purpleAccent.opacity(0.35), lineWidth: 1)
        }
    }
}
