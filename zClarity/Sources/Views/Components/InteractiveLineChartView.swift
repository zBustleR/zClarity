//
//  InteractiveLineChartView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

/// 支持交互的折线图组件
struct InteractiveLineChartView: View {
    let data: [DataPoint]
    let title: String
    let color: Color
    let showGradient: Bool
    let maxDataPoints: Int
    let unit: String

    @State private var hoveredPoint: DataPoint?
    @State private var hoverLocation: CGPoint = .zero

    init(
        data: [DataPoint],
        title: String = "",
        color: Color = .blue,
        showGradient: Bool = true,
        maxDataPoints: Int = 60,
        unit: String = "%"
    ) {
        // 使用 LTTB 降采样
        self.data = data.count > maxDataPoints
            ? LTTBDownsampler.downsample(data, threshold: maxDataPoints)
            : data
        self.title = title
        self.color = color
        self.showGradient = showGradient
        self.maxDataPoints = maxDataPoints
        self.unit = unit
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if !title.isEmpty {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if let point = hoveredPoint {
                    Text("\(String(format: "%.1f", point.value))\(unit)")
                        .font(.caption)
                        .foregroundColor(color)
                        .bold()
                }
            }

            GeometryReader { geometry in
                ZStack {
                    // 图表主体
                    Canvas { context, size in
                        guard data.count > 1 else { return }

                        let minValue = data.map { $0.value }.min() ?? 0
                        let maxValue = data.map { $0.value }.max() ?? 100
                        let valueRange = maxValue - minValue

                        guard valueRange > 0 else { return }

                        var path = Path()
                        var gradientPath = Path()

                        let xStep = size.width / CGFloat(data.count - 1)

                        for (index, point) in data.enumerated() {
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

                    // 悬停指示器
                    if let point = hoveredPoint {
                        let minValue = data.map { $0.value }.min() ?? 0
                        let maxValue = data.map { $0.value }.max() ?? 100
                        let valueRange = maxValue - minValue

                        if valueRange > 0, let index = data.firstIndex(where: { $0.id == point.id }) {
                            let xStep = geometry.size.width / CGFloat(data.count - 1)
                            let x = CGFloat(index) * xStep
                            let normalizedValue = (point.value - minValue) / valueRange
                            let y = geometry.size.height - (CGFloat(normalizedValue) * geometry.size.height)

                            // 垂直线
                            Path { path in
                                path.move(to: CGPoint(x: x, y: 0))
                                path.addLine(to: CGPoint(x: x, y: geometry.size.height))
                            }
                            .stroke(color.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))

                            // 数据点
                            Circle()
                                .fill(color)
                                .frame(width: 8, height: 8)
                                .position(x: x, y: y)
                        }
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            updateHoveredPoint(at: value.location, in: geometry.size)
                        }
                        .onEnded { _ in
                            hoveredPoint = nil
                        }
                )
            }
            .frame(height: 120)
        }
    }

    private func updateHoveredPoint(at location: CGPoint, in size: CGSize) {
        guard !data.isEmpty else { return }

        let xStep = size.width / CGFloat(data.count - 1)
        let index = Int(round(location.x / xStep))

        if index >= 0 && index < data.count {
            hoveredPoint = data[index]
            hoverLocation = location
        }
    }
}

/// 预览
#Preview {
    VStack(spacing: 20) {
        InteractiveLineChartView(
            data: (0..<60).map { i in
                DataPoint(
                    timestamp: Date().addingTimeInterval(Double(i)),
                    value: Double.random(in: 20...80)
                )
            },
            title: "CPU 使用率",
            color: .blue,
            unit: "%"
        )

        InteractiveLineChartView(
            data: (0..<60).map { i in
                DataPoint(
                    timestamp: Date().addingTimeInterval(Double(i)),
                    value: 50 + 30 * sin(Double(i) * 0.2)
                )
            },
            title: "内存使用",
            color: .green,
            showGradient: false,
            unit: "%"
        )
    }
    .padding()
}

