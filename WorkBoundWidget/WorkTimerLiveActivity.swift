import ActivityKit
import SwiftUI
import WidgetKit
import WorkBoundShared

/// Live Activity UI tuned for Liquid Glass: opaque “chips”, dark text, no washed-out pastels on glass.
struct WorkTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkTimerAttributes.self) { context in
            lockScreenCard(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("WorkBound")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                        Text(context.state.isOvertime ? "Overtime" : "Time left today")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(WorkBoundAppearance.liveSurface)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 6) {
                        Text("Leave by")
                            .font(.system(.caption2, design: .rounded).weight(.medium))
                            .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                        Text(context.state.endDate, style: .time)
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .background {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(WorkBoundAppearance.liveSurface)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isOvertime {
                        Text("Past your 8h goal")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 18)
                            .frame(maxWidth: .infinity)
                            .background {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(WorkBoundAppearance.liveSurfaceStrong)
                            }
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity)
                            .background {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(WorkBoundAppearance.liveSurfaceStrong)
                            }
                    }
                }
            } compactLeading: {
                Image(systemName: "heart.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                    .frame(width: 32, height: 24)
                    .background {
                        Capsule()
                            .fill(WorkBoundAppearance.liveSurfaceStrong)
                    }
            } compactTrailing: {
                Group {
                    if context.state.isOvertime {
                        Text("OT")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background {
                    Capsule()
                        .fill(WorkBoundAppearance.liveSurfaceStrong)
                }
            } minimal: {
                Image(systemName: "timer")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
            }
        }
    }

    @ViewBuilder
    private func lockScreenCard(context: ActivityViewContext<WorkTimerAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                Text("WorkBound")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                Spacer(minLength: 0)
            }

            if context.state.isOvertime {
                Text("Overtime")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                Text("Past your planned end")
                    .font(.system(.title, design: .rounded).weight(.heavy))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
            } else {
                Text("Time left")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                Text(context.state.endDate, style: .timer)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
            }

            HStack {
                Text("End")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                Spacer()
                Text(context.state.endDate, style: .time)
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
            }
            .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(WorkBoundAppearance.liveSurfaceStrong)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(WorkBoundAppearance.accentDeep.opacity(0.22), lineWidth: 1.5)
        }
    }
}
