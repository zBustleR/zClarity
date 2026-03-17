//
//  RingBuffer.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

/// 环形缓冲区 - 用于存储固定数量的历史数据
class RingBuffer<T> {
    private var buffer: [T]
    private var head: Int = 0
    private let capacity: Int
    private var count: Int = 0

    init(capacity: Int) {
        self.capacity = capacity
        self.buffer = []
        self.buffer.reserveCapacity(capacity)
    }

    /// 添加元素
    func append(_ element: T) {
        if count < capacity {
            buffer.append(element)
            count += 1
        } else {
            buffer[head] = element
            head = (head + 1) % capacity
        }
    }

    /// 获取所有元素（按时间顺序）
    func getAll() -> [T] {
        guard count > 0 else { return [] }

        if count < capacity {
            return buffer
        } else {
            // 重新排列，使最旧的数据在前
            let tail = Array(buffer[head..<capacity])
            let front = Array(buffer[0..<head])
            return tail + front
        }
    }

    /// 获取最新的 n 个元素
    func getLast(_ n: Int) -> [T] {
        let all = getAll()
        let startIndex = max(0, all.count - n)
        return Array(all[startIndex..<all.count])
    }

    /// 清空缓冲区
    func clear() {
        buffer.removeAll(keepingCapacity: true)
        head = 0
        count = 0
    }

    /// 当前元素数量
    var currentCount: Int {
        return count
    }

    /// 是否已满
    var isFull: Bool {
        return count == capacity
    }
}
