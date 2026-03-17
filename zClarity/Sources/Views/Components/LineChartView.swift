//
//  LineChartView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

/// 实时折线图组件
struct LineChartView: View {
    let data: [DataPoint]
    let title: String
    let color: Color
    let showGradient: Bool
    let maxDataPoints: Int

    @State private var cachedData: [DataPoint] = []
    @State private var lastDataCount: Int = 0

    init(
        data: [DataPoint],
        title: String = "",
        color: Color = .blue,
        showGradient: Bool = true,
        maxDataPoints: Int = 60
    ) {
        self.data = data
        self.title = title
        self.color = color
        self.showGradient = showGradient
        self.maxDataPoints = maxDataPoints
    }

    private var displayData: [DataPoint] {
        if data.count != lastDataCount {
            return data.count > maxDataPoints
                ? LTTBDownsampler.downsample(data, threshold: maxDataPoints)
                : data
        }
        return cachedData.isEmpty ? data : cachedData
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Canvas { context, size in
                let chartData = displayData
                guard chartData.count > 1 else { return }

                let minValue = chartData.map { $0.value }.min() ?? 0
                let maxValue = chartData.map { $0.value }.max() ?? 100
                let valueRange = maxValue - minValue

                guard valueRange > 0 else { return }

                var path = Path()
                var gradientPath = Path()

                let xStep = size.width / CGFloat(chartData.count - 1)

                for (index, point) in chartData.enumerated() {
                    let x = CGFloat(index) * xStep
                    let normalizedValue = (point.value - minValue) / valueRange
                    let y = size.height - (CGFloat(normalizedValue) * size.height)

                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                        if showGradient {
                            gradientPath.move(to: CGPoint(x: x, y: size.height))
                            gradientPath.addLine(to: CGPoint(x: x, y: y))
                        }
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                        if showGradient {
                            gradientPath.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }

                if showGradient {
                    gradientPath.addLine(to: CGPoint(x: size.width, y: size.height))
                    gradientPath.closeSubpath()

                    let gradient = Gradient(colors: [
                        color.opacity(0.3),
                        color.opacity(0.05)
                    ])

                    context.fill(gradientPath, with: .linearGradient(
                        gradient,
                        startPoint: CGPoint(x: 0, y: 0),
                        endPoint: CGPoint(x: 0, y: size.height)
                    ))
                }

                context.stroke(path, with: .color(color), lineWidth: 2)
            }
            .frame(height: 120)
            .onChange(of: data.count) { newCount in
                if newCount != lastDataCount {
                    cachedData = data.count > maxDataPoints
                        ? LTTBDownsampler.downsample(data, threshold: maxDataPoints)
                        : data
                    lastDataCount = newCount
                }
            }
        }
    }
}

/// 预览
#Preview {
    VStack(spacing: 20) {
        LineChartView(
            data: (0..<60).map { i in
                DataPoint(
                    timestamp: Date().addingTimeInterval(Double(i)),
                    value: Double.random(in: 20...80)
                )
            },
            title: "CPU 使用率",
            color: .blue
        )

        LineChartView(
            data: (0..<60).map { i in
                DataPoint(
                    timestamp: Date().addingTimeInterval(Double(i)),
                    value: 50 + 30 * sin(Double(i) * 0.2)
                )
            },
            title: "内存使用",
            color: .green,
            showGradient: false
        )
    }
    .padding()
}

