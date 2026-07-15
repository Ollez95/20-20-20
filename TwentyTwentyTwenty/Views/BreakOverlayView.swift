import SwiftUI

struct BreakOverlayView: View {
    @ObservedObject var engine: TimerEngine
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.82)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Image(systemName: "eye.fill")
                    .font(.system(size: 64, weight: .medium))
                    .foregroundStyle(.cyan)

                VStack(spacing: 10) {
                    Text("Give your eyes a break")
                        .font(.system(size: 38, weight: .semibold, design: .rounded))

                    Text("Look at something 20 feet (6 metres) away")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }

                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.18), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: max(0, 1 - engine.progress))
                        .stroke(.cyan, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))

                    Text(engine.formattedRemainingTime)
                        .font(.system(size: 34, weight: .medium, design: .monospaced))
                        .monospacedDigit()
                }
                .frame(width: 150, height: 150)

                Button("Skip Break", action: onSkip)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.cancelAction)
            }
            .foregroundStyle(.white)
            .padding(48)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Eye-rest break")
    }
}
