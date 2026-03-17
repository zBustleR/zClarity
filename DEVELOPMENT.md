# zClarity 开发指南

## 项目状态

✅ **MVP 第一阶段已完成**
✅ **第二阶段数据可视化增强 80% 完成**

### 已完成功能

#### 第一阶段 (MVP)
- 项目基础架构
- MonitorKit 数据采集框架（CPU、内存、磁盘）
- 核心 UI 框架（三栏布局、导航系统）
- 功能页面（概览、CPU、内存、磁盘详情）
- 菜单栏集成

#### 第二阶段 (数据可视化)
- LTTB 降采样算法
- 三种图表组件（基础、交互式、多线）
- 网络监控（实时速度、流量统计、接口列表）
- 历史数据系统（3600 点环形缓冲区）
- 图表交互（悬停、高亮、渐变）

## 快速开始

### 1. 编译项目

```bash
swift build
```

### 2. 运行应用

```bash
swift run zClarity
```

### 3. 在 Xcode 中打开

```bash
open Package.swift
```

或直接在 Xcode 中打开 `Package.swift` 文件。

## 项目结构

```
zClarity/
├── Package.swift                    # Swift Package Manager 配置
├── README.md                        # 项目说明
├── DEVELOPMENT.md                   # 开发指南（本文件）
└── zClarity/
    └── Sources/
        ├── App/                     # 应用入口
        │   ├── zClarityApp.swift
        │   └── AppDelegate.swift
        ├── Models/                  # 数据模型
        │   └── SystemModels.swift
        ├── MonitorKit/              # 数据采集框架
        │   ├── MonitorKit.swift
        │   ├── RingBuffer.swift
        │   └── SystemMonitor.swift
        ├── Utils/                   # 工具类
        │   ├── FormatUtils.swift
        │   └── LTTBDownsampler.swift
        └── Views/                   # 视图层
            ├── ContentView.swift
            ├── SidebarView.swift
            ├── DetailView.swift
            ├── PreferencesView.swift
            ├── Components/
            │   ├── InfoCard.swift
            │   ├── LineChartView.swift
            │   ├── InteractiveLineChartView.swift
            │   └── MultiLineChartView.swift
            ├── Pages/
            │   ├── OverviewView.swift
            │   ├── CPUDetailView.swift
            │   ├── MemoryDetailView.swift
            │   ├── DiskDetailView.swift
            │   ├── NetworkDetailView.swift
            │   └── PlaceholderViews.swift
            └── MenuBar/
                ├── MenuBarIconView.swift
                └── MenuBarPopoverView.swift
```

## 技术栈

- **语言**: Swift 5.9+
- **框架**: SwiftUI
- **最低系统**: macOS 13.0 (Ventura)
- **架构**: MVVM + Combine

## 核心功能

### 1. 数据采集 (MonitorKit)

- **CPU**: 使用 `host_processor_info` 采集 CPU 使用率
- **内存**: 使用 `host_statistics64` 采集内存信息
- **磁盘**: 使用 `getfsstat64` 采集磁盘信息
- **网络**: 使用 `getifaddrs` 采集网络接口和流量
- **环形缓冲区**: 存储最近 3600 个数据点（1 小时）

### 2. 数据可视化

- **LTTB 降采样**: Largest Triangle Three Buckets 算法
- **LineChartView**: 基础折线图，支持渐变填充
- **InteractiveLineChartView**: 支持鼠标悬停交互
- **MultiLineChartView**: 多数据系列图表
- **实时更新**: 每秒刷新一次

### 3. UI 组件

- **三栏布局**: NavigationSplitView
- **侧边栏**: 8 个导航项
- **信息卡片**: 可复用的 InfoCard 组件
- **菜单栏**: MenuBarExtra 集成
- **指标卡片**: MetricCard 显示关键指标

### 4. 性能优化

- 数据采集频率: 1 秒
- 主线程隔离: @MainActor
- 异步初始化: Task + async/await
- 降采样: 减少图表渲染点数

## 已知问题

1. ⚠️ 内存占用约 93MB - 需要进一步优化到 <50MB
2. ⚠️ 传感器监控未实现 - 需要 SMC 框架
3. ⚠️ 历史数据未持久化 - 需要 SQLite 数据库

## 下一步开发

### 第二阶段剩余工作

- [ ] 传感器监控 (SMC 温度、风扇)
- [ ] 历史数据持久化 (SQLite)
- [ ] 完整偏好设置系统
- [ ] 主题系统

### 第三阶段：进程监控与高级功能

- [ ] 进程列表 (proc_pidinfo)
- [ ] 进程详情与搜索
- [ ] 电池监控 (IOPowerSources)
- [ ] 通知系统
- [ ] 数据导出 (CSV/JSON)

### 第四阶段：智能分析与扩展

- [ ] 性能分析与评分
- [ ] 瓶颈检测
- [ ] 优化建议
- [ ] 桌面小组件 (macOS 14+)

## 调试技巧

### 查看应用日志

```bash
log show --predicate 'process == "zClarity"' --last 1m --style compact
```

### 检查内存占用

```bash
ps aux | grep zClarity | grep -v grep
```

### 杀死应用

```bash
killall zClarity
```

## 贡献指南

1. 遵循 Swift 代码规范
2. 使用有意义的提交信息
3. 添加必要的注释
4. 保持代码简洁

## 许可证

待定
