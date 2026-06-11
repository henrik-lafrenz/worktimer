import SwiftUI

private let shiftDuration: TimeInterval = 8 * 3600

struct ContentView: View {
    @State private var elapsed: TimeInterval = 0
    @State private var startDate: Date? = nil
    @State private var addingTime = false
    @State private var offsetInput = ""
    @FocusState private var fieldFocused: Bool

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
                Button("Reset") { reset() }
                    .buttonStyle(CircleButtonStyle(color: elapsed > 0 || isRunning ? .red : .gray))
                    .disabled(!isRunning && elapsed == 0)

                Button(isRunning ? "Stop" : "Start") {
                    isRunning ? stop() : start()
                }
                .buttonStyle(CircleButtonStyle(color: isRunning ? .red : .green))

                Button(addingTime ? "+" : "+") {
                    if addingTime { applyOffset() } else { showOffsetField() }
                }
                .buttonStyle(CircleButtonStyle(color: addingTime ? .blue : .gray))

                Button("Shift") { shiftReset() }
                    .buttonStyle(CircleButtonStyle(color: .orange))
                    .disabled(elapsed < shiftDuration)
            }
            .padding(.bottom, 16)

            if addingTime {
                TextField("ss / mm:ss / hh:mm:ss", text: $offsetInput)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 20, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .frame(width: 140)
                    .focused($fieldFocused)
                    .onSubmit { applyOffset() }
                    .padding(.bottom, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .frame(minWidth: 380, minHeight: 180)
    }

    private func currentTotal(at date: Date) -> TimeInterval {
        elapsed + (startDate.map { date.timeIntervalSince($0) } ?? 0)
    }

    private func start() {
        startDate = Date()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            guard self.isRunning else { return }
            self.elapsed = floor(self.elapsed) + 1
        }
    }

    private func stop() {
        elapsed += startDate.map { Date().timeIntervalSince($0) } ?? 0
        startDate = nil
    }

    private func reset() {
        elapsed = 0
        if isRunning { startDate = Date() }
    }

    private func shiftReset() {
        let wasRunning = isRunning
        if wasRunning { stop() }
        elapsed = elapsed.truncatingRemainder(dividingBy: shiftDuration)
        if wasRunning { start() }
    }

    private func showOffsetField() {
        offsetInput = ""
        addingTime = true
        fieldFocused = true
    }

    private func applyOffset() {
        if let seconds = parseOffset(offsetInput) {
            elapsed += seconds
        }
        addingTime = false
        offsetInput = ""
    }

    private func parseOffset(_ input: String) -> TimeInterval? {
        let parts = input.split(separator: ":").map { Int($0) }
        guard parts.allSatisfy({ $0 != nil }) else { return nil }
        let values = parts.map { $0! }
        switch values.count {
        case 1:
            return TimeInterval(values[0])
        case 2:
            guard values[1] < 60 else { return nil }
            return TimeInterval(values[0] * 60 + values[1])
        case 3:
            guard values[1] < 60, values[2] < 60 else { return nil }
            return TimeInterval(values[0] * 3600 + values[1] * 60 + values[2])
        default:
            return nil
        }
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
