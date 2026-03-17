# zClarity 系统监控工具 - 设计文档

> **版本**: v1.0
> **最后更新**: 2026-03-15
> **状态**: 设计阶段

## 目录

1. [项目概述](#项目概述)
2. [整体设计理念](#整体设计理念)
3. [界面与交互设计](#界面与交互设计)
4. [技术架构](#技术架构)
5. [性能优化](#性能优化)
6. [功能模块详解](#功能模块详解)
7. [安全性设计](#安全性设计)
8. [测试策略](#测试策略)
9. [开发路线图](#开发路线图)
10. [附录](#附录)

---

## 项目概述

### 产品定位
zClarity 是一款专为 macOS 设计的原生系统监控工具，旨在为用户提供实时、直观、美观的系统性能监控体验。

### 核心目标
- **原生体验**：深度融合 macOS 设计语言，提供流畅的用户体验
- **实时监控**：高效采集系统数据，实时呈现性能指标
- **轻量高效**：最小化资源占用，避免成为系统负担
- **专业易用**：既满足专业用户的深度需求，又保持普通用户的易用性

### 技术栈
- **UI 框架**: SwiftUI (macOS 12+)
- **响应式编程**: Combine
- **数据持久化**: SQLite + Core Data
- **图表渲染**: Metal / SpriteKit
- **系统 API**: IOKit, sysctl, libproc, IORegistry

---

## 整体设计理念

### 1. 视觉与交互风格

#### 1.1 macOS 原生设计语言
- **SwiftUI 构建**：全面采用 SwiftUI，适配 macOS 12+ (Monterey) 及后续版本
- **系统材质**：使用 `.ultraThinMaterial`、`.regularMaterial` 等系统材质，实现毛玻璃效果
- **动态类型**：支持系统字体大小调整，确保可访问性
- **圆角与阴影**：遵循 macOS 设计规范，使用 12pt 圆角和柔和阴影
- **SF Symbols 3+**：统一使用 SF Symbols 图标系统，支持多色和可变符号

#### 1.2 微交互动画
```swift
// 示例：数据更新动画
withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
    chartData = newData
}

// 侧边栏展开/折叠动画
withAnimation(.easeInOut(duration: 0.25)) {
    isSidebarCollapsed.toggle()
}
```

- **数据更新**：图表数据变化时使用弹性动画 (spring animation)
- **布局变化**：侧边栏展开/折叠、窗口缩放使用缓动动画
- **状态反馈**：按钮点击、悬停状态提供即时视觉反馈
- **性能考虑**：动画帧率保持 60fps，避免卡顿

#### 1.3 深色/浅色模式
- **自动适配**：默认跟随系统外观设置
- **手动控制**：偏好设置中提供三种选项
  - 跟随系统 (默认)
  - 强制浅色模式
  - 强制深色模式
- **颜色语义化**：使用 SwiftUI 的语义颜色 (`.primary`, `.secondary`, `.accentColor`)
- **对比度优化**：确保所有文本和图表在两种模式下都清晰可读

#### 1.4 个性化主题系统
**预设色板** (5 套)：
1. **默认** - 系统蓝色 (Accent Color)
2. **海洋** - 青蓝渐变 (#0077BE → #00C9FF)
3. **石墨** - 深灰色调 (#2C3E50 → #34495E)
4. **霓虹** - 紫粉渐变 (#8E2DE2 → #FF6B9D)
5. **森林** - 绿色系 (#11998E → #38EF7D)

**自定义选项**：
- 图表主色调
- 界面强调色
- 警告/危险色阈值
- 网格线透明度

### 2. 信息呈现优化

#### 2.1 卡片式布局系统
**设计原则**：
- 每个卡片代表一个独立的信息单元
- 卡片间距 16pt，内边距 20pt
- 卡片背景使用 `.background(.regularMaterial)`
- 支持拖拽重新排序 (可选功能)

**卡片组成**：
```
┌─────────────────────────────┐
│ 📊 标题                      │
│ ─────────────────────────── │
│ 主要数值 (大字体)            │
│ 副标题/单位                  │
│ ▁▂▃▅▇ 迷你趋势图 (Sparkline) │
└─────────────────────────────┘
```

#### 2.2 实时图表增强

**交互功能**：
- **手势缩放**：双指捏合缩放时间轴 (1分钟 ~ 24小时)
- **拖拽平移**：查看历史数据
- **悬停提示**：显示精确数值和时间戳
- **锁定光标**：点击锁定，方便对比多个时间点
- **双击重置**：恢复默认视图范围

**图表类型** (可按指标自定义)：
1. **线图** (Line Chart) - 适合趋势观察
2. **面积图** (Area Chart) - 强调数值大小
3. **堆叠面积图** (Stacked Area) - 多维度对比
4. **柱状图** (Bar Chart) - 离散数据展示
5. **热力图** (Heatmap) - CPU 核心负载

**性能优化**：
- 最多显示 3600 个数据点 (1小时@1秒采样)
- 超出时自动降采样 (LTTB 算法)
- 使用 Metal 硬件加速渲染

#### 2.3 数据单位智能转换

**转换规则**：
```swift
// 内存单位
< 1024 B      → “XXX B”
< 1024 KB     → “XX.X KB”
< 1024 MB     → “XX.X MB”
< 1024 GB     → “XX.X GB”
≥ 1024 GB     → “XX.X TB”

// 网络速度
< 1024 B/s    → “XXX B/s”
< 1024 KB/s   → “XX.X KB/s”
< 1024 MB/s   → “XX.X MB/s”
≥ 1024 MB/s   → “XX.X GB/s”

// 频率
< 1000 MHz    → “XXX MHz”
≥ 1000 MHz    → “X.XX GHz”
```

**显示策略**：
- 保留一位小数 (特殊情况两位)
- 自动选择最合适的单位
- 避免频繁切换单位 (使用滞后机制)

---

## 界面与交互设计

### 1. 主窗口 (Main Window)

#### 1.1 整体布局
```
┌────────────────────────────────────────┐
│  zClarity                    ⚙️ 🔍 ⊗     ← 标题栏
├──────┬─────────────────────────────────┤
│ 📊   │  关键指标卡片区                    
│ 概览 │  ┌──────┐ ┌──────┐ ┌──────┐      
│      │  │ CPU  │ │ 内存 │ │ 磁盘 │      
│ 💻   │  └──────┘ └──────┘ └──────┘     
│ CPU  │  ─────────────────────────────  
│      │  实时图表区                      
│ 🧠   │  ┌─────────────────────────┐    
│ 内存  │  │                         │    
│      │  │    📈 实时曲线图         │    
│ 💾   │  │                         │    
│ 磁盘  │  └─────────────────────────┘    
│      │  ─────────────────────────────  
│ 🌐    │  详情列表/表格区                 
│ 网络  │  ┌─────────────────────────┐    
│      │  │ 进程列表 / 磁盘列表      │    
│ 🌡️   │  └─────────────────────────┘    
│ 传感器│                                 
│      │                                 
│ 🔋   │                                 
│ 电池  │                                 
│      │                                 
│ ⚙️   │                                 
│ 进程  │                                 
└──────┴─────────────────────────────────┘
```

#### 1.2 侧边栏设计

**展开模式** (默认，宽度 200pt)：
- 图标 (SF Symbol) + 文字标签
- 当前选中项：高亮背景 + 滑动指示器
- 悬停效果：轻微背景色变化

**折叠模式** (宽度 60pt)：
- 仅显示图标
- 悬停显示 Tooltip
- 点击侧边栏顶部按钮切换模式

**导航项列表**：
```swift
enum NavigationItem: String, CaseIterable {
    case overview = “概览”      // 图标: chart.bar.fill
    case cpu = “CPU”           // 图标: cpu
    case memory = “内存”        // 图标: memorychip
    case disk = “磁盘”          // 图标: internaldrive
    case network = “网络”       // 图标: network
    case sensors = “传感器”     // 图标: thermometer
    case battery = “电池”       // 图标: battery.100
    case processes = “进程”     // 图标: list.bullet.rectangle
}
```

#### 1.3 详情页统一布局

**三段式结构**：
1. **顶部卡片区** (高度 120pt)
   - 3-4 个关键指标卡片
   - 横向排列，等宽分布
   - 显示当前值 + 迷你趋势图

2. **中部图表区** (自适应高度，最小 300pt)
   - 大型实时图表
   - 底部工具栏：时间范围选择、图表类型切换、导出按钮
   - 支持全屏模式

3. **底部列表区** (自适应高度，最小 200pt)
   - 数据表格或详情列表
   - 支持排序、搜索、过滤
   - 可调整高度 (拖拽分隔线)

### 2. 菜单栏图标 (Menu Bar)

#### 2.1 动态图标系统

**图标类型**：
- **CPU 模式**：圆形进度环，填充比例表示使用率
- **内存模式**：垂直条形图，高度表示使用率
- **网络模式**：上下箭头 + 速度数值
- **自定义模式**：用户选择显示的指标

**颜色编码**：
```swift
0-60%   → 绿色 (正常)
60-80%  → 黄色 (警告)
80-100% → 红色 (危险)
```

#### 2.2 弹出面板 (Popover)

**布局** (宽度 320pt，高度 400pt)：
```
──────────────────────────────
 🖥️ MacBook Pro：             
 macOS 14.2 运行：3天12小时     
──────────────────────────────
 CPU                    42%   
 ▁▂▃▅▇▅▃▂▁ (最近1分钟)         
──────────────────────────────
 内存                   8.2GB  
 ████████░░░░░░░░ 65%         
──────────────────────────────
 网络                          
 ↓ 2.3 MB/s  ↑ 450 KB/s       
──────────────────────────────
 🔴 高负载进程                  
 • Chrome (CPU 28%)           
 • Xcode (内存 3.2GB)          
──────────────────────────────
 [打开主窗口]  [结束进程...]     
──────────────────────────────
```

**固定模式** (Widget 模式)：
- 点击”固定”按钮，面板保持在桌面
- 可拖拽移动位置
- 半透明背景，不遮挡工作区
- 点击空白处或 ESC 键关闭

### 3. 偏好设置窗口 (Preferences)

#### 3.1 现代化设置界面

**工具栏导航** (ToolbarItem)：
```
[通用] [外观] [监控] [通知] [高级]
```

**分组列表样式**：
```swift
Form {
    Section(“刷新频率”) {
        Picker(“CPU/内存”, selection: $cpuRefreshRate) {
            Text(“0.5秒”).tag(0.5)
            Text(“1秒”).tag(1.0)
            Text(“2秒”).tag(2.0)
        }
    }

    Section(“启动选项”) {
        Toggle(“开机自动启动”, isOn: $launchAtLogin)
        Toggle(“启动时隐藏主窗口”, isOn: $hideOnLaunch)
    }
}
```

#### 3.2 实时预览区

**布局** (右侧 300pt 宽度)：
- 显示当前主题效果
- 实时更新图表样式
- 预览菜单栏图标外观

#### 3.3 设置项分类

**通用**：
- 开机启动
- 默认打开页面
- 语言选择 (中文/英文)

**外观**：
- 主题色板
- 图表类型
- 字体大小
- 动画效果开关

**监控**：
- 各模块刷新频率
- 历史数据保留时长
- 性能模式 (高性能/平衡/省电)

**通知**：
- 阈值设置 (CPU/内存/磁盘/温度)
- 通知方式 (系统通知/菜单栏闪烁)
- 免打扰时段

**高级**：
- 数据导出路径
- 日志级别
- 实验性功能开关
- 重置所有设置

---

## 技术架构

### 1. 整体架构图

```
┌─────────────────────────────────────────────────────┐
│                   UI Layer (SwiftUI)                │
│  ┌──────────┐  ┌──────────┐  ┌───────────┐           │
│  │ MainView │  │ MenuBar  │  │Preferences│          │
│  └────┬─────┘  └────┬─────┘  └────┬──────┘           │
│       │             │             │                 │
│       └─────────────┴─────────────┘                 │
│                     │                               │
├─────────────────────┼───────────────────────────────┤
│              ViewModel Layer                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐           │
│  │   CPU    │  │  Memory  │  │  Disk    │  ...      │
│  │ViewModel │  │ViewModel │  │ViewModel │           │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘           │
│       │             │             │                 │
│       └─────────────┴─────────────┘                 │
│                     │                               │
├─────────────────────┼───────────────────────────────┤
│              Business Logic Layer                   │
│         ┌───────────┴───────────┐                   │
│         │   SystemMonitor       │                   │
│         │   (Singleton)         │                   │
│         └───────────┬───────────┘                   │
│                     │                               │
├─────────────────────┼───────────────────────────────┤
│              Data Collection Layer                  │
│         ┌───────────┴───────────┐                   │
│         │     MonitorKit        │                   │
│         │     （独立框架）        │                   │
│         └───────────┬───────────┘                   │
│                     │                               │
├─────────────────────┼───────────────────────────────┤
│              System APIs                            │
│  ┌──────┐  ┌──────┐  ┌───────┐  ┌───────────┐       │
│  │IOKit │  │sysctl│  │libproc│  │IORegistry │       │
│  └──────┘  └──────┘  └───────┘  └───────────┘       │
└─────────────────────────────────────────────────────┘
```

### 2. 数据采集层 (MonitorKit)

#### 2.1 框架设计

**独立模块化**：
```swift
// MonitorKit.framework
public protocol SystemDataProvider {
    func fetchCPUInfo() -> CPUInfo
    func fetchMemoryInfo() -> MemoryInfo
    func fetchDiskInfo() -> [DiskInfo]
    // ...
}

public class MonitorKit: SystemDataProvider {
    public static let shared = MonitorKit()
    private init() {}

    // 实现各种数据采集方法
}
```

**底层 API 封装**：
- **IOKit**: 硬件信息、传感器数据
- **sysctl**: 系统参数、CPU 信息
- **libproc**: 进程信息
- **IORegistry**: 设备树信息
- **host_statistics**: 内存统计
- **getifaddrs**: 网络接口信息

#### 2.2 多级缓存策略

**高频数据** (CPU, 内存, 网络)：
```swift
class RingBuffer<T> {
    private var buffer: [T]
    private var head: Int = 0
    private let capacity: Int

    init(capacity: Int) {
        self.capacity = capacity
        self.buffer = []
        self.buffer.reserveCapacity(capacity)
    }

    func append(_ element: T) {
        if buffer.count < capacity {
            buffer.append(element)
        } else {
            buffer[head] = element
            head = (head + 1) % capacity
        }
    }

    func getAll() -> [T] {
        // 返回按时间顺序排列的数据
    }
}

// 使用示例
let cpuBuffer = RingBuffer<CPUSnapshot>(capacity: 3600) // 1小时@1秒
```

**低频数据** (磁盘, 温度)：
```swift
// SQLite 持久化
class HistoryDatabase {
    func saveSnapshot(_ snapshot: SystemSnapshot, timestamp: Date)
    func fetchHistory(from: Date, to: Date) -> [SystemSnapshot]
    func archiveOldData(olderThan: Date) // 归档超过7天的数据
    func cleanupArchive(olderThan: Date) // 删除超过30天的归档
}
```

**缓存层级**：
1. **L1 缓存** (内存环形缓冲区): 最近 1 小时，1 秒采样
2. **L2 缓存** (SQLite): 最近 7 天，1 分钟采样
3. **L3 归档** (压缩存储): 7-30 天，10 分钟采样

#### 2.3 异步采集机制

```swift
class DataCollector {
    private let collectionQueue = DispatchQueue(
        label: "com.zclarity.datacollection",
        qos: .userInitiated
    )

    private var timer: DispatchSourceTimer?
    private let updateSubject = PassthroughSubject<SystemSnapshot, Never>()

    var publisher: AnyPublisher<SystemSnapshot, Never> {
        updateSubject.eraseToAnyPublisher()
    }

    func startCollecting(interval: TimeInterval) {
        timer = DispatchSource.makeTimerSource(queue: collectionQueue)
        timer?.schedule(deadline: .now(), repeating: interval)
        timer?.setEventHandler { [weak self] in
            let snapshot = self?.collectData()
            DispatchQueue.main.async {
                self?.updateSubject.send(snapshot)
            }
        }
        timer?.resume()
    }

    private func collectData() -> SystemSnapshot {
        // 在后台线程采集数据
        let cpu = MonitorKit.shared.fetchCPUInfo()
        let memory = MonitorKit.shared.fetchMemoryInfo()
        // ...
        return SystemSnapshot(cpu: cpu, memory: memory, ...)
    }
}
```

### 3. 状态管理 (State Management)

#### 3.1 单例 + 依赖注入

```swift
@MainActor
class SystemMonitor: ObservableObject {
    static let shared = SystemMonitor()

    @Published var cpuData: CPUData = .empty
    @Published var memoryData: MemoryData = .empty
    @Published var diskData: [DiskData] = []
    // ...

    private let dataCollector = DataCollector()
    private var cancellables = Set<AnyCancellable>()

    private init() {
        setupDataBinding()
    }

    private func setupDataBinding() {
        dataCollector.publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snapshot in
                self?.cpuData = snapshot.cpu
                self?.memoryData = snapshot.memory
                // ...
            }
            .store(in: &cancellables)
    }

    func startMonitoring(refreshRate: TimeInterval) {
        dataCollector.startCollecting(interval: refreshRate)
    }
}
```

#### 3.2 分模块 ViewModel

```swift
@MainActor
class CPUViewModel: ObservableObject {
    @Published var currentUsage: Double = 0
    @Published var coreUsages: [Double] = []
    @Published var historyData: [CPUDataPoint] = []
    @Published var temperature: Double?

    private let monitor: SystemMonitor
    private var cancellables = Set<AnyCancellable>()

    init(monitor: SystemMonitor = .shared) {
        self.monitor = monitor
        bindToMonitor()
    }

    private func bindToMonitor() {
        monitor.$cpuData
            .sink { [weak self] cpuData in
                self?.currentUsage = cpuData.totalUsage
                self?.coreUsages = cpuData.perCoreUsage
                self?.updateHistory(cpuData)
            }
            .store(in: &cancellables)
    }

    private func updateHistory(_ data: CPUData) {
        historyData.append(CPUDataPoint(
            timestamp: Date(),
            usage: data.totalUsage
        ))
        // 保持最多 3600 个数据点
        if historyData.count > 3600 {
            historyData.removeFirst()
        }
    }
}
```

#### 3.3 统一刷新策略

```swift
class RefreshCoordinator {
    enum RefreshPriority {
        case high    // CPU, 内存, 网络: 1秒
        case medium  // 磁盘, 进程: 2秒
        case low     // 传感器, 电池: 5秒
    }

    private var timers: [RefreshPriority: DispatchSourceTimer] = [:]

    func scheduleRefresh(
        priority: RefreshPriority,
        action: @escaping () -> Void
    ) {
        let interval: TimeInterval
        switch priority {
        case .high: interval = 1.0
        case .medium: interval = 2.0
        case .low: interval = 5.0
        }

        let timer = DispatchSource.makeTimerSource()
        timer.schedule(deadline: .now(), repeating: interval)
        timer.setEventHandler(handler: action)
        timer.resume()

        timers[priority] = timer
    }

    func adjustRefreshRate(priority: RefreshPriority, newInterval: TimeInterval) {
        // 动态调整刷新频率
    }
}
```

### 4. 图表渲染优化

#### 4.1 Metal 加速渲染

```swift
import MetalKit

class MetalChartRenderer: NSObject, MTKViewDelegate {
    private var device: MTLDevice!
    private var commandQueue: MTLCommandQueue!
    private var pipelineState: MTLRenderPipelineState!

    func draw(in view: MTKView) {
        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let renderEncoder = commandBuffer.makeRenderCommandEncoder(
                descriptor: renderPassDescriptor
              ) else { return }

        renderEncoder.setRenderPipelineState(pipelineState)

        // 绘制图表数据
        drawChartData(encoder: renderEncoder)

        renderEncoder.endEncoding()

        if let drawable = view.currentDrawable {
            commandBuffer.present(drawable)
        }

        commandBuffer.commit()
    }
}
```

#### 4.2 LTTB 降采样算法

```swift
struct LTTBDownsampler {
    /// Largest-Triangle-Three-Buckets 算法
    static func downsample(
        data: [DataPoint],
        targetCount: Int
    ) -> [DataPoint] {
        guard data.count > targetCount else { return data }

        var sampled: [DataPoint] = []
        sampled.reserveCapacity(targetCount)

        // 始终保留第一个和最后一个点
        sampled.append(data.first!)

        let bucketSize = Double(data.count - 2) / Double(targetCount - 2)

        var a = 0 // 上一个选中的点

        for i in 0..<(targetCount - 2) {
            // 计算当前桶的范围
            let avgRangeStart = Int(floor(Double(i + 1) * bucketSize)) + 1
            let avgRangeEnd = Int(floor(Double(i + 2) * bucketSize)) + 1

            // 计算下一个桶的平均点
            let avgX = data[avgRangeStart..<avgRangeEnd]
                .map { $0.x }
                .reduce(0, +) / Double(avgRangeEnd - avgRangeStart)
            let avgY = data[avgRangeStart..<avgRangeEnd]
                .map { $0.y }
                .reduce(0, +) / Double(avgRangeEnd - avgRangeStart)

            // 在当前桶中找到形成最大三角形面积的点
            let rangeStart = Int(floor(Double(i) * bucketSize)) + 1
            let rangeEnd = avgRangeStart

            var maxArea = -1.0
            var maxAreaPoint = data[rangeStart]

            for j in rangeStart..<rangeEnd {
                let area = abs(
                    (data[a].x - avgX) * (data[j].y - data[a].y) -
                    (data[a].x - data[j].x) * (avgY - data[a].y)
                ) * 0.5

                if area > maxArea {
                    maxArea = area
                    maxAreaPoint = data[j]
                }
            }

            sampled.append(maxAreaPoint)
            a = data.firstIndex(of: maxAreaPoint)!
        }

        sampled.append(data.last!)
        return sampled
    }
}
```

#### 4.3 预渲染优化

```swift
class ChartBackgroundRenderer {
    private var cachedBackground: NSImage?
    private var lastSize: CGSize = .zero

    func renderBackground(size: CGSize, gridColor: NSColor) -> NSImage {
        // 如果尺寸未变化，返回缓存
        if size == lastSize, let cached = cachedBackground {
            return cached
        }

        let image = NSImage(size: size)
        image.lockFocus()

        // 绘制网格线
        drawGrid(size: size, color: gridColor)

        // 绘制坐标轴
        drawAxes(size: size)

        image.unlockFocus()

        cachedBackground = image
        lastSize = size

        return image
    }

    private func drawGrid(size: CGSize, color: NSColor) {
        // 离屏渲染网格
    }
}
```

### 5. 进程监控模块

#### 5.1 高效进程列表

```swift
import Darwin

struct ProcessInfo {
    let pid: pid_t
    let name: String
    let cpuUsage: Double
    let memoryUsage: UInt64
    let user: String
}

class ProcessMonitor {
    func fetchProcessList() -> [ProcessInfo] {
        var count: Int = 0
        let pids = proc_listallpids(nil, 0)

        guard pids > 0 else { return [] }

        var pidArray = [pid_t](repeating: 0, count: Int(pids))
        let actualCount = proc_listallpids(&pidArray, Int32(pidArray.count * MemoryLayout<pid_t>.size))

        return pidArray.prefix(Int(actualCount)).compactMap { pid in
            fetchProcessInfo(pid: pid)
        }
    }

    private func fetchProcessInfo(pid: pid_t) -> ProcessInfo? {
        var taskInfo = proc_taskinfo()
        let size = MemoryLayout<proc_taskinfo>.size

        guard proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &taskInfo, Int32(size)) == size else {
            return nil
        }

        // 获取进程名称
        var pathBuffer = [CChar](repeating: 0, count: Int(PROC_PIDPATHINFO_MAXSIZE))
        proc_pidpath(pid, &pathBuffer, UInt32(PROC_PIDPATHINFO_MAXSIZE))
        let name = String(cString: pathBuffer).components(separatedBy: "/").last ?? "Unknown"

        return ProcessInfo(
            pid: pid,
            name: name,
            cpuUsage: calculateCPUUsage(taskInfo: taskInfo),
            memoryUsage: taskInfo.pti_resident_size,
            user: getProcessUser(pid: pid)
        )
    }
}
```

#### 5.2 差分更新

```swift
class ProcessListViewModel: ObservableObject {
    @Published var processes: [ProcessInfo] = []

    private var previousProcesses: [pid_t: ProcessInfo] = [:]

    func updateProcessList(_ newProcesses: [ProcessInfo]) {
        let newDict = Dictionary(uniqueKeysWithValues: newProcesses.map { ($0.pid, $0) })

        // 计算差异
        let added = newProcesses.filter { previousProcesses[$0.pid] == nil }
        let removed = previousProcesses.keys.filter { newDict[$0] == nil }
        let updated = newProcesses.filter {
            guard let old = previousProcesses[$0.pid] else { return false }
            return old.cpuUsage != $0.cpuUsage || old.memoryUsage != $0.memoryUsage
        }

        // 应用差分更新
        withAnimation {
            processes = newProcesses
        }

        previousProcesses = newDict
    }
}
```

#### 5.3 安全终止进程

```swift
class ProcessController {
    enum TerminationError: Error {
        case systemProcess
        case permissionDenied
        case processNotFound
    }

    func terminateProcess(pid: pid_t) throws {
        // 检查是否为系统关键进程
        guard !isSystemCriticalProcess(pid: pid) else {
            throw TerminationError.systemProcess
        }

        // 尝试优雅终止 (SIGTERM)
        let result = kill(pid, SIGTERM)

        if result != 0 {
            if errno == EPERM {
                throw TerminationError.permissionDenied
            } else if errno == ESRCH {
                throw TerminationError.processNotFound
            }
        }

        // 等待 3 秒后检查进程是否仍存在
        DispatchQueue.global().asyncAfter(deadline: .now() + 3) {
            if self.processExists(pid: pid) {
                // 强制终止 (SIGKILL)
                kill(pid, SIGKILL)
            }
        }
    }

    private func isSystemCriticalProcess(pid: pid_t) -> Bool {
        let criticalProcesses: Set<pid_t> = [0, 1] // kernel, launchd
        return criticalProcesses.contains(pid) || pid < 100
    }
}
```

### 6. 网络监控模块

#### 6.1 网络接口信息采集

```swift
import SystemConfiguration

struct NetworkInterface {
    let name: String
    let ipAddress: String?
    let macAddress: String?
    let bytesReceived: UInt64
    let bytesSent: UInt64
    let packetsReceived: UInt64
    let packetsSent: UInt64
    let errors: UInt64
}

class NetworkMonitor {
    func fetchNetworkInterfaces() -> [NetworkInterface] {
        var interfaces: [NetworkInterface] = []
        var ifaddr: UnsafeMutablePointer<ifaddrs>?

        guard getifaddrs(&ifaddr) == 0 else { return [] }
        defer { freeifaddrs(ifaddr) }

        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }

            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)

            // 跳过回环接口
            if name == "lo0" { continue }

            // 获取统计信息
            if let stats = getInterfaceStats(name: name) {
                interfaces.append(NetworkInterface(
                    name: name,
                    ipAddress: getIPAddress(interface: interface),
                    macAddress: getMACAddress(name: name),
                    bytesReceived: stats.bytesReceived,
                    bytesSent: stats.bytesSent,
                    packetsReceived: stats.packetsReceived,
                    packetsSent: stats.packetsSent,
                    errors: stats.errors
                ))
            }
        }

        return interfaces
    }

    private func getInterfaceStats(name: String) -> (
        bytesReceived: UInt64,
        bytesSent: UInt64,
        packetsReceived: UInt64,
        packetsSent: UInt64,
        errors: UInt64
    )? {
        var ifr = ifreq()
        name.withCString { ptr in
            strncpy(&ifr.ifr_name.0, ptr, Int(IFNAMSIZ))
        }

        // 使用 sysctl 获取网络统计
        var mib = [CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST2, 0]
        var len: size_t = 0

        guard sysctl(&mib, 6, nil, &len, nil, 0) == 0 else { return nil }

        var buffer = [UInt8](repeating: 0, count: len)
        guard sysctl(&mib, 6, &buffer, &len, nil, 0) == 0 else { return nil }

        // 解析统计数据
        // ... 实现细节

        return (0, 0, 0, 0, 0) // 占位符
    }
}
```

#### 6.2 实时速率计算

```swift
class NetworkSpeedCalculator {
    private var lastSnapshot: [String: NetworkInterface] = [:]
    private var lastUpdateTime: Date = Date()

    struct NetworkSpeed {
        let downloadSpeed: Double  // bytes/s
        let uploadSpeed: Double    // bytes/s
        let downloadSpeedFormatted: String
        let uploadSpeedFormatted: String
    }

    func calculateSpeed(currentInterfaces: [NetworkInterface]) -> [String: NetworkSpeed] {
        let now = Date()
        let timeDelta = now.timeIntervalSince(lastUpdateTime)

        guard timeDelta > 0 else { return [:] }

        var speeds: [String: NetworkSpeed] = [:]

        for interface in currentInterfaces {
            guard let last = lastSnapshot[interface.name] else {
                lastSnapshot[interface.name] = interface
                continue
            }

            let downloadBytes = Double(interface.bytesReceived - last.bytesReceived)
            let uploadBytes = Double(interface.bytesSent - last.bytesSent)

            let downloadSpeed = downloadBytes / timeDelta
            let uploadSpeed = uploadBytes / timeDelta

            speeds[interface.name] = NetworkSpeed(
                downloadSpeed: downloadSpeed,
                uploadSpeed: uploadSpeed,
                downloadSpeedFormatted: formatSpeed(downloadSpeed),
                uploadSpeedFormatted: formatSpeed(uploadSpeed)
            )

            lastSnapshot[interface.name] = interface
        }

        lastUpdateTime = now
        return speeds
    }

    private func formatSpeed(_ bytesPerSecond: Double) -> String {
        let units = ["B/s", "KB/s", "MB/s", "GB/s"]
        var value = bytesPerSecond
        var unitIndex = 0

        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }

        return String(format: "%.2f %@", value, units[unitIndex])
    }
}
```

#### 6.3 连接监控

```swift
struct NetworkConnection {
    let localAddress: String
    let localPort: UInt16
    let remoteAddress: String
    let remotePort: UInt16
    let state: String
    let processName: String
    let pid: pid_t
}

class ConnectionMonitor {
    func fetchActiveConnections() -> [NetworkConnection] {
        var connections: [NetworkConnection] = []

        // 使用 lsof 或 netstat 获取连接信息
        let task = Process()
        task.launchPath = "/usr/sbin/lsof"
        task.arguments = ["-i", "-n", "-P"]

        let pipe = Pipe()
        task.standardOutput = pipe
        task.launch()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: data, encoding: .utf8) else { return [] }

        // 解析输出
        let lines = output.components(separatedBy: "\n")
        for line in lines.dropFirst() {
            if let connection = parseConnectionLine(line) {
                connections.append(connection)
            }
        }

        return connections
    }

    private func parseConnectionLine(_ line: String) -> NetworkConnection? {
        // 解析 lsof 输出格式
        // ... 实现细节
        return nil
    }
}
```

### 7. 磁盘监控模块

#### 7.1 磁盘信息采集

```swift
import DiskArbitration

struct DiskInfo {
    let name: String
    let mountPoint: String
    let fileSystem: String
    let totalSpace: UInt64
    let usedSpace: UInt64
    let availableSpace: UInt64
    let usagePercentage: Double
    let isRemovable: Bool
    let isEjectable: Bool
}

class DiskMonitor {
    func fetchDiskInfo() -> [DiskInfo] {
        var disks: [DiskInfo] = []

        let fileManager = FileManager.default
        guard let mountedVolumes = fileManager.mountedVolumeURLs(
            includingResourceValuesForKeys: [
                .volumeNameKey,
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityKey,
                .volumeIsRemovableKey,
                .volumeIsEjectableKey
            ],
            options: [.skipHiddenVolumes]
        ) else { return [] }

        for volume in mountedVolumes {
            do {
                let resourceValues = try volume.resourceValues(forKeys: [
                    .volumeNameKey,
                    .volumeTotalCapacityKey,
                    .volumeAvailableCapacityKey,
                    .volumeIsRemovableKey,
                    .volumeIsEjectableKey
                ])

                guard let totalSpace = resourceValues.volumeTotalCapacity,
                      let availableSpace = resourceValues.volumeAvailableCapacity else {
                    continue
                }

                let usedSpace = UInt64(totalSpace - availableSpace)
                let usagePercentage = Double(usedSpace) / Double(totalSpace) * 100

                disks.append(DiskInfo(
                    name: resourceValues.volumeName ?? "Unknown",
                    mountPoint: volume.path,
                    fileSystem: getFileSystem(for: volume.path),
                    totalSpace: UInt64(totalSpace),
                    usedSpace: usedSpace,
                    availableSpace: UInt64(availableSpace),
                    usagePercentage: usagePercentage,
                    isRemovable: resourceValues.volumeIsRemovable ?? false,
                    isEjectable: resourceValues.volumeIsEjectable ?? false
                ))
            } catch {
                continue
            }
        }

        return disks
    }

    private func getFileSystem(for path: String) -> String {
        var fs = statfs()
        guard statfs(path, &fs) == 0 else { return "Unknown" }
        return String(cString: &fs.f_fstypename.0)
    }
}
```

#### 7.2 磁盘 I/O 监控

```swift
struct DiskIOStats {
    let readBytes: UInt64
    let writeBytes: UInt64
    let readOperations: UInt64
    let writeOperations: UInt64
    let readTime: UInt64
    let writeTime: UInt64
}

class DiskIOMonitor {
    private var lastStats: [String: DiskIOStats] = [:]
    private var lastUpdateTime: Date = Date()

    func fetchDiskIO() -> [String: DiskIOStats] {
        var stats: [String: DiskIOStats] = [:]

        // 使用 IOKit 获取磁盘 I/O 统计
        let matchingDict = IOServiceMatching("IOBlockStorageDriver")
        var iterator: io_iterator_t = 0

        guard IOServiceGetMatchingServices(kIOMasterPortDefault, matchingDict, &iterator) == KERN_SUCCESS else {
            return [:]
        }

        defer { IOObjectRelease(iterator) }

        var service = IOIteratorNext(iterator)
        while service != 0 {
            defer {
                IOObjectRelease(service)
                service = IOIteratorNext(iterator)
            }

            // 获取磁盘名称
            guard let name = getDiskName(service: service) else { continue }

            // 获取统计信息
            if let ioStats = getIOStats(service: service) {
                stats[name] = ioStats
            }
        }

        return stats
    }

    private func getDiskName(service: io_service_t) -> String? {
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let dict = properties?.takeRetainedValue() as? [String: Any],
              let name = dict["BSD Name"] as? String else {
            return nil
        }
        return name
    }

    private func getIOStats(service: io_service_t) -> DiskIOStats? {
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let dict = properties?.takeRetainedValue() as? [String: Any],
              let statistics = dict["Statistics"] as? [String: Any] else {
            return nil
        }

        return DiskIOStats(
            readBytes: statistics["Bytes (Read)"] as? UInt64 ?? 0,
            writeBytes: statistics["Bytes (Write)"] as? UInt64 ?? 0,
            readOperations: statistics["Operations (Read)"] as? UInt64 ?? 0,
            writeOperations: statistics["Operations (Write)"] as? UInt64 ?? 0,
            readTime: statistics["Total Time (Read)"] as? UInt64 ?? 0,
            writeTime: statistics["Total Time (Write)"] as? UInt64 ?? 0
        )
    }
}
```

#### 7.3 SMART 状态监控

```swift
struct SMARTStatus {
    let temperature: Int?
    let powerOnHours: Int?
    let powerCycleCount: Int?
    let reallocatedSectors: Int?
    let pendingSectors: Int?
    let healthStatus: HealthStatus

    enum HealthStatus {
        case healthy
        case warning
        case critical
        case unknown
    }
}

class SMARTMonitor {
    func fetchSMARTStatus(for disk: String) -> SMARTStatus? {
        // 使用 IOKit 读取 SMART 属性
        // 注意：需要管理员权限

        let matchingDict = IOServiceMatching("IOBlockStorageDevice")
        var iterator: io_iterator_t = 0

        guard IOServiceGetMatchingServices(kIOMasterPortDefault, matchingDict, &iterator) == KERN_SUCCESS else {
            return nil
        }

        defer { IOObjectRelease(iterator) }

        // 查找对应的磁盘设备
        // ... 实现细节

        return SMARTStatus(
            temperature: nil,
            powerOnHours: nil,
            powerCycleCount: nil,
            reallocatedSectors: nil,
            pendingSectors: nil,
            healthStatus: .unknown
        )
    }
}
```

### 8. 传感器与温度监控

#### 8.1 SMC 传感器读取

```swift
import IOKit

class SMCReader {
    private let connection: io_connect_t

    struct SensorData {
        let key: String
        let value: Double
        let unit: String
    }

    init?() {
        var masterPort: mach_port_t = 0
        var iterator: io_iterator_t = 0

        guard IOMasterPort(mach_port_t(MACH_PORT_NULL), &masterPort) == KERN_SUCCESS else {
            return nil
        }

        let matchingDict = IOServiceMatching("AppleSMC")
        guard IOServiceGetMatchingServices(masterPort, matchingDict, &iterator) == KERN_SUCCESS else {
            return nil
        }

        let device = IOIteratorNext(iterator)
        IOObjectRelease(iterator)

        guard device != 0 else { return nil }

        var conn: io_connect_t = 0
        guard IOServiceOpen(device, mach_task_self_, 0, &conn) == KERN_SUCCESS else {
            IOObjectRelease(device)
            return nil
        }

        IOObjectRelease(device)
        self.connection = conn
    }

    deinit {
        IOServiceClose(connection)
    }

    func readTemperature(key: String) -> Double? {
        // 读取 SMC 温度传感器
        // 常见的温度键：
        // TC0P - CPU 接近传感器
        // TG0P - GPU 接近传感器
        // Th1H - 硬盘温度
        // TB1T - 电池温度

        guard let value = readSMCValue(key: key) else { return nil }
        return decodeSP78(value)
    }

    private func readSMCValue(key: String) -> UInt32? {
        // SMC 读取实现
        // ... 底层 IOKit 调用
        return nil
    }

    private func decodeSP78(_ value: UInt32) -> Double {
        // SP78 格式解码（固定点数）
        return Double(value) / 256.0
    }
}
```

#### 8.2 温度监控管理器

```swift
class TemperatureMonitor {
    private let smcReader: SMCReader?

    struct TemperatureReading {
        let cpuTemperature: Double?
        let gpuTemperature: Double?
        let batteryTemperature: Double?
        let ambientTemperature: Double?
        let fanSpeeds: [Int]
    }

    init() {
        self.smcReader = SMCReader()
    }

    func fetchTemperatures() -> TemperatureReading {
        guard let smc = smcReader else {
            return TemperatureReading(
                cpuTemperature: nil,
                gpuTemperature: nil,
                batteryTemperature: nil,
                ambientTemperature: nil,
                fanSpeeds: []
            )
        }

        return TemperatureReading(
            cpuTemperature: smc.readTemperature(key: "TC0P"),
            gpuTemperature: smc.readTemperature(key: "TG0P"),
            batteryTemperature: smc.readTemperature(key: "TB1T"),
            ambientTemperature: smc.readTemperature(key: "TA0P"),
            fanSpeeds: readFanSpeeds()
        )
    }

    private func readFanSpeeds() -> [Int] {
        guard let smc = smcReader else { return [] }

        var speeds: [Int] = []
        // 读取风扇数量
        // 读取每个风扇的转速
        // ... 实现细节

        return speeds
    }
}
```

#### 8.3 电池信息监控

```swift
import IOKit.ps

struct BatteryInfo {
    let isCharging: Bool
    let isPluggedIn: Bool
    let currentCapacity: Int
    let maxCapacity: Int
    let designCapacity: Int
    let cycleCount: Int
    let temperature: Double?
    let voltage: Double?
    let amperage: Double?
    let timeToEmpty: Int?
    let timeToFull: Int?
    let health: String
}

class BatteryMonitor {
    func fetchBatteryInfo() -> BatteryInfo? {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              let source = sources.first else {
            return nil
        }

        guard let info = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any] else {
            return nil
        }

        return BatteryInfo(
            isCharging: info[kIOPSIsChargingKey] as? Bool ?? false,
            isPluggedIn: info[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue,
            currentCapacity: info[kIOPSCurrentCapacityKey] as? Int ?? 0,
            maxCapacity: info[kIOPSMaxCapacityKey] as? Int ?? 0,
            designCapacity: info["DesignCapacity"] as? Int ?? 0,
            cycleCount: info["CycleCount"] as? Int ?? 0,
            temperature: info["Temperature"] as? Double,
            voltage: info[kIOPSVoltageKey] as? Double,
            amperage: info["Amperage"] as? Double,
            timeToEmpty: info[kIOPSTimeToEmptyKey] as? Int,
            timeToFull: info[kIOPSTimeToFullChargeKey] as? Int,
            health: info[kIOPSBatteryHealthKey] as? String ?? "Unknown"
        )
    }
}
```

### 9. 通知与警报系统

#### 9.1 警报规则引擎

```swift
struct AlertRule {
    let id: UUID
    let name: String
    let metric: MetricType
    let condition: AlertCondition
    let threshold: Double
    let duration: TimeInterval
    let enabled: Bool

    enum MetricType {
        case cpuUsage
        case memoryUsage
        case diskUsage(path: String)
        case temperature(sensor: String)
        case networkSpeed
    }

    enum AlertCondition {
        case above
        case below
        case equals
    }
}

class AlertEngine {
    @Published var activeAlerts: [Alert] = []
    private var rules: [AlertRule] = []
    private var metricHistory: [UUID: [MetricSnapshot]] = [:]

    struct MetricSnapshot {
        let timestamp: Date
        let value: Double
    }

    func evaluateRules(systemData: SystemSnapshot) {
        for rule in rules where rule.enabled {
            let currentValue = extractMetricValue(from: systemData, metric: rule.metric)
            recordMetric(ruleId: rule.id, value: currentValue)

            if shouldTriggerAlert(rule: rule) {
                triggerAlert(for: rule, value: currentValue)
            }
        }
    }

    private func shouldTriggerAlert(rule: AlertRule) -> Bool {
        guard let history = metricHistory[rule.id] else { return false }

        let recentHistory = history.filter {
            Date().timeIntervalSince($0.timestamp) <= rule.duration
        }

        guard !recentHistory.isEmpty else { return false }

        return recentHistory.allSatisfy { snapshot in
            switch rule.condition {
            case .above: return snapshot.value > rule.threshold
            case .below: return snapshot.value < rule.threshold
            case .equals: return abs(snapshot.value - rule.threshold) < 0.01
            }
        }
    }

    private func triggerAlert(for rule: AlertRule, value: Double) {
        let alert = Alert(
            id: UUID(),
            ruleId: rule.id,
            title: rule.name,
            message: formatAlertMessage(rule: rule, value: value),
            severity: determineSeverity(rule: rule, value: value),
            timestamp: Date()
        )

        activeAlerts.append(alert)
        sendNotification(alert: alert)
    }
}
```

#### 9.2 通知发送

```swift
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("通知权限已授予")
            }
        }
    }

    func sendAlert(_ alert: Alert) {
        let content = UNMutableNotificationContent()
        content.title = alert.title
        content.body = alert.message
        content.sound = .default

        switch alert.severity {
        case .critical:
            content.interruptionLevel = .critical
        case .warning:
            content.interruptionLevel = .timeSensitive
        case .info:
            content.interruptionLevel = .active
        }

        let request = UNNotificationRequest(
            identifier: alert.id.uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
```

#### 9.3 警报历史管理

```swift
struct Alert: Identifiable, Codable {
    let id: UUID
    let ruleId: UUID
    let title: String
    let message: String
    let severity: Severity
    let timestamp: Date
    var acknowledged: Bool = false

    enum Severity: String, Codable {
        case info
        case warning
        case critical
    }
}

class AlertHistoryManager {
    private let database: HistoryDatabase

    func saveAlert(_ alert: Alert) {
        database.insertAlert(alert)
    }

    func fetchAlerts(from: Date, to: Date) -> [Alert] {
        return database.queryAlerts(from: from, to: to)
    }

    func acknowledgeAlert(id: UUID) {
        database.updateAlert(id: id, acknowledged: true)
    }

    func clearOldAlerts(olderThan days: Int) {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        database.deleteAlerts(before: cutoffDate)
    }
}
```

### 10. 数据持久化策略

#### 10.1 SQLite 数据库设计

```swift
import SQLite

class HistoryDatabase {
    private let db: Connection
    private let snapshotsTable = Table("snapshots")
    private let alertsTable = Table("alerts")

    // 快照表字段
    private let id = Expression<Int64>("id")
    private let timestamp = Expression<Date>("timestamp")
    private let cpuUsage = Expression<Double>("cpu_usage")
    private let memoryUsage = Expression<Double>("memory_usage")
    private let diskUsage = Expression<String>("disk_usage") // JSON
    private let networkStats = Expression<String>("network_stats") // JSON

    init() throws {
        let path = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!.appendingPathComponent("zClarity/history.db")

        try FileManager.default.createDirectory(
            at: path.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        db = try Connection(path.path)
        try createTables()
    }

    private func createTables() throws {
        try db.run(snapshotsTable.create(ifNotExists: true) { t in
            t.column(id, primaryKey: .autoincrement)
            t.column(timestamp, unique: true)
            t.column(cpuUsage)
            t.column(memoryUsage)
            t.column(diskUsage)
            t.column(networkStats)
        })

        try db.run(snapshotsTable.createIndex(timestamp, ifNotExists: true))
    }

    func saveSnapshot(_ snapshot: SystemSnapshot) throws {
        let insert = snapshotsTable.insert(
            timestamp <- snapshot.timestamp,
            cpuUsage <- snapshot.cpu.totalUsage,
            memoryUsage <- snapshot.memory.usagePercentage,
            diskUsage <- try JSONEncoder().encode(snapshot.disks).base64EncodedString(),
            networkStats <- try JSONEncoder().encode(snapshot.network).base64EncodedString()
        )
        try db.run(insert)
    }

    func fetchHistory(from: Date, to: Date) throws -> [SystemSnapshot] {
        let query = snapshotsTable
            .filter(timestamp >= from && timestamp <= to)
            .order(timestamp.asc)

        return try db.prepare(query).map { row in
            // 解析并返回 SystemSnapshot
            SystemSnapshot(/* ... */)
        }
    }
}
```

#### 10.2 数据归档与清理

```swift
class DataArchiver {
    private let database: HistoryDatabase

    func archiveOldData() async {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

        // 将 7 天前的数据降采样并归档
        let oldData = try? database.fetchHistory(
            from: Date.distantPast,
            to: sevenDaysAgo
        )

        guard let data = oldData else { return }

        // 降采样到 10 分钟间隔
        let downsampled = downsampleData(data, interval: 600)

        // 保存到归档表
        try? database.saveToArchive(downsampled)

        // 删除原始数据
        try? database.deleteSnapshots(before: sevenDaysAgo)
    }

    private func downsampleData(_ data: [SystemSnapshot], interval: TimeInterval) -> [SystemSnapshot] {
        var result: [SystemSnapshot] = []
        var bucket: [SystemSnapshot] = []
        var bucketStart = data.first?.timestamp ?? Date()

        for snapshot in data {
            if snapshot.timestamp.timeIntervalSince(bucketStart) >= interval {
                if !bucket.isEmpty {
                    result.append(averageSnapshots(bucket))
                }
                bucket = [snapshot]
                bucketStart = snapshot.timestamp
            } else {
                bucket.append(snapshot)
            }
        }

        if !bucket.isEmpty {
            result.append(averageSnapshots(bucket))
        }

        return result
    }

    private func averageSnapshots(_ snapshots: [SystemSnapshot]) -> SystemSnapshot {
        // 计算平均值
        let avgCPU = snapshots.map { $0.cpu.totalUsage }.reduce(0, +) / Double(snapshots.count)
        let avgMemory = snapshots.map { $0.memory.usagePercentage }.reduce(0, +) / Double(snapshots.count)

        return SystemSnapshot(
            timestamp: snapshots.first!.timestamp,
            cpu: CPUData(totalUsage: avgCPU, /* ... */),
            memory: MemoryData(usagePercentage: avgMemory, /* ... */),
            disks: snapshots.first!.disks,
            network: snapshots.first!.network
        )
    }
}
```

#### 10.3 用户偏好设置

```swift
class PreferencesManager {
    static let shared = PreferencesManager()

    @AppStorage("refreshRate") var refreshRate: Double = 1.0
    @AppStorage("showMenuBarIcon") var showMenuBarIcon: Bool = true
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false
    @AppStorage("enableNotifications") var enableNotifications: Bool = true
    @AppStorage("theme") var theme: String = "system"
    @AppStorage("dataRetentionDays") var dataRetentionDays: Int = 30

    // 警报阈值
    @AppStorage("cpuAlertThreshold") var cpuAlertThreshold: Double = 80.0
    @AppStorage("memoryAlertThreshold") var memoryAlertThreshold: Double = 85.0
    @AppStorage("diskAlertThreshold") var diskAlertThreshold: Double = 90.0
    @AppStorage("temperatureAlertThreshold") var temperatureAlertThreshold: Double = 80.0

    func exportSettings() -> Data? {
        let settings: [String: Any] = [
            "refreshRate": refreshRate,
            "showMenuBarIcon": showMenuBarIcon,
            "launchAtLogin": launchAtLogin,
            "enableNotifications": enableNotifications,
            "theme": theme,
            "dataRetentionDays": dataRetentionDays,
            "cpuAlertThreshold": cpuAlertThreshold,
            "memoryAlertThreshold": memoryAlertThreshold,
            "diskAlertThreshold": diskAlertThreshold,
            "temperatureAlertThreshold": temperatureAlertThreshold
        ]

        return try? JSONSerialization.data(withJSONObject: settings)
    }

    func importSettings(from data: Data) throws {
        guard let settings = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "PreferencesManager", code: 1)
        }

        if let value = settings["refreshRate"] as? Double { refreshRate = value }
        if let value = settings["showMenuBarIcon"] as? Bool { showMenuBarIcon = value }
        // ... 其他设置
    }
}
```

### 11. 错误处理与日志系统

#### 11.1 统一错误处理

```swift
enum MonitorError: LocalizedError {
    case permissionDenied
    case dataCollectionFailed(reason: String)
    case databaseError(underlying: Error)
    case invalidConfiguration
    case systemAPIUnavailable

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "缺少必要的系统权限"
        case .dataCollectionFailed(let reason):
            return "数据采集失败: \(reason)"
        case .databaseError(let error):
            return "数据库错误: \(error.localizedDescription)"
        case .invalidConfiguration:
            return "配置无效"
        case .systemAPIUnavailable:
            return "系统 API 不可用"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .permissionDenied:
            return "请在系统偏好设置中授予必要权限"
        case .dataCollectionFailed:
            return "请检查系统状态并重试"
        case .databaseError:
            return "请尝试重启应用或重置数据库"
        case .invalidConfiguration:
            return "请检查应用配置"
        case .systemAPIUnavailable:
            return "请确保系统版本兼容"
        }
    }
}

class ErrorHandler {
    static let shared = ErrorHandler()

    func handle(_ error: Error, context: String) {
        Logger.shared.error("[\(context)] \(error.localizedDescription)")

        if let monitorError = error as? MonitorError {
            showErrorAlert(monitorError)
        }
    }

    private func showErrorAlert(_ error: MonitorError) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = error.errorDescription ?? "未知错误"
            alert.informativeText = error.recoverySuggestion ?? ""
            alert.alertStyle = .warning
            alert.addButton(withTitle: "确定")
            alert.runModal()
        }
    }
}
```

#### 11.2 日志系统

```swift
import os.log

class Logger {
    static let shared = Logger()

    private let subsystem = "com.zclarity.monitor"
    private let loggers: [String: OSLog] = [
        "general": OSLog(subsystem: "com.zclarity.monitor", category: "general"),
        "data": OSLog(subsystem: "com.zclarity.monitor", category: "data"),
        "ui": OSLog(subsystem: "com.zclarity.monitor", category: "ui"),
        "performance": OSLog(subsystem: "com.zclarity.monitor", category: "performance")
    ]

    func debug(_ message: String, category: String = "general") {
        os_log(.debug, log: loggers[category]!, "%{public}@", message)
    }

    func info(_ message: String, category: String = "general") {
        os_log(.info, log: loggers[category]!, "%{public}@", message)
    }

    func error(_ message: String, category: String = "general") {
        os_log(.error, log: loggers[category]!, "%{public}@", message)
    }

    func fault(_ message: String, category: String = "general") {
        os_log(.fault, log: loggers[category]!, "%{public}@", message)
    }
}
```

#### 11.3 性能监控与诊断

```swift
class PerformanceMonitor {
    static let shared = PerformanceMonitor()

    private var metrics: [String: [TimeInterval]] = [:]

    func measure<T>(_ operation: String, block: () throws -> T) rethrows -> T {
        let start = CFAbsoluteTimeGetCurrent()
        defer {
            let duration = CFAbsoluteTimeGetCurrent() - start
            recordMetric(operation, duration: duration)

            if duration > 0.1 {
                Logger.shared.info("⚠️ 慢操作: \(operation) 耗时 \(String(format: "%.2f", duration * 1000))ms", category: "performance")
            }
        }
        return try block()
    }

    private func recordMetric(_ operation: String, duration: TimeInterval) {
        if metrics[operation] == nil {
            metrics[operation] = []
        }
        metrics[operation]?.append(duration)

        // 保持最近 100 次记录
        if metrics[operation]!.count > 100 {
            metrics[operation]?.removeFirst()
        }
    }

    func getAverageTime(for operation: String) -> TimeInterval? {
        guard let times = metrics[operation], !times.isEmpty else { return nil }
        return times.reduce(0, +) / Double(times.count)
    }

    func printStatistics() {
        for (operation, times) in metrics {
            let avg = times.reduce(0, +) / Double(times.count)
            let max = times.max() ?? 0
            Logger.shared.info("\(operation): 平均 \(String(format: "%.2f", avg * 1000))ms, 最大 \(String(format: "%.2f", max * 1000))ms", category: "performance")
        }
    }
}
```

---

## 性能优化

### 1. 降低 CPU 占用

#### 1.1 动态频率调整

```swift
class AdaptiveRefreshManager {
    enum AppState {
        case active      // 主窗口可见
        case background  // 主窗口隐藏但应用激活
        case inactive    // 应用未激活
    }

    private var currentState: AppState = .active

    func adjustRefreshRate(for state: AppState) {
        currentState = state

        let refreshRates: [RefreshPriority: TimeInterval]

        switch state {
        case .active:
            refreshRates = [
                .high: 1.0,    // CPU/内存: 1秒
                .medium: 2.0,  // 磁盘: 2秒
                .low: 5.0      // 传感器: 5秒
            ]
        case .background:
            refreshRates = [
                .high: 2.0,    // 降低到2秒
                .medium: 5.0,
                .low: 10.0
            ]
        case .inactive:
            refreshRates = [
                .high: 5.0,    // 大幅降低
                .medium: 10.0,
                .low: 30.0
            ]
        }

        // 应用新的刷新频率
        RefreshCoordinator.shared.updateRates(refreshRates)
    }
}

// 监听应用状态变化
NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didActivateApplicationNotification,
    object: nil,
    queue: .main
) { notification in
    if let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
        if app.bundleIdentifier == Bundle.main.bundleIdentifier {
            AdaptiveRefreshManager.shared.adjustRefreshRate(for: .active)
        } else {
            AdaptiveRefreshManager.shared.adjustRefreshRate(for: .inactive)
        }
    }
}
```

#### 1.2 惰性加载

```swift
class LazyDataSubscription {
    private var activeSubscriptions: Set<String> = []

    func activateSubscription(for module: String) {
        guard !activeSubscriptions.contains(module) else { return }

        switch module {
        case "cpu":
            SystemMonitor.shared.startCPUMonitoring()
        case "memory":
            SystemMonitor.shared.startMemoryMonitoring()
        // ...
        default:
            break
        }

        activeSubscriptions.insert(module)
    }

    func deactivateSubscription(for module: String) {
        guard activeSubscriptions.contains(module) else { return }

        switch module {
        case "cpu":
            SystemMonitor.shared.stopCPUMonitoring()
        // ...
        default:
            break
        }

        activeSubscriptions.remove(module)
    }
}

// 在视图中使用
struct CPUDetailView: View {
    @StateObject private var viewModel = CPUViewModel()

    var body: some View {
        // ...
        .onAppear {
            LazyDataSubscription.shared.activateSubscription(for: "cpu")
        }
        .onDisappear {
            LazyDataSubscription.shared.deactivateSubscription(for: "cpu")
        }
    }
}
```

#### 1.3 资源回收

```swift
class DataRetentionManager {
    private let retentionPolicy: [DataType: TimeInterval] = [
        .realtime: 3600,      // 实时数据: 1小时
        .recent: 86400 * 7,   // 近期数据: 7天
        .archive: 86400 * 30  // 归档数据: 30天
    ]

    func cleanupExpiredData() {
        let now = Date()

        // 清理内存中的过期数据
        for (dataType, retention) in retentionPolicy {
            let cutoffDate = now.addingTimeInterval(-retention)
            DataStore.shared.removeData(olderThan: cutoffDate, type: dataType)
        }

        // 压缩归档数据
        HistoryDatabase.shared.compressArchive(olderThan: now.addingTimeInterval(-86400 * 7))

        // 删除超过30天的归档
        HistoryDatabase.shared.deleteArchive(olderThan: now.addingTimeInterval(-86400 * 30))
    }

    func schedulePeriodicCleanup() {
        // 每小时执行一次清理
        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.cleanupExpiredData()
        }
    }
}
```

### 2. 内存优化

#### 2.1 图片资源优化

```swift
class AssetManager {
    private var imageCache: [String: NSImage] = [:]

    func loadImage(named name: String) -> NSImage? {
        // 优先使用 SF Symbols
        if let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil) {
            return symbol
        }

        // 检查缓存
        if let cached = imageCache[name] {
            return cached
        }

        // 加载并缓存
        if let image = NSImage(named: name) {
            imageCache[name] = image
            return image
        }

        return nil
    }

    func clearCache() {
        imageCache.removeAll()
    }
}
```

#### 2.2 表格视图复用

```swift
struct ProcessListView: View {
    @ObservedObject var viewModel: ProcessListViewModel

    var body: some View {
        List {
            ForEach(viewModel.processes, id: \.pid) { process in
                ProcessRowView(process: process)
                    .id(process.pid) // 确保复用
            }
        }
        .listStyle(.inset)
    }
}

struct ProcessRowView: View {
    let process: ProcessInfo

    var body: some View {
        HStack {
            Text(process.name)
                .lineLimit(1)
            Spacer()
            Text("\(process.cpuUsage, specifier: "%.1f")%")
                .foregroundColor(.secondary)
            Text(formatMemory(process.memoryUsage))
                .foregroundColor(.secondary)
        }
    }
}
```

#### 2.3 历史数据压缩

```swift
import Compression

class DataCompressor {
    func compress(data: Data) -> Data? {
        let sourceBuffer = [UInt8](data)
        let destinationBufferSize = sourceBuffer.count
        var destinationBuffer = [UInt8](repeating: 0, count: destinationBufferSize)

        let compressedSize = compression_encode_buffer(
            &destinationBuffer,
            destinationBufferSize,
            sourceBuffer,
            sourceBuffer.count,
            nil,
            COMPRESSION_ZLIB
        )

        guard compressedSize > 0 else { return nil }

        return Data(destinationBuffer.prefix(compressedSize))
    }

    func decompress(data: Data) -> Data? {
        let sourceBuffer = [UInt8](data)
        let destinationBufferSize = sourceBuffer.count * 4 // 假设压缩比为4:1
        var destinationBuffer = [UInt8](repeating: 0, count: destinationBufferSize)

        let decompressedSize = compression_decode_buffer(
            &destinationBuffer,
            destinationBufferSize,
            sourceBuffer,
            sourceBuffer.count,
            nil,
            COMPRESSION_ZLIB
        )

        guard decompressedSize > 0 else { return nil }

        return Data(destinationBuffer.prefix(decompressedSize))
    }
}

// 在数据库中使用
class HistoryDatabase {
    func saveCompressedSnapshot(_ snapshot: SystemSnapshot) {
        let encoder = JSONEncoder()
        guard let jsonData = try? encoder.encode(snapshot),
              let compressed = DataCompressor().compress(data: jsonData) else {
            return
        }

        // 存储压缩后的数据
        saveToDatabase(compressed)
    }
}
```

### 3. 启动速度优化

#### 3.1 延迟加载

```swift
@main
struct zClarityApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            // 只加载概览页
            OverviewView()
                .frame(minWidth: 800, minHeight: 600)
        }

        // 菜单栏立即显示
        MenuBarExtra {
            MenuBarPopoverView()
        } label: {
            MenuBarIconView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 异步初始化数据采集
        DispatchQueue.global(qos: .userInitiated).async {
            SystemMonitor.shared.initialize()
        }

        // 延迟加载其他模块
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.loadSecondaryModules()
        }
    }

    private func loadSecondaryModules() {
        // 加载进程监控
        ProcessMonitor.shared.initialize()

        // 加载历史数据
        HistoryDatabase.shared.loadRecentHistory()

        // 注册通知
        NotificationManager.shared.registerNotifications()
    }
}
```

#### 3.2 异步初始化

```swift
class SystemMonitor {
    private var isInitialized = false

    func initialize() {
        guard !isInitialized else { return }

        // 分阶段初始化
        initializePhase1() // 核心功能
        initializePhase2() // 次要功能
        initializePhase3() // 可选功能

        isInitialized = true
    }

    private func initializePhase1() {
        // CPU 和内存监控 (必需)
        MonitorKit.shared.initializeCPUMonitoring()
        MonitorKit.shared.initializeMemoryMonitoring()
    }

    private func initializePhase2() {
        // 磁盘和网络监控
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            MonitorKit.shared.initializeDiskMonitoring()
            MonitorKit.shared.initializeNetworkMonitoring()
        }
    }

    private func initializePhase3() {
        // 传感器和电池监控 (可选)
        DispatchQueue.global().asyncAfter(deadline: .now() + 1.0) {
            MonitorKit.shared.initializeSensorMonitoring()
            MonitorKit.shared.initializeBatteryMonitoring()
        }
    }
}
```

### 4. 性能监控与调试

#### 4.1 性能指标收集

```swift
class PerformanceMonitor {
    struct Metrics {
        var cpuUsage: Double
        var memoryUsage: UInt64
        var frameRate: Double
        var dataCollectionTime: TimeInterval
        var renderTime: TimeInterval
    }

    private var metrics = Metrics(
        cpuUsage: 0,
        memoryUsage: 0,
        frameRate: 0,
        dataCollectionTime: 0,
        renderTime: 0
    )

    func measureDataCollection(_ block: () -> Void) -> TimeInterval {
        let start = CFAbsoluteTimeGetCurrent()
        block()
        let end = CFAbsoluteTimeGetCurrent()
        return end - start
    }

    func logMetrics() {
        #if DEBUG
        print("""
        Performance Metrics:
        - CPU Usage: \(metrics.cpuUsage)%
        - Memory Usage: \(formatMemory(metrics.memoryUsage))
        - Frame Rate: \(metrics.frameRate) fps
        - Data Collection: \(metrics.dataCollectionTime * 1000) ms
        - Render Time: \(metrics.renderTime * 1000) ms
        """)
        #endif
    }
}
```

#### 4.2 内存泄漏检测

```swift
#if DEBUG
class LeakDetector {
    private static var allocations: [String: Int] = [:]

    static func track(_ object: AnyObject, name: String) {
        let key = "\(name)-\(ObjectIdentifier(object).hashValue)"
        allocations[key] = (allocations[key] ?? 0) + 1

        // 使用 weak 引用监控释放
        weak var weakRef = object
        DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
            if weakRef != nil {
                print("⚠️ Potential leak detected: \(name)")
            } else {
                allocations.removeValue(forKey: key)
            }
        }
    }

    static func printReport() {
        print("=== Leak Detection Report ===")
        for (key, count) in allocations {
            print("\(key): \(count) instances")
        }
    }
}
#endif
```

---

## 功能模块详解

### 1. 概览页 (Overview)

#### 1.1 系统摘要卡片
```swift
struct SystemSummaryCard: View {
    @ObservedObject var systemInfo: SystemInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: “desktopcomputer”)
                    .font(.title2)
                Text(systemInfo.hostName)
                    .font(.headline)
            }

            Divider()

            InfoRow(label: “系统版本”, value: systemInfo.osVersion)
            InfoRow(label: “运行时间”, value: systemInfo.uptime)
            InfoRow(label: “CPU 型号”, value: systemInfo.cpuModel)
            InfoRow(label: “总内存”, value: formatMemory(systemInfo.totalMemory))
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}
```

#### 1.2 关键指标环形进度条
```swift
struct CircularProgressCard: View {
    let title: String
    let value: Double
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                        .frame(width: 100, height: 100)

                    Circle()
                        .trim(from: 0, to: value / 100)
                        .stroke(
                            progressColor(for: value),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(), value: value)

                    VStack {
                        Image(systemName: icon)
                            .font(.title2)
                        Text(“\(Int(value))%”)
                            .font(.headline)
                    }
                }

                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func progressColor(for value: Double) -> Color {
        switch value {
        case 0..<60: return .green
        case 60..<80: return .yellow
        default: return .red
        }
    }
}
```

#### 1.3 最近警报区域
```swift
struct AlertsSection: View {
    @ObservedObject var alertManager: AlertManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: “exclamationmark.triangle.fill”)
                    .foregroundColor(.orange)
                Text(“最近警报”)
                    .font(.headline)
                Spacer()
                if !alertManager.alerts.isEmpty {
                    Button(“清除全部”) {
                        alertManager.clearAll()
                    }
                }
            }

            if alertManager.alerts.isEmpty {
                Text(“暂无警报”)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(alertManager.alerts) { alert in
                    AlertRow(alert: alert)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}
```

### 2. CPU 详情页

#### 2.1 核心视图
```swift
struct CPUCoreView: View {
    @ObservedObject var viewModel: CPUViewModel

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
            ForEach(Array(viewModel.coreUsages.enumerated()), id: \.offset) { index, usage in
                VStack(spacing: 8) {
                    Text(“核心 \(index)”)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                            .frame(width: 60, height: 60)

                        Circle()
                            .trim(from: 0, to: usage / 100)
                            .stroke(progressColor(for: usage), lineWidth: 8)
                            .frame(width: 60, height: 60)
                            .rotationEffect(.degrees(-90))

                        Text(“\(Int(usage))%”)
                            .font(.caption)
                            .bold()
                    }

                    if let frequency = viewModel.coreFrequencies?[index] {
                        Text(“\(frequency, specifier: “%.2f”) GHz”)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    if let temp = viewModel.coreTemperatures?[index] {
                        HStack(spacing: 2) {
                            Image(systemName: “thermometer”)
                                .font(.caption2)
                            Text(“\(Int(temp))°C”)
                                .font(.caption2)
                        }
                        .foregroundColor(tempColor(for: temp))
                    }
                }
            }
        }
    }
}
```

#### 2.2 负载分布饼图
```swift
struct CPULoadDistribution: View {
    let userLoad: Double
    let systemLoad: Double
    let idle: Double

    var body: some View {
        VStack(spacing: 16) {
            Text(“负载分布”)
                .font(.headline)

            ZStack {
                PieChart(
                    data: [
                        PieSlice(value: userLoad, color: .blue, label: “用户”),
                        PieSlice(value: systemLoad, color: .orange, label: “系统”),
                        PieSlice(value: idle, color: .gray, label: “空闲”)
                    ]
                )
                .frame(width: 200, height: 200)
            }

            HStack(spacing: 24) {
                LegendItem(color: .blue, label: “用户”, value: “\(Int(userLoad))%”)
                LegendItem(color: .orange, label: “系统”, value: “\(Int(systemLoad))%”)
                LegendItem(color: .gray, label: “空闲”, value: “\(Int(idle))%”)
            }
        }
    }
}
```

#### 2.3 频率缩放曲线
```swift
struct FrequencyScalingChart: View {
    @ObservedObject var viewModel: CPUViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(“频率变化”)
                .font(.headline)

            Chart(viewModel.frequencyHistory) { dataPoint in
                LineMark(
                    x: .value(“时间”, dataPoint.timestamp),
                    y: .value(“频率”, dataPoint.frequency)
                )
                .foregroundStyle(.blue)
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let freq = value.as(Double.self) {
                            Text(“\(freq, specifier: “%.1f”) GHz”)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}
```

### 3. 内存详情页

#### 3.1 内存压力彩色区域图
```swift
struct MemoryPressureChart: View {
    @ObservedObject var viewModel: MemoryViewModel

    var body: some View {
        Chart {
            ForEach(viewModel.historyData) { dataPoint in
                AreaMark(
                    x: .value(“时间”, dataPoint.timestamp),
                    y: .value(“已用”, dataPoint.used)
                )
                .foregroundStyle(
                    .linearGradient(
                        colors: pressureGradient(for: dataPoint.pressure),
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
            }
        }
        .frame(height: 250)
    }

    private func pressureGradient(for pressure: MemoryPressure) -> [Color] {
        switch pressure {
        case .normal:
            return [.green.opacity(0.3), .green]
        case .warning:
            return [.yellow.opacity(0.3), .yellow]
        case .critical:
            return [.red.opacity(0.3), .red]
        }
    }
}
```

#### 3.2 压缩内存详情
```swift
struct CompressedMemoryCard: View {
    let compressed: UInt64
    let decompressed: UInt64

    var compressionRatio: Double {
        guard compressed > 0 else { return 0 }
        return Double(decompressed) / Double(compressed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(“压缩内存”)
                .font(.headline)

            HStack {
                VStack(alignment: .leading) {
                    Text(“压缩后”)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatMemory(compressed))
                        .font(.title3)
                        .bold()
                }

                Spacer()

                Image(systemName: “arrow.right”)
                    .foregroundColor(.secondary)

                Spacer()

                VStack(alignment: .trailing) {
                    Text(“压缩前”)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatMemory(decompressed))
                        .font(.title3)
                        .bold()
                }
            }

            Divider()

            HStack {
                Text(“压缩比”)
                    .foregroundColor(.secondary)
                Spacer()
                Text(“\(compressionRatio, specifier: “%.2f”):1”)
                    .bold()
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}
```

### 4. 磁盘详情页

#### 4.1 大文件分析 (Sunburst Chart)
```swift
struct DiskUsageAnalyzer: View {
    @StateObject private var scanner = DirectoryScanner()
    @State private var selectedPath: String?

    var body: some View {
        VStack {
            HStack {
                TextField(“扫描路径”, text: $scanner.scanPath)
                    .textFieldStyle(.roundedBorder)

                Button(“扫描”) {
                    scanner.startScan()
                }
                .disabled(scanner.isScanning)
            }
            .padding()

            if scanner.isScanning {
                ProgressView(“扫描中...”)
            } else if let root = scanner.rootNode {
                SunburstChart(node: root, selectedPath: $selectedPath)
                    .frame(height: 400)

                if let path = selectedPath {
                    FileDetailsView(path: path)
                }
            }
        }
    }
}

class DirectoryScanner: ObservableObject {
    @Published var scanPath: String = NSHomeDirectory()
    @Published var isScanning = false
    @Published var rootNode: FileNode?

    func startScan() {
        isScanning = true

        DispatchQueue.global(qos: .userInitiated).async {
            let node = self.scanDirectory(at: self.scanPath)

            DispatchQueue.main.async {
                self.rootNode = node
                self.isScanning = false
            }
        }
    }

    private func scanDirectory(at path: String) -> FileNode {
        // 递归扫描目录
        // 返回文件树结构
    }
}
```

#### 4.2 S.M.A.R.T. 健康度
```swift
struct DiskHealthCard: View {
    let smartData: SMARTData

    var healthRating: HealthRating {
        // 根据 S.M.A.R.T. 数据计算健康度
        if smartData.reallocatedSectors > 10 || smartData.pendingSectors > 5 {
            return .poor
        } else if smartData.temperature > 50 || smartData.powerOnHours > 40000 {
            return .fair
        } else if smartData.temperature > 45 || smartData.powerOnHours > 20000 {
            return .good
        } else {
            return .excellent
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: “heart.fill”)
                    .foregroundColor(healthRating.color)
                Text(“磁盘健康度”)
                    .font(.headline)
                Spacer()
                Text(healthRating.description)
                    .font(.title3)
                    .bold()
                    .foregroundColor(healthRating.color)
            }

            Divider()

            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                GridRow {
                    Text(“温度”)
                    Text(“\(smartData.temperature)°C”)
                        .foregroundColor(tempColor(for: Double(smartData.temperature)))
                }

                GridRow {
                    Text(“通电时间”)
                    Text(“\(smartData.powerOnHours) 小时”)
                }

                GridRow {
                    Text(“重新分配扇区”)
                    Text(“\(smartData.reallocatedSectors)”)
                        .foregroundColor(smartData.reallocatedSectors > 0 ? .orange : .green)
                }

                GridRow {
                    Text(“待处理扇区”)
                    Text(“\(smartData.pendingSectors)”)
                        .foregroundColor(smartData.pendingSectors > 0 ? .red : .green)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}

enum HealthRating {
    case excellent, good, fair, poor

    var description: String {
        switch self {
        case .excellent: return “优秀”
        case .good: return “良好”
        case .fair: return “一般”
        case .poor: return “较差”
        }
    }

    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .yellow
        case .poor: return .red
        }
    }
}
```

### 5. 网络详情页

#### 5.1 连接列表
```swift
struct NetworkConnectionsView: View {
    @ObservedObject var viewModel: NetworkViewModel
    @State private var filterProcess: String = “”

    var filteredConnections: [NetworkConnection] {
        if filterProcess.isEmpty {
            return viewModel.connections
        }
        return viewModel.connections.filter {
            $0.processName.localizedCaseInsensitiveContains(filterProcess)
        }
    }

    var body: some View {
        VStack {
            HStack {
                TextField(“按进程过滤”, text: $filterProcess)
                    .textFieldStyle(.roundedBorder)

                Picker(“协议”, selection: $viewModel.protocolFilter) {
                    Text(“全部”).tag(NetworkProtocol.all)
                    Text(“TCP”).tag(NetworkProtocol.tcp)
                    Text(“UDP”).tag(NetworkProtocol.udp)
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
            }
            .padding()

            Table(filteredConnections) {
                TableColumn(“进程”, value: \.processName)
                TableColumn(“协议”, value: \.protocol)
                TableColumn(“本地地址”) { conn in
                    Text(“\(conn.localAddress):\(conn.localPort)”)
                }
                TableColumn(“远程地址”) { conn in
                    Text(“\(conn.remoteAddress):\(conn.remotePort)”)
                }
                TableColumn(“状态”, value: \.state)
            }
        }
    }
}
```

#### 5.2 流量排行榜
```swift
struct TrafficRankingView: View {
    @ObservedObject var viewModel: NetworkViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(“流量排行”)
                .font(.headline)

            List {
                ForEach(viewModel.processTraffic.sorted(by: { $0.totalBytes > $1.totalBytes })) { traffic in
                    HStack {
                        Image(nsImage: traffic.icon)
                            .resizable()
                            .frame(width: 32, height: 32)

                        VStack(alignment: .leading) {
                            Text(traffic.processName)
                                .font(.headline)
                            HStack {
                                Label(“\(formatBytes(traffic.uploadBytes))”, systemImage: “arrow.up”)
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                Label(“\(formatBytes(traffic.downloadBytes))”, systemImage: “arrow.down”)
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }

                        Spacer()

                        Text(formatBytes(traffic.totalBytes))
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
}
```

### 6. 传感器页面

#### 6.1 风扇控制 (高级功能)
```swift
struct FanControlView: View {
    @ObservedObject var viewModel: SensorViewModel
    @State private var showWarning = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(“风扇控制”)
                    .font(.headline)
                Spacer()
                Toggle(“手动模式”, isOn: $viewModel.manualFanControl)
                    .onChange(of: viewModel.manualFanControl) { newValue in
                        if newValue {
                            showWarning = true
                        }
                    }
            }

            if viewModel.manualFanControl {
                ForEach(viewModel.fans) { fan in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(fan.name)
                            Spacer()
                            Text(“\(fan.currentRPM) RPM”)
                                .foregroundColor(.secondary)
                        }

                        Slider(
                            value: Binding(
                                get: { Double(fan.targetRPM) },
                                set: { viewModel.setFanSpeed(fan.id, rpm: Int($0)) }
                            ),
                            in: Double(fan.minRPM)...Double(fan.maxRPM),
                            step: 100
                        )

                        HStack {
                            Text(“\(fan.minRPM)”)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(“\(fan.maxRPM)”)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
        .alert(“警告”, isPresented: $showWarning) {
            Button(“我了解风险”, role: .destructive) {
                // 确认启用手动模式
            }
            Button(“取消”, role: .cancel) {
                viewModel.manualFanControl = false
            }
        } message: {
            Text(“手动控制风扇可能导致硬件过热损坏。请确保您了解相关风险。”)
        }
    }
}
```

### 7. 电池页面

#### 7.1 健康度评级
```swift
struct BatteryHealthCard: View {
    let batteryInfo: BatteryInfo

    var healthPercentage: Double {
        Double(batteryInfo.currentCapacity) / Double(batteryInfo.designCapacity) * 100
    }

    var healthRating: String {
        switch healthPercentage {
        case 90...100: return “优秀”
        case 80..<90: return “良好”
        case 60..<80: return “一般”
        default: return “较差”
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: “battery.100”)
                    .font(.title2)
                Text(“电池健康度”)
                    .font(.headline)
                Spacer()
                Text(healthRating)
                    .font(.title3)
                    .bold()
                    .foregroundColor(healthColor)
            }

            ProgressView(value: healthPercentage, total: 100) {
                HStack {
                    Text(“健康度”)
                    Spacer()
                    Text(“\(Int(healthPercentage))%”)
                }
            }
            .tint(healthColor)

            Divider()

            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                GridRow {
                    Text(“设计容量”)
                    Spacer()
                    Text(“\(batteryInfo.designCapacity) mAh”)
                }

                GridRow {
                    Text(“当前容量”)
                    Spacer()
                    Text(“\(batteryInfo.currentCapacity) mAh”)
                }

                GridRow {
                    Text(“循环次数”)
                    Spacer()
                    Text(“\(batteryInfo.cycleCount)”)
                        .foregroundColor(cycleCountColor)
                }

                GridRow {
                    Text(“温度”)
                    Spacer()
                    Text(“\(batteryInfo.temperature, specifier: “%.1f”)°C”)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }

    private var healthColor: Color {
        switch healthPercentage {
        case 90...100: return .green
        case 80..<90: return .blue
        case 60..<80: return .yellow
        default: return .red
        }
    }

    private var cycleCountColor: Color {
        switch batteryInfo.cycleCount {
        case 0..<300: return .green
        case 300..<600: return .yellow
        default: return .orange
        }
    }
}
```

### 8. 进程监控

#### 8.1 进程树视图
```swift
struct ProcessTreeView: View {
    @ObservedObject var viewModel: ProcessViewModel
    @State private var expandedProcesses: Set<pid_t> = []

    var body: some View {
        List(viewModel.processTree, children: \.children) { process in
            ProcessTreeRow(
                process: process,
                isExpanded: expandedProcesses.contains(process.pid),
                onToggle: {
                    if expandedProcesses.contains(process.pid) {
                        expandedProcesses.remove(process.pid)
                    } else {
                        expandedProcesses.insert(process.pid)
                    }
                }
            )
        }
    }
}

struct ProcessTreeRow: View {
    let process: ProcessInfo
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack {
            if process.children != nil {
                Button(action: onToggle) {
                    Image(systemName: isExpanded ? “chevron.down” : “chevron.right”)
                        .font(.caption)
                }
                .buttonStyle(.plain)
            } else {
                Spacer()
                    .frame(width: 20)
            }

            Image(nsImage: process.icon)
                .resizable()
                .frame(width: 24, height: 24)

            Text(process.name)

            Spacer()

            Text(“\(process.cpuUsage, specifier: “%.1f”)%”)
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .trailing)

            Text(formatMemory(process.memoryUsage))
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .trailing)
        }
        .background(process.isHighlighted ? Color.yellow.opacity(0.2) : Color.clear)
    }
}
```

#### 8.2 资源突增检测
```swift
class ProcessSpikeDetector: ObservableObject {
    @Published var spikedProcesses: Set<pid_t> = []

    private var previousSnapshots: [pid_t: ProcessSnapshot] = [:]

    func detectSpikes(currentProcesses: [ProcessInfo]) {
        var newSpikes: Set<pid_t> = []

        for process in currentProcesses {
            guard let previous = previousSnapshots[process.pid] else {
                // 新进程，记录快照
                previousSnapshots[process.pid] = ProcessSnapshot(
                    cpuUsage: process.cpuUsage,
                    memoryUsage: process.memoryUsage,
                    timestamp: Date()
                )
                continue
            }

            // 检测 CPU 突增
            let cpuIncrease = process.cpuUsage - previous.cpuUsage
            if cpuIncrease > 50 {
                newSpikes.insert(process.pid)
            }

            // 检测内存突增
            let memoryIncrease = Double(process.memoryUsage - previous.memoryUsage) / Double(previous.memoryUsage)
            if memoryIncrease > 0.5 {
                newSpikes.insert(process.pid)
            }

            // 更新快照
            previousSnapshots[process.pid] = ProcessSnapshot(
                cpuUsage: process.cpuUsage,
                memoryUsage: process.memoryUsage,
                timestamp: Date()
            )
        }

        spikedProcesses = newSpikes

        // 5秒后清除高亮
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.spikedProcesses.removeAll()
        }
    }
}
```

六、开发阶段与里程碑调整
建议分四个阶段，但每个阶段交付更完整的功能：

第一阶段（MVP - 核心监控）
主窗口与侧边栏框架

概览、CPU、内存、磁盘基础监控（无历史图表）

菜单栏图标 + 弹出迷你面板

基础设置（刷新频率、开机启动）

第二阶段（数据可视化增强）
所有页面的实时图表（支持缩放/悬停）

历史数据存储与查看（最近 1 小时）

偏好设置完整版（主题、图表类型）

传感器和网络监控

第三阶段（进程与高级功能）
进程管理（列表、排序、结束进程）

电池监控（笔记本）

通知系统（阈值警告）

数据导出（CSV/JSON）

第四阶段（智能分析与扩展）
性能评分与瓶颈分析

桌面小组件（支持 macOS 14 Widget）

大文件分析、网络连接列表

自动更新与日志记录

七、总结
本优化方案在保持原有设计意图的基础上，从用户体验、性能效率和代码可维护性三方面进行了深度改进。通过引入现代化 UI 组件、分层数据管理、异步采集和硬件加速渲染，确保应用既美观又流畅。同时，细化了各个功能模块的呈现方式，并补充了缺失的功能点（如 S.M.A.R.T. 健康度、进程树等），使 zState 成为一款专业且易用的系统监控工具。

建议开发团队采用 SwiftUI + Combine 架构，充分利用 macOS 最新特性，并遵循苹果的 Human Interface Guidelines，打造出符合用户预期的精品应用。