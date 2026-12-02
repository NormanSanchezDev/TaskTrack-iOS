import Foundation

extension TimeInterval {
    /// Hours and minutes in the user's locale, such as "1 hr, 15 min". Seconds are dropped.
    public var hoursAndMinutesText: String {
        Duration.seconds(self).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}
