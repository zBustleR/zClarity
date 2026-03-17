//
//  LTTBDownsampler.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

/// LTTB (Largest Triangle Three Buckets) 降采样算法
/// 用于在保持数据趋势的同时减少数据点数量
public class LTTBDownsampler {

    /// 对数据点进行降采样
    /// - Parameters:
    ///   - data: 原始数据点数组
    ///   - threshold: 目标数据点数量
    /// - Returns: 降采样后的数据点数组
    public static func downsample(_ data: [DataPoint], threshold: Int) -> [DataPoint] {
        guard data.count > threshold else {
            return data
        }

        guard threshold > 2 else {
            return Array(data.prefix(threshold))
        }

        var sampled: [DataPoint] = []
        sampled.reserveCapacity(threshold)

        // 始终保留第一个点
        sampled.append(data[0])

        // 计算每个桶的大小
        let bucketSize = Double(data.count - 2) / Double(threshold - 2)

        var a = 0 // 上一个选中的点

        for i in 0..<(threshold - 2) {
            // 计算当前桶的范围
            let avgRangeStart = Int(floor(Double(i + 1) * bucketSize)) + 1
            let avgRangeEnd = Int(floor(Double(i + 2) * bucketSize)) + 1
            let avgRangeEnd2 = min(avgRangeEnd, data.count)

            // 计算下一个桶的平均点
            var avgX = 0.0
            var avgY = 0.0
            var avgRangeLength = 0

            for j in avgRangeStart..<avgRangeEnd2 {
                avgX += data[j].x
                avgY += data[j].y
                avgRangeLength += 1
            }

            if avgRangeLength > 0 {
                avgX /= Double(avgRangeLength)
                avgY /= Double(avgRangeLength)
            }

            // 计算当前桶的范围
            let rangeOffs = Int(floor(Double(i) * bucketSize)) + 1
            let rangeTo = Int(floor(Double(i + 1) * bucketSize)) + 1

            // 选择形成最大三角形面积的点
            let pointAX = data[a].x
            let pointAY = data[a].y

            var maxArea = -1.0
            var maxAreaPoint = rangeOffs

            for j in rangeOffs..<rangeTo {
                // 计算三角形面积
                let area = abs(
                    (pointAX - avgX) * (data[j].y - pointAY) -
                    (pointAX - data[j].x) * (avgY - pointAY)
                ) * 0.5

                if area > maxArea {
                    maxArea = area
                    maxAreaPoint = j
                }
            }

            sampled.append(data[maxAreaPoint])
            a = maxAreaPoint
        }

        // 始终保留最后一个点
        sampled.append(data[data.count - 1])

        return sampled
    }

    /// 对时间序列数据进行降采样（便捷方法）
    /// - Parameters:
    ///   - values: 数值数组
    ///   - timestamps: 时间戳数组
    ///   - threshold: 目标数据点数量
    /// - Returns: 降采样后的 (values, timestamps) 元组
    public static func downsampleTimeSeries(
        values: [Double],
        timestamps: [Date],
        threshold: Int
    ) -> (values: [Double], timestamps: [Date]) {
        guard values.count == timestamps.count else {
            return (values, timestamps)
        }

        let dataPoints = zip(timestamps, values).map { timestamp, value in
            DataPoint(timestamp: timestamp, value: value)
        }

        let sampled = downsample(dataPoints, threshold: threshold)

        return (
            values: sampled.map { $0.value },
            timestamps: sampled.map { $0.timestamp }
        )
    }
}

