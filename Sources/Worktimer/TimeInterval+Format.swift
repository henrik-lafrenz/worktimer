import Foundation

extension TimeInterval {
    var stopwatchFormatted: String {
        let seconds = Int(self) % 60
        let minutes = Int(self) / 60 % 60
        let hours = Int(self) / 3600
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
