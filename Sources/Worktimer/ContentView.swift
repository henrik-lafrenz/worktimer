import SwiftUI

struct ContentView: View {
    @State private var elapsed: TimeInterval = 0
    @State private var startDate: Date? = nil

    private var isRunning: Bool { startDate != nil }

    var body: some View {
        VStack(spacing: 0) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let total = currentTotal(at: context.date)

                Text(total.stopwatchFormatted)
                    .font(.system(size: 64, weight: .thin, design: .monospaced))
                    .monospacedDigit()
                    .padding(.vertical, 24)
            }

            HStack(spacing: 24) {
                Button("Reset") {
                    reset()
                }
                .buttonStyle(CircleButtonStyle(color: .gray))
                .disabled(isRunning || elapsed == 0)

                Button(isRunning ? "Stop" : "Start") {
                    isRunning ? stop() : start()
                }
                .buttonStyle(CircleButtonStyle(color: isRunning ? .red : .green))
            }
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .frame(minWidth: 280, minHeight: 180)
    }

    private func currentTotal(at date: Date) -> TimeInterval {
        elapsed + (startDate.map { date.timeIntervalSince($0) } ?? 0)
    }

    private func start() {
        startDate = Date()
    }

    private func stop() {
        elapsed += startDate.map { Date().timeIntervalSince($0) } ?? 0
        startDate = nil
    }

    private func reset() {
        elapsed = 0
    }
}

struct CircleButtonStyle: ButtonStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .medium))
            .frame(width: 72, height: 72)
            .background(color.opacity(configuration.isPressed ? 0.5 : 0.2))
            .foregroundStyle(color)
            .clipShape(Circle())
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
