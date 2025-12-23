# Pease - 白噪音播放器

<p align="center">
  <strong>🎧 轻松找到属于你的宁静</strong>
</p>

一款基于 Flutter 开发的跨平台白噪音播放器应用，采用深色/浅色双模式 + 极简 + 沉浸式设计风格，
支持 Windows 和 macOS 桌面端。

---

## ✨ 功能特性

- 🎨 **双主题模式**: 深色/浅色模式自由切换，适应不同使用场景
- 🪟 **精美 UI**: 卡片式设计，带边框和阴影效果
- 📱 **响应式布局**: 自适应 1-4 列网格，适配不同窗口尺寸
- 🖱️ **桌面端优化**: Hover 高亮效果，流畅的微动效
- 🎚️ **独立音量控制**: 每个白噪音可独立调节音量 (0%-100%)
- 🔊 **主音量控制**: 一键调节所有声音的整体音量
- ⏱️ **睡眠定时器**: 支持 10/30/60/120 分钟快捷预设和自定义时间
- ▶️ **播放全部**: 一键播放/暂停所有白噪音

---

## 🎵 内置白噪音

| 图标 | 名称 | 描述 |
|:---:|:---:|:---:|
| 💧 | 雨声 | 细雨绵绵 |
| ⚡ | 雷声 | 远方雷鸣 |
| 🌬️ | 风声 | 山间清风 |
| 🔥 | 壁炉 | 炉火噼啪 |
| 🌊 | 海浪 | 沙滩涌浪 |
| 🐦 | 鸟鸣 | 森林鸟语 |
| 📻 | 白噪音 | 舒适背景音 |
| ☕ | 咖啡馆 | 轻柔环绕 |
| 🌲 | 森林 | 自然风光 |
| 🔔 | 颂钵 | 清新音心 |
| 🌀 | 风扇 | 柔和吹拂 |
| 🎹 | 钢琴 | 轻柔音调 |

---

## 🏗️ 项目结构

```
lib/
├── main.dart                      # 应用入口
├── theme/
│   └── app_theme.dart             # 主题配置与设计系统
├── services/
│   └── audio_service.dart         # 音频播放服务
├── widgets/
│   ├── top_nav_bar.dart           # 顶部导航栏
│   ├── category_pills.dart        # 分类胶囊按钮
│   ├── sound_card.dart            # 白噪音卡片组件
│   └── bottom_control_bar.dart    # 底部控制栏（播放、定时器、音量）
└── screens/
    └── home_screen.dart           # 主页面布局

assets/
└── audio/                         # 音频文件 (.m4a)
```

---

## 🎨 设计系统

### 颜色

**深色模式**
| 用途 | 颜色值 |
|:---:|:---:|
| 背景 | `#1E1E1E` |
| 卡片背景 | `#2A2A2A` |
| 卡片边框 | `rgba(255, 255, 255, 0.1)` |
| 主色调 (绿) | `#4CAF50` |

**浅色模式**
| 用途 | 颜色值 |
|:---:|:---:|
| 背景渐变 | `#E0F2E0` → `#F5F7F5` |
| 卡片背景 | `#FFFFFF` |
| 主色调 (绿) | `#4CAF50` |

### 圆角

- 小圆角: `8px`
- 中圆角: `12px`
- 大圆角: `16px`
- 胶囊: `24px`

---

## 🚀 快速开始

### 环境要求

- Flutter SDK >= 3.0
- Dart SDK >= 3.0
- Windows 10+ 或 macOS 10.14+

### 安装依赖

```bash
cd Pease
flutter pub get
```

### 运行应用

```bash
# Windows
flutter run -d windows

# macOS
flutter run -d macos
```

### 构建发布版本

```bash
# Windows
flutter build windows --release

# macOS (需在 Mac 上执行)
flutter build macos --release
```

构建产物位置：
- Windows: `build/windows/x64/runner/Release/`
- macOS: `build/macos/Build/Products/Release/Pease.app`

### 创建 Windows 安装包

使用 Inno Setup 创建带安装向导的安装程序：

**前置要求：**
- 安装 [Inno Setup](https://jrsoftware.org/isdl.php)

**生成安装包步骤：**

```bash
# 1. 首先构建 Release 版本
flutter build windows --release

# 2. 使用 Inno Setup 编译安装脚本
& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" "installer.iss"
```

或者双击 `installer.iss` 文件，在 Inno Setup 中按 `Ctrl+F9` 编译。

**生成的安装包位置：**
```
installer/Pease_Setup_1.0.0.exe
```

**安装包特性：**
- ✅ 传统安装向导界面（欢迎 → 选择目录 → 安装 → 完成）
- ✅ 可选择安装目录
- ✅ 创建开始菜单快捷方式
- ✅ 可选创建桌面快捷方式
- ✅ 带卸载程序
- ✅ 安装后可选自动启动应用

---

## ⏱️ 睡眠定时器

睡眠定时器功能可以帮助你在入睡后自动停止播放：

1. 点击底部控制栏的定时器图标 ⏱
2. 选择预设时间（10分钟/30分钟/1小时/2小时）或输入自定义时间
3. 定时器启动后，图标会显示绿色小点指示器
4. 再次点击图标可以查看剩余时间或取消定时

---

## 📁 分类场景

应用内置 7 种场景分类：

- 🧘 **放松** - 舒缓身心
- 🧘‍♀️ **冥想** - 静心冥思
- 🌙 **睡眠** - 助眠入梦
- 🎯 **专注模式** - 提升专注力
- 📚 **学习** - 提高效率
- ☕ **咖啡馆** - 环境音效
- 💼 **工作** - 办公氛围

---

## 🛠️ 技术栈

- **框架**: Flutter 3.x
- **语言**: Dart
- **音频**: audioplayers
- **平台**: Windows, macOS (桌面端)
- **状态管理**: StatefulWidget

---

## 📝 许可证

© 2025 Pease App · 畅想你的声音
