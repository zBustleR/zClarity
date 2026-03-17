//
//  MiniChartView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-16.
//

import SwiftUI

/// 迷你图表视图 - 用于菜单栏显示实时变化
struct MiniChartView: View {
    let dataPoints: [DataPoint]
    let color: Color
    let height: CGFloat = 30

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let maxValue = dataPoints.map { $0.value }.max() ?? 100

            Path { path in
                guard !dataPoints.isEmpty else { return }

                let stepX = width / CGFloat(max(dataPoints.count - 1, 1))

                for (index, point) in dataPoints.enumerated() {
                    let x = CGFloat(index) * stepX
                    let y = height - (CGFloat(point.value) / CGFloat(maxValue)) * height

                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(color, lineWidth: 1.5)
        }
        .frame(height: height)
    }
}
