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

private struct WeeklyBarChartPreviewWrapper: View {
    private var mockData: [DailyScorePoint] {
        (0..<7).map { i in
            DailyScorePoint(
                date: Calendar.current.date(byAdding: .day, value: i - 6, to: Date()) ?? Date(),
                score: Int.random(in: 30...95),
                isToday: i == 6
            )
        }
    }

    var body: some View {
        WeeklyBarChart(data: mockData)
            .padding()
    }
}

#Preview {
    WeeklyBarChartPreviewWrapper()
}
