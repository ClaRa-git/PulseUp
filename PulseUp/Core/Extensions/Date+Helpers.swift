import Foundation

extension Date {

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func isSameDay(as date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }

    static var today: Date {
        Date().startOfDay
    }
}
