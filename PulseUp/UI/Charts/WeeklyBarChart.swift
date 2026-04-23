import SwiftUI
import Charts

struct WeeklyBarChart: View {
    let data: [DailyScorePoint]

    var body: some View {
        Chart(data) { point in
            BarMark(
                x: .value("Jour", point.shortLabel),
                y: .value("Score", point.score)
            )
            .foregroundStyle(
                point.isToday
                    ? Color.scoreColor(for: point.score)
                    : Color.scoreColor(for: point.score).opacity(0.4)
            )
            .cornerRadius(6)
            .annotation(position: .top) {
                if point.score > 0 {
                    Text("\(point.score)")
                        .font(.labelSm)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .chartYScale(domain: 0...100)
        .chartYAxis {
            AxisMarks(values: [0, 25, 50, 75, 100]) { _ in
                AxisGridLine(stroke: StrokeStyle(dash: [4]))
                    .foregroundStyle(Color.secondary.opacity(0.2))
                AxisValueLabel()
                    .font(.labelSm)
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .font(.labelSm)
            }
        }
        .frame(height: 140)
    }
}

struct WeeklyBarChart_Previews: PreviewProvider {
    static var previews: some View {
        WeeklyBarChart(data: [
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -6, to: Date())!, score: 45, isToday: false),
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!, score: 60, isToday: false),
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -4, to: Date())!, score: 72, isToday: false),
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!, score: 55, isToday: false),
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!, score: 80, isToday: false),
            DailyScorePoint(date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!, score: 68, isToday: false),
            DailyScorePoint(date: Date(), score: 84, isToday: true)
        ])
        .padding()
    }
}
