//
//  MultiLineChartView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

/// 多线图表数据系列
public struct ChartSeries: Identifiable {
    public let id = UUID()
    public let name: String
    public let data: [DataPoint]
    public let color: Color

    public init(name: String, data: [DataPoint], color: Color) {
        self.name = name
        self.data = data
        self.color = color
    }
}

/// 多线图表组件
struct MultiLineChartView: View {
    let series: [ChartSeries]
    let title: String
    let showLegend: Bool
    let maxDataPoints: Int

    init(
        series: [ChartSeries],
        title: String = "",
        showLegend: Bool = true,
        maxDataPoints: Int = 60
    ) {
        // 对每个系列进行降采样
        self.series = series.map { s in
            let downsampledData = s.data.count > maxDataPoints
                ? LTTBDownsampler.downsample(s.data, threshold: maxDataPoints)
                : s.data
            return ChartSeries(name: s.name, data: downsampledData, color: s.color)
        }
        self.title = title
        self.showLegend = showLegend
        self.maxDataPoints = maxDataPoints
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !title.isEmpty {
                Text(title)
                    .font(.headline)
            }

            if showLegend {
                HStack(spacing: 16) {
                    ForEach(series) { s in
                        HStack(spacing: 4) {
                            Circle()
                                .fill(s.color)
                                .frame(width: 8, height: 8)
                            Text(s.name)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Canvas { context, size in
                guard !series.isEmpty else { return }

                // 计算全局数据范围
                let allValues = series.flatMap { $0.data.map { $0.value } }
                guard let minValue = allValues.min(),
                      let maxValue = allValues.max() else { return }

                let valueRange = maxValue - minValue
                guard valueRange > 0 else { return }

                // 绘制每个系列
                for s in series {
                    guard s.data.count > 1 else { continue }

                    var path = Path()
                    let xStep = size.width / CGFloat(s.data.count - 1)

                    for (index, point) in s.data.enumerated() {
                        let x = CGFloat(index) * xStep
                        let normalizedValue = (point.value - minValue) / valueRange
                        let y = size.height - (CGFloat(normalizedValue) * size.height)

                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }

                    context.stroke(path, with: .color(s.color), lineWidth: 2)
                }
            }
            .frame(height: 150)
        }
    }
}

/// 预览
#Preview {
    MultiLineChartView(
        series: [
            ChartSeries(
                name: "用户",
                data: (0..<60).map { i in
                    DataPoint(
                        timestamp: Date().addingTimeInterval(Double(i)),
                        value: 30 + 20 * sin(Double(i) * 0.1)
                    )
                },
                color: .blue
            ),
            ChartSeries(
                name: "系统",
                data: (0..<60).map { i in
                    DataPoint(
                        timestamp: Date().addingTimeInterval(Double(i)),
                        value: 20 + 15 * cos(Double(i) * 0.15)
                    )
                },
                color: .orange
            ),
            ChartSeries(
                name: "空闲",
                data: (0..<60).map { i in
                    DataPoint(
                        timestamp: Date().addingTimeInterval(Double(i)),
                        value: 50 + 10 * sin(Double(i) * 0.2)
                    )
                },
                color: .green
            )
        ],
        title: "CPU 使用详情"
    )
    .padding()
}
