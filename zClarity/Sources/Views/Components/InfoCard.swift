//
//  InfoCard.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

/// 信息卡片组件
struct InfoCard<Content: View>: View {
    let title: String
    let icon: String?
    let content: Content

    init(
        title: String,
        icon: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(.techBlue)
                }

                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()
            }

            Divider()
                .background(Color.techBlue.opacity(0.2))

            // 内容
            content
        }
        .padding(20)
        .background(.regularMaterial)
        .cornerRadius(12)
        .shadow(color: Color.techBlue.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

/// 指标卡片 - 显示单个数值指标
struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String
    let color: Color

    init(
        title: String,
        value: String,
        subtitle: String? = nil,
        icon: String,
        color: Color = .accentColor
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)

                Spacer()
            }

            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .cornerRadius(12)
        .shadow(color: color.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

#Preview("InfoCard") {
    InfoCard(title: "系统信息", icon: "info.circle") {
        VStack(alignment: .leading, spacing: 8) {
            Text("macOS 14.2")
            Text("MacBook Pro")
            Text("运行时间: 3天12小时")
        }
    }
    .frame(width: 300)
    .padding()
}

#Preview("MetricCard") {
    HStack(spacing: 16) {
        MetricCard(
            title: "CPU 使用率",
            value: "42%",
            subtitle: "8 核心",
            icon: "cpu",
            color: .blue
        )

        MetricCard(
            title: "内存使用",
            value: "8.2 GB",
            subtitle: "16 GB 总量",
            icon: "memorychip",
            color: .green
        )
    }
    .frame(width: 600)
    .padding()
}
