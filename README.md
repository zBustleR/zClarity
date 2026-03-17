# zClarity - macOS 系统监控工具

一款专为 macOS 设计的原生系统监控工具，提供实时、直观、美观的系统性能监控体验。

## 项目状态

🚧 **当前版本**: MVP (最小可行产品) - 第一阶段开发中

### 已完成功能

✅ **大模块 1: 项目基础架构**
- 项目目录结构
- 基础数据模型 (CPUInfo, MemoryInfo, DiskInfo, NetworkInfo)
- 应用入口和生命周期管理

✅ **大模块 2: MonitorKit 数据采集框架**
- MonitorKit 核心框架
- CPU 信息采集 (使用 host_statistics)
- 内存信息采集 (使用 vm_statistics64)
- 磁盘信息采集 (使用 statfs)
- 环形缓冲区 (RingBuffer) 实现
- SystemMonitor 单例管理器

✅ **大模块 3: 核心 UI 框架**
- 主窗口和侧边栏
- 导航系统
- 基础卡片组件 (InfoCard, MetricCard)
- 迷你折线图组件

✅ **大模块 4: 功能页面**
- 概览页 (OverviewView)
- CPU 详情页 (CPUDetailView)
- 内存详情页 (MemoryDetailView)
- 磁盘详情页 (DiskDetailView)
- 其他页面占位视图

✅ **大模块 5: 菜单栏集成**
- 菜单栏图标 (显示 CPU 使用率)
- 弹出面板 (显示关键指标)
- 基础偏好设置

## 技术栈

- **UI 框架**: SwiftUI (macOS 12+)
- **响应式编程**: Combine
- **系统 API**: IOKit, sysctl, libproc, Darwin
- **最低系统要求**: macOS 12 (Monterey)

## 项目结构

```
zClarity/
├── Package.swift                 # Swift Package Manager 配置
├── zClarity/
│   └── Sources/
│       ├── App/                  # 应用入口
│       │   ├── zClarityApp.swift
│       │   └── AppDelegate.swift
│       ├── Models/               # 数据模型
│       │   └── SystemModels.swift
│       ├── MonitorKit/           # 数据采集框架
│       │   ├── MonitorKit.swift
│       │   ├── RingBuffer.swift
│       │   └── SystemMonitor.swift
│       ├── Views/                # 视图层
│       │   ├── ContentView.swift
│       │   ├── SidebarView.swift
│       │   ├── DetailView.swift
│       │   ├── PreferencesView.swift
│       │   ├── Components/       # 可复用组件
│       │   │   └── InfoCard.swift
│       │   ├── Pages/            # 功能页面
│       │   │   ├── OverviewView.swift
│       │   │   ├── CPUDetailView.swift
│       │   │   ├── MemoryDetailView.swift
│       │   │   ├── DiskDetailView.swift
│       │   │   └── PlaceholderViews.swift
│       │   └── MenuBar/          # 菜单栏组件
│       │       ├── MenuBarIconView.swift
│       │       └── MenuBarPopoverView.swift
│       ├── Utils/                # 工具函数
│       │   └── FormatUtils.swift
│       └── Resources/            # 资源文件
│           └── Info.plist
└── zClarity-设计文档.md          # 完整设计文档
```

## 如何运行

### 方法 1: 使用 Xcode

1. 在 Xcode 中打开项目目录
2. 选择 File > Open > 选择 `zClarity` 文件夹
3. 等待 Swift Package Manager 解析依赖
4. 点击运行按钮 (⌘R)

### 方法 2: 使用命令行

```bash
cd /Users/zbustle/zbustle/plugins/zClarity
swift build
swift run zClarity
```

### 方法 3: 创建 Xcode 项目

由于当前使用 Swift Package Manager，你可以通过以下步骤创建完整的 Xcode 项目：

```bash
cd /Users/zbustle/zbustle/plugins/zClarity
swift package generate-xcodeproj
open zClarity.xcodeproj
```

## 功能特性

### 当前版本 (MVP)

- ✅ 实时 CPU 监控
  - 总体使用率
  - 每个核心的使用率
  - 用户/系统/空闲占比
  - CPU 频率显示

- ✅ 实时内存监控
  - 已使用/可用/总量
  - 活跃/非活跃/联动/压缩内存
  - 内存压力指示
  - 交换区使用情况

- ✅ 磁盘监控
  - 所有挂载卷的信息
  - 使用率和可用空间
  - 文件系统类型

- ✅ 菜单栏集成
  - 实时 CPU 使用率显示
  - 快速访问面板
  - 关键指标概览

- ✅ 历史数据
  - CPU 使用历史 (最近 1 小时)
  - 内存使用历史 (最近 1 小时)
  - 简单折线图可视化

### 待实现功能 (后续版本)

- ⏳ 网络监控 (上传/下载速度)
- ⏳ 传感器监控 (温度、风扇转速)
- ⏳ 电池监控 (健康度、循环次数)
- ⏳ 进程管理 (列表、排序、终止)
- ⏳ 高级图表 (Metal 渲染、手势交互)
- ⏳ 数据持久化 (SQLite)
- ⏳ 通知系统 (阈值警告)
- ⏳ 主题自定义

## 开发路线图

详见 [zClarity-设计文档.md](./zClarity-设计文档.md)

### 第一阶段: MVP - 核心监控 ✅ (当前)
- 基础架构
- 数据采集
- 核心 UI
- 基础功能页面
- 菜单栏集成

### 第二阶段: 数据可视化增强 (计划中)
- Metal 图表渲染
- 历史数据系统
- 完整偏好设置
- 传感器与网络监控

### 第三阶段: 进程与高级功能 (计划中)
- 进程管理
- 电池监控
- 通知系统
- 数据导出

### 第四阶段: 智能分析与扩展 (计划中)
- 性能分析
- 桌面小组件
- 高级功能
- 发布准备

## 性能指标

当前版本性能目标：

- CPU 占用: < 2% (空闲时)
- 内存占用: < 100MB
- 启动时间: < 2 秒
- 数据采集延迟: < 50ms

## 许可证

Copyright © 2026 zClarity Team. All rights reserved.

## 贡献

欢迎提交 Issue 和 Pull Request！

## 联系方式

如有问题或建议，请通过 GitHub Issues 联系我们。
