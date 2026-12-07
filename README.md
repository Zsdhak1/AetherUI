# AetherUI

> **Qt 6.8.3+ / C++17 Desktop-First UI Component Library** — Material Design 3 HCT dynamic color system meets Apple HIG spring physics, GPU analytical SDF shaders & desktop craft.

AetherUI (`QML URI: Aether.UI`, `CMake target: AetherUI::AetherUI`, version `0.1.0`) 是一套面向现代桌面与工业控制软件的独立可复用 Qt Quick / QML 组件库。全库坚持 **100% Qt Public API**（零私有头文件、零外部 `QtQuick.Controls` 主题依赖），在 MSVC Release 下同时通过 **STATIC** 与 **SHARED** 构建与外部消费者集成验证。

## 界面预览（Gallery 展厅）

> 以下均为 Windows 11 实机 **D3D11 RHI 硬件渲染** 真实截屏与动效录制。

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/gallery-hero-dark.png" width="300" alt="AetherGallery Dark Mode"><br><sub><b>Dark · Actions 展厅</b></sub></td>
    <td align="center" width="33%"><img src="docs/assets/gallery-hero-light.png" width="300" alt="AetherGallery Light Mode"><br><sub><b>Light · Selection 展厅</b></sub></td>
    <td align="center" width="33%"><img src="docs/assets/gallery-hero-theme-drawer.png" width="300" alt="Theme Studio Drawer"><br><sub><b>Theme & Motion Studio 抽屉</b></sub></td>
  </tr>
</table>

---

## 核心特性

- **Material Design 3 HCT 动态色板（54+ 角色 + 4 语义调和色）**
  - 内置精简版 Google Material Color Utilities (`aether_mcu`)，基于 HCT（Hue / Chroma / Tone）色彩空间从任意种子色生成完整浅/深色、9 种 `SchemeVariant`、连续对比度级别 (`0.0 ~ 1.0`)，并对 `Info / Success / Warning / Danger` 进行色相调和，保障 WCAG AA/AAA 对比度。
  - `AU.ThemeScope` 基于 `QQuickAttachedPropertyPropagator` 实现局部子树主题覆盖（极性、强调种子色、密度、对比度），未覆盖节点零分配直接复用父作用域指针。
- **Apple HIG 原生 C++ 物理动效与桌面人机工学**
  - 原生 C++ `SpringBehavior` + 全局单时钟池 `SpringTickDriver`（继承 `QAbstractAnimation`），底层由闭式解析解 `SpringSolver`（$O(1)$ per frame）驱动，支持 `setSwiftUISpring(duration, bounce)`、60/120/144Hz 刷新率无关与打断速度保留。
  - 事件驱动的 `AU.ViewportActivity` 附加属性会在控件不可见、窗口最小化或滚出裁剪视口时自动暂停无限循环动画（可通过 `AU.Theme.pauseAnimationsWhenHidden` 全局开关控制），并提供 `AU.Theme.trimMemory()` 主动内存回收。
  - `Compact (28 px)` / `Standard (34 px)` / `Touch (40 px)` 三档密度自适应，支持 1 物理像素 `Theme.hairline` 边框、纯键盘 `visualFocus` 外环 (`FocusRing`) 与桌面状态层 (`StateLayer`)。
- **单通道解析 SDF GPU 着色器 + 无缝软件回退**
  - 预烘焙 5 个 `.frag.qsb` 片段着色器（`rounded_shadow`、`linear_progress`、`circular_progress`、`expressive_shape`、`dashed_border`），在 D3D11/RHI 下单通道完成圆角双层阴影、平直/波浪进度条、变形加载器、Expressive 异形轮廓与虚线描边渲染，全库 **零 QML `Canvas` 运行时依赖**。
  - 在 `offscreen` / `software` 后端或 `AU.Theme.simulateSoftwareFallback` 下自动切换至 C++ `QPainter` / `Aether.UI.Impl` 软件回退路径。
- **零构建摩擦离线资产**
  - 仓库直接提交精简双态 Material Symbols Rounded 图标子集字体（150 个精选双态图标，Outline 29 KB + Filled 43 KB）、极小平铺纹理及预烘焙 `.qsb` 着色器，消费者接入无需安装 Python / FontTools / `qsb`。
- **Windows 11 原生无边框窗口集成**
  - `AU.Window` / `AU.TitleBar` / `AU.WindowChrome` 原生处理 Win32 `WM_NCCALCSIZE` 与 8 向 `WM_NCHITTEST`（支持四角斜向拖拽缩放与 Aero Snap），激活 `DWMWA_WINDOW_CORNER_PREFERENCE` 原生圆角与投影，并内置 46 px Win11 矢量标题栏三键及悬停实红 `#C42B1C` 关闭态。
- **高 AOT 编译率与零警告质量门禁**
  - 全库 **86 个公共 `Aether.UI` QML 组件（7 核心原语 + 79 交互控件）+ 1 个内部 `Aether.UI.Impl` 组件 + 25 个 C++ 模块头文件**，`all_aotstats` 达到 **8,709 / 8,931 (97.51%)**，`AetherUILib_qmllint` 退出码 0，单元测试 `QTest::failOnWarning()` 零警告通过。

---

## 环境要求

| 依赖 | 最低/验证版本 | 说明 |
| --- | --- | --- |
| **Qt** | Qt 6.8.3 LTS+ | 需包含 `Core`, `Gui`, `Qml`, `Quick`, `QuickControls2`, `QuickTemplates2`, `QuickLayouts`, `QuickDialogs2`（测试另需 `Test`, `QuickTest`） |
| **C++ 标准** | C++17 | 已在 MSVC 19.51 (Visual Studio 2026, Release x64) 完整验证 |
| **CMake / 构建工具** | CMake 3.22+ | 推荐 Ninja + MSVC x64 |

---

## 快速接入指南

### 方式 A：`add_subdirectory` 源码嵌入（零样板代码）

当通过 `add_subdirectory` 引入时，AetherUI 利用 `PROJECT_IS_TOP_LEVEL` 自动将 `AETHER_BUILD_GALLERY` 与 `AETHER_BUILD_TESTS` 设为 `OFF`，消费者只需链接外观目标 `AetherUI::AetherUI`：

```cmake
cmake_minimum_required(VERSION 3.22)
project(MyDesktopApp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8.3 REQUIRED COMPONENTS Core Gui Qml Quick)
qt_standard_project_setup(REQUIRES 6.8)

add_subdirectory(path/to/AetherUI)

qt_add_executable(MyDesktopApp main.cpp)
target_link_libraries(MyDesktopApp PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    AetherUI::AetherUI
)
```

### 方式 B：`cmake --install` + `find_package(AetherUI)`（支持 STATIC 与 SHARED）

#### 1. 构建并安装 SDK

```powershell
# Static SDK (默认)
cmake -S AetherUI -B build-static -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="G:/Dev/Qt/6.8.3/msvc2022_64"
cmake --build build-static --parallel
cmake --install build-static --prefix path/to/aether-sdk-static

# Shared SDK (-DAETHER_BUILD_SHARED=ON)
cmake -S AetherUI -B build-shared -G Ninja -DCMAKE_BUILD_TYPE=Release -DAETHER_BUILD_SHARED=ON -DCMAKE_PREFIX_PATH="G:/Dev/Qt/6.8.3/msvc2022_64"
cmake --build build-shared --parallel
cmake --install build-shared --prefix path/to/aether-sdk-shared
```

#### 2. 外部工程接入

```cmake
find_package(Qt6 6.8.3 REQUIRED COMPONENTS Core Gui Qml Quick)
find_package(AetherUI 0.1 REQUIRED)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(MyDesktopApp main.cpp)
target_link_libraries(MyDesktopApp PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    AetherUI::AetherUI
)

# SHARED 模式下可将 QML 导入路径传给引擎或设置环境变量 QML_IMPORT_PATH
if(AETHER_UI_SHARED)
    target_compile_definitions(MyDesktopApp PRIVATE
        AETHER_QML_IMPORT_DIR="${AETHER_UI_QML_IMPORT_DIR}"
    )
endif()
```

### 3. 最小 C++ & QML 示例

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char* argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral("qrc:/qt/qml"));
#ifdef AETHER_QML_IMPORT_DIR
    engine.addImportPath(QStringLiteral(AETHER_QML_IMPORT_DIR));
#endif
    engine.load(QUrl(QStringLiteral("qrc:/app/Main.qml")));
    return app.exec();
}
```

```qml
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Window {
    width: 960; height: 640; visible: true
    color: AU.Theme.colors.surface

    AU.AppShell {
        anchors.fill: parent
        appTitle: "Telemetry Console"
        pageTitle: "Overview"
        navModel: [
            { icon: AU.IconName.Home, label: "Overview" },
            { icon: AU.IconName.Settings, label: "Settings" }
        ]

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: AU.ThemeScope.metrics.space16
            spacing: AU.ThemeScope.metrics.space12

            AU.Card {
                Layout.fillWidth: true
                variant: AU.CardVariant.Outlined
                RowLayout {
                    spacing: 12
                    AU.Button { text: "Deploy"; variant: AU.ButtonVariant.Filled; iconName: AU.IconName.Bolt }
                    AU.Switch { checked: true; text: "D3D11 RHI" }
                }
            }
        }
    }
}
```

---

## CMake 配置选项

| 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `AETHER_BUILD_SHARED` | `OFF` | `ON` 构建为动态库（`AetherUILib.dll` + `AetherUIImplLib.dll` + QML 插件 DLL） |
| `AETHER_BUILD_GALLERY` | `${PROJECT_IS_TOP_LEVEL}` | 是否构建 7 分类交互展厅 `AetherGallery` |
| `AETHER_INSTALL_GALLERY` | `OFF` | 是否在 `cmake --install` 时安装并部署 `AetherGallery` |
| `AETHER_BUILD_TESTS` | `${PROJECT_IS_TOP_LEVEL}` | 是否构建 C++ 单测、QML QuickTest 与基准测试 |
| `AETHER_REBAKE_SHADERS` | `OFF` | 默认使用仓库预烘焙 `.qsb` 着色器；`tools/rebake_shaders.ps1` 支持按需重新烘焙 |

`AetherUIConfig.cmake` 导出的变量与目标：
- 目标：`AetherUI::AetherUI`（统一外观目标，内部正确串联 `AetherUILib`、`AetherUIImplLib`、静态资源/插件初始化目标及 `aether_mcu`）
- 变量：`AETHER_UI_SHARED`（BOOL）、`AETHER_UI_QML_IMPORT_DIR`（`<prefix>/lib/qml`）

---

## 实测性能基准与内存表现（Windows MSVC 19.51 Release x64）

由 [tests/cpp/tst_aether_bench.cpp](tests/cpp/tst_aether_bench.cpp) 实测记录：

| 基准项 | 样本规模 | 实测性能 | 说明 |
| --- | --- | --- | --- |
| `PaletteEngine::populate` | 21 种子色 × 2 极性 × 3 对比度 × 5 轮 = **630 次重建** | 平均 **`0.2451 ms`**（中位 `0.2318 ms`，P95 `0.3128 ms`，Max `0.5600 ms`） | 约 **4,079.6 次/秒**，完整重算 54+4 色板与 WCAG 对比度修正 |
| `SpringSolver::step` | 3 组刚度/阻尼预设循环 **1,000,000 步** | **`18.28 ns/step`**（**54.70 M steps/s**） | 闭式解析解 $O(1)$ 无数值积分漂移 |
| `PaletteEngine::contrastRatio` | **1,000,000 次** | **`46.95 ns/op`**（**21.30 M ops/s**） | WCAG 2.1 相对亮度比值实时校核 |
| `iconGlyphFromCode / Name` | 枚举 **1,000,000 次** / 名称 **200,000 次** | 枚举 **`43.07 ns/op`** / 名称 **`52.12 ns/op`** | 零字符串解析，常量时间查表 |

单窗口实测进程内存（Windows 11，Qt 6.8.3）：
- **精简单窗口（1~5 个 `Aether.UI` 控件）**：D3D11 RHI 私有工作集 **`72.9 ~ 81.1 MB`**；Software 后端 **`69.2 ~ 72.3 MB`**。
- **7 分类全功能展厅（首屏 109 个控件）**：D3D11 RHI 私有工作集 **`121.5 MB`**；Software 后端 **`89.3 MB`**。

---

## 质量验证矩阵

- **QML 编译统计 (`all_aotstats`)**：`8,709 / 8,931`（**97.51%**）
- **QML 静态检查 (`AetherUILib_qmllint`)**：退出码 `0`（零错误）
- **Qt Private API 审计**：**0** 个 `*Private` 头文件引用，**0** 个内部 `QtQuick.Controls` 样式导入
- **单元测试（STATIC & SHARED 双版本）**：
  - `tst_aether_core`：**20 passed, 0 failed, 0 skipped**（WCAG AA/AAA 全色板校验、Spring 物理一致性、视口门控、`trimMemory`、字体图标注册）
  - `tst_aether_qml`：**128 passed, 0 failed, 0 skipped**（开启 `QTest::failOnWarning()` 零警告通过）
- **高分屏与渲染后端**：Windows 实机 D3D11 RHI 与 150% 分数倍缩放及软件回退路径全数截屏实检通过（`CAPTURE_DONE warnings=0`）

---

## 全量组件视觉图鉴（86 个公开组件 · 61 动效 GIF + 25 静图 PNG）

> 全数由 D3D11 RHI 硬件管线逐组件独立实拍生成；标有 `动效 GIF` 的卡片展示真实弹簧交互、渐变遮罩或 GPU 着色器动画。

### 1. Foundations 基础原语（7）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Text.png" width="260" alt="AU.Text"><br><b><code>AU.Text</code></b><br><sub>MD3 排版阶梯、<code>tnum</code> 等宽数字与可拷贝文本</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Icon.png" width="260" alt="AU.Icon"><br><b><code>AU.Icon</code></b><br><sub>150 个 Outline / Filled 双态 Material 图标字体与 SVG 混合渲染</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/StateLayer.gif" width="260" alt="AU.StateLayer"><br><b><code>AU.StateLayer</code></b> · <sub>动效 GIF</sub><br><sub>桌面级悬停 / 按压 / 拖拽 / 选中微透明状态层</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/FocusRing.gif" width="260" alt="AU.FocusRing"><br><b><code>AU.FocusRing</code></b> · <sub>动效 GIF</sub><br><sub>仅在键盘导航 <code>visualFocus</code> 下激活的双层外焦点环</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ElevationShadow.png" width="260" alt="AU.ElevationShadow"><br><b><code>AU.ElevationShadow</code></b><br><sub>单通道 GPU 解析 SDF 双层圆角阴影（0~4 级）+ 软件回退</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ExpressiveShape.gif" width="260" alt="AU.ExpressiveShape"><br><b><code>AU.ExpressiveShape</code></b> · <sub>动效 GIF</sub><br><sub>GPU SDF 异形轮廓实时平滑变形、旋转与外发光</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/TouchHitArea.png" width="260" alt="AU.TouchHitArea"><br><b><code>AU.TouchHitArea</code></b><br><sub>隐形扩大触控命中热区辅助器（含调试外框示意）</sub></td>
    <td width="33%"></td>
    <td width="33%"></td>
  </tr>
</table>

### 2. Actions 操作与触发（9）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Button.gif" width="260" alt="AU.Button"><br><b><code>AU.Button</code></b> · <sub>动效 GIF</sub><br><sub>5 种变体 × 6 种语义色 × 3 档尺寸，按压微缩放与 <code>loading</code> 态</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ExpressiveButton.gif" width="260" alt="AU.ExpressiveButton"><br><b><code>AU.ExpressiveButton</code></b> · <sub>动效 GIF</sub><br><sub>激活态 SDF 形状变形、磁性悬停、旋转与发光脉冲按钮</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/IconButton.gif" width="260" alt="AU.IconButton"><br><b><code>AU.IconButton</code></b> · <sub>动效 GIF</sub><br><sub>方形/圆形紧凑图标按钮，支持选中填充切换与角标</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/SplitButton.gif" width="260" alt="AU.SplitButton"><br><b><code>AU.SplitButton</code></b> · <sub>动效 GIF</sub><br><sub>主动作与下拉菜单二合一拆分按钮（自动对齐弹出菜单）</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Fab.gif" width="260" alt="AU.Fab"><br><b><code>AU.Fab</code></b> · <sub>动效 GIF</sub><br><sub>Small / Standard / Large 悬浮操作按钮与弹性按压</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ExtendedFab.gif" width="260" alt="AU.ExtendedFab"><br><b><code>AU.ExtendedFab</code></b> · <sub>动效 GIF</sub><br><sub>带文本标签的扩展 FAB，支持弹簧展开/折叠切换</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/FabMenu.gif" width="260" alt="AU.FabMenu"><br><b><code>AU.FabMenu</code></b> · <sub>动效 GIF</sub><br><sub>交错弹簧扇形展开的多动作 Speed-Dial 悬浮菜单</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/SegmentedControl.gif" width="260" alt="AU.SegmentedControl"><br><b><code>AU.SegmentedControl</code></b> · <sub>动效 GIF</sub><br><sub>Apple HIG 弹簧滑动药丸分段选择器，支持图标与键盘导航</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ToolBar.png" width="260" alt="AU.ToolBar"><br><b><code>AU.ToolBar</code></b><br><sub>带边框桌面工具栏，窄宽下自动收纳溢出项至 <code>...</code> 菜单</sub></td>
  </tr>
</table>

### 3. Communication 通信与反馈（9）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Badge.gif" width="260" alt="AU.Badge"><br><b><code>AU.Badge</code></b> · <sub>动效 GIF</sub><br><sub>红点脉冲、文本徽章与 <code>maxCount</code> 溢出的弹簧计数角标</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/BusyIndicator.gif" width="260" alt="AU.BusyIndicator"><br><b><code>AU.BusyIndicator</code></b> · <sub>动效 GIF</sub><br><sub>GPU SDF 平滑圆环、波浪轨迹与异形变形加载指示器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/InlineAlert.png" width="260" alt="AU.InlineAlert"><br><b><code>AU.InlineAlert</code></b><br><sub>贴合 WCAG 对比度的页内信息 / 成功 / 警告 / 危险提示条</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Popconfirm.gif" width="260" alt="AU.Popconfirm"><br><b><code>AU.Popconfirm</code></b> · <sub>动效 GIF</sub><br><sub>带箭头气泡二次确认浮层，支持危险动作与异步确认加载</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ProgressBar.gif" width="260" alt="AU.ProgressBar"><br><b><code>AU.ProgressBar</code></b> · <sub>动效 GIF</sub><br><sub>单通道 SDF 确定进度、Expressive 波浪条与不确定穿梭条</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Skeleton.gif" width="260" alt="AU.Skeleton"><br><b><code>AU.Skeleton</code></b> · <sub>动效 GIF</sub><br><sub>文本行 / 矩形 / 头像骨架屏与高光扫掠动画</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/ToastBanner.png" width="260" alt="AU.ToastBanner"><br><b><code>AU.ToastBanner</code></b><br><sub>状态横幅通知，支持快捷操作按钮与一键关闭</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ToastManager.gif" width="260" alt="AU.ToastManager"><br><b><code>AU.ToastManager</code></b> · <sub>动效 GIF</sub><br><sub>多条堆栈排队、弹簧滑入/挤位与自动消失的全局 Toast 管理器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Tooltip.gif" width="260" alt="AU.Tooltip"><br><b><code>AU.Tooltip</code></b> · <sub>动效 GIF</sub><br><sub>高对比反色悬浮提示框，内置键帽快捷键角标展示</sub></td>
  </tr>
</table>

### 4. Containment 容器、布局与浮层（25）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Window.png" width="260" alt="AU.Window"><br><b><code>AU.Window</code></b><br><sub>托管无边框窗口容器：Win11 原生圆角、8 向缩放与主题极性同步</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/TitleBar.gif" width="260" alt="AU.TitleBar"><br><b><code>AU.TitleBar</code></b> · <sub>动效 GIF</sub><br><sub>46 px Win11 矢量标题栏按钮（<code>─</code> / <code>▢</code> / <code>❐</code> / <code>#C42B1C</code> 红悬停 <code>×</code>）</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Card.png" width="260" alt="AU.Card"><br><b><code>AU.Card</code></b><br><sub>Elevated / Filled / Outlined 分层卡片，支持交互选中角标</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Divider.png" width="260" alt="AU.Divider"><br><b><code>AU.Divider</code></b><br><sub>精确 1 物理像素 <code>hairline</code> 分割线：实线、虚线、缩进与带标头模式</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Expander.gif" width="260" alt="AU.Expander"><br><b><code>AU.Expander</code></b> · <sub>动效 GIF</sub><br><sub>弹簧高度裁剪展开/折叠容器，附带旋转箭头指示器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Accordion.gif" width="260" alt="AU.Accordion"><br><b><code>AU.Accordion</code></b> · <sub>动效 GIF</sub><br><sub>支持互斥手风琴折叠组的多个 <code>AU.Expander</code> 协同布局</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/SettingGroup.png" width="260" alt="AU.SettingGroup"><br><b><code>AU.SettingGroup</code></b><br><sub>桌面设置分组卡片容器，内聚统一样式的滑动悬停高亮</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/SettingRow.png" width="260" alt="AU.SettingRow"><br><b><code>AU.SettingRow</code></b><br><sub>标准化设置项行：图标、标题、副标题、徽章与右侧自定义控件插槽</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ListItem.png" width="260" alt="AU.ListItem"><br><b><code>AU.ListItem</code></b><br><sub>全能列表行委托：前置双态图标、副标题、徽章、分隔线与选中态</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/SwipeListItem.gif" width="260" alt="AU.SwipeListItem"><br><b><code>AU.SwipeListItem</code></b> · <sub>动效 GIF</sub><br><sub>支持左右双向滑动露出操作托盘与整行触发的列表行</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Dialog.gif" width="260" alt="AU.Dialog"><br><b><code>AU.Dialog</code></b> · <sub>动效 GIF</sub><br><sub>居中弹簧缩放模态对话框，支持渐变暗色遮罩与危险确认</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Drawer.gif" width="260" alt="AU.Drawer"><br><b><code>AU.Drawer</code></b> · <sub>动效 GIF</sub><br><sub>可拖拽调宽的边缘滑出模态抽屉，支持浮动卡片与页脚槽</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/BottomSheet.gif" width="260" alt="AU.BottomSheet"><br><b><code>AU.BottomSheet</code></b> · <sub>动效 GIF</sub><br><sub>支持 Peek / Half / Full 三段吸附停靠与手势拖放的底部面板</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ActionSheet.gif" width="260" alt="AU.ActionSheet"><br><b><code>AU.ActionSheet</code></b> · <sub>动效 GIF</sub><br><sub>底部弹出操作列表，内建图标、副标题、危险动作与取消按钮</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Popover.gif" width="260" alt="AU.Popover"><br><b><code>AU.Popover</code></b> · <sub>动效 GIF</sub><br><sub>锚点智能避让对齐与宽度先行的非线性弹簧变形气泡卡片</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/OverlayHost.png" width="260" alt="AU.OverlayHost"><br><b><code>AU.OverlayHost</code></b><br><sub>统一承载全局 <code>ToastManager</code> 与高位模态弹层的宿主管线容器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/SplitView.gif" width="260" alt="AU.SplitView"><br><b><code>AU.SplitView</code></b> · <sub>动效 GIF</sub><br><sub>带悬停高亮胶囊手柄与双击复位的水平/垂直桌面分栏器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ScrollView.gif" width="260" alt="AU.ScrollView"><br><b><code>AU.ScrollView</code></b> · <sub>动效 GIF</sub><br><sub>集成边缘渐隐与纤细自动淡出滚动条的通用滚动容器</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/ScrollBar.gif" width="260" alt="AU.ScrollBar"><br><b><code>AU.ScrollBar</code></b> · <sub>动效 GIF</sub><br><sub>静止隐身、滚动/悬停适度加宽变色的桌面级纤细滚动条</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ResponsiveGrid.gif" width="260" alt="AU.ResponsiveGrid"><br><b><code>AU.ResponsiveGrid</code></b> · <sub>动效 GIF</sub><br><sub>随视口断点宽度自动重算列数与间距的响应式栅格布局</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Carousel.gif" width="260" alt="AU.Carousel"><br><b><code>AU.Carousel</code></b> · <sub>动效 GIF</sub><br><sub>支持露边预览、翻页箭头与底部指示点的卡片轮播器</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/PageIndicator.gif" width="260" alt="AU.PageIndicator"><br><b><code>AU.PageIndicator</code></b> · <sub>动效 GIF</sub><br><sub>当前页圆点平滑伸展为胶囊的弹簧分页指示器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/PinchZoomView.gif" width="260" alt="AU.PinchZoomView"><br><b><code>AU.PinchZoomView</code></b> · <sub>动效 GIF</sub><br><sub>支持双指捏合、滚轮缩放与快捷比例工具栏的画布缩放视口</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/PullToRefresh.gif" width="260" alt="AU.PullToRefresh"><br><b><code>AU.PullToRefresh</code></b> · <sub>动效 GIF</sub><br><sub>带蓄力阻尼胶囊与刷新加载环的下拉刷新容器</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/EmptyState.png" width="260" alt="AU.EmptyState"><br><b><code>AU.EmptyState</code></b><br><sub>规范化空状态占位页：图标徽章、说明文案与主/次级引导按钮</sub></td>
    <td width="33%"></td>
    <td width="33%"></td>
  </tr>
</table>

### 5. Navigation 导航与工作台（13）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/AppShell.gif" width="260" alt="AU.AppShell"><br><b><code>AU.AppShell</code></b> · <sub>动效 GIF</sub><br><sub>集成导航栏、页头、右侧可调检查器与底部状态栏的工作台壳层</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/NavigationRail.gif" width="260" alt="AU.NavigationRail"><br><b><code>AU.NavigationRail</code></b> · <sub>动效 GIF</sub><br><sub>支持展开/收起、分组标题、角标与弹簧指示条的桌面侧边导航栏</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/NavigationBar.gif" width="260" alt="AU.NavigationBar"><br><b><code>AU.NavigationBar</code></b> · <sub>动效 GIF</sub><br><sub>支持贴边与悬浮胶囊形态的响应式底部导航栏（含滑动选定）</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/TopAppBar.png" width="260" alt="AU.TopAppBar"><br><b><code>AU.TopAppBar</code></b><br><sub>Small / CenterAligned / Medium / Large 顶部应用栏</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/TabBar.gif" width="260" alt="AU.TabBar"><br><b><code>AU.TabBar</code></b> · <sub>动效 GIF</sub><br><sub>弹簧滑动下划线与分段胶囊双形态桌面多页签栏</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/TabButton.png" width="260" alt="AU.TabButton"><br><b><code>AU.TabButton</code></b><br><sub>支持图标、数字角标、未保存圆点及可关闭按钮的标签页按钮</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/BreadcrumbBar.png" width="260" alt="AU.BreadcrumbBar"><br><b><code>AU.BreadcrumbBar</code></b><br><sub>层级可点击面包屑路径栏，超长时自动省略收敛并展开历史菜单</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/CommandPalette.gif" width="260" alt="AU.CommandPalette"><br><b><code>AU.CommandPalette</code></b> · <sub>动效 GIF</sub><br><sub><code>Ctrl+K</code> 全局命令面板：实时模糊检索、分组与键盘高亮</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/PageStack.gif" width="260" alt="AU.PageStack"><br><b><code>AU.PageStack</code></b> · <sub>动效 GIF</sub><br><sub>弹簧推入/弹出与边缘左滑返回手势多层级页面栈</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/ListDetailPane.gif" width="260" alt="AU.ListDetailPane"><br><b><code>AU.ListDetailPane</code></b> · <sub>动效 GIF</sub><br><sub>宽屏双栏分屏、窄屏自动单栏推栈切换的 Master-Detail 容器</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/DataTable.gif" width="260" alt="AU.DataTable"><br><b><code>AU.DataTable</code></b> · <sub>动效 GIF</sub><br><sub>虚拟化桌面数据表：列头排序、单/多选、列宽拖动与等宽数字</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/TreeView.gif" width="260" alt="AU.TreeView"><br><b><code>AU.TreeView</code></b> · <sub>动效 GIF</sub><br><sub>基于 <code>StandardTreeModel</code> 的高速虚拟化树形视图，带缩进引导线</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/TreeViewDelegate.png" width="260" alt="AU.TreeViewDelegate"><br><b><code>AU.TreeViewDelegate</code></b><br><sub>树节点委托：旋转折叠箭头、引导线、图标、副标题与标签徽章</sub></td>
    <td width="33%"></td>
    <td width="33%"></td>
  </tr>
</table>

### 6. Selection 选择器与菜单（13）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/CheckBox.gif" width="260" alt="AU.CheckBox"><br><b><code>AU.CheckBox</code></b> · <sub>动效 GIF</sub><br><sub>三态（未选/半选/全选）复选框，弹簧矢量勾选与错误校验态</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/RadioButton.gif" width="260" alt="AU.RadioButton"><br><b><code>AU.RadioButton</code></b> · <sub>动效 GIF</sub><br><sub>带副标题说明、语义色调与弹性内圆点缩放的单选按钮</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Switch.gif" width="260" alt="AU.Switch"><br><b><code>AU.Switch</code></b> · <sub>动效 GIF</sub><br><sub>Apple HIG 弹簧滑块、内嵌对勾/关闭图标与同步 <code>loading</code> 态</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Slider.gif" width="260" alt="AU.Slider"><br><b><code>AU.Slider</code></b> · <sub>动效 GIF</sub><br><sub>支持连续/离散刻度、双向居中与实时数值气泡的桌面滑杆</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/RangeSlider.gif" width="260" alt="AU.RangeSlider"><br><b><code>AU.RangeSlider</code></b> · <sub>动效 GIF</sub><br><sub>双滑块区间选择器，近距离手柄自动合并气泡防止重叠</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Tag.gif" width="260" alt="AU.Tag"><br><b><code>AU.Tag</code></b> · <sub>动效 GIF</sub><br><sub>集状态标签、可勾选筛选 Chip 与可关闭标签于一体的轻量组件</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/WheelPicker.gif" width="260" alt="AU.WheelPicker"><br><b><code>AU.WheelPicker</code></b> · <sub>动效 GIF</sub><br><sub>阻尼滚轮惯性吸附选择器，适用于时分或预设枚举挑选</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ColorPicker.gif" width="260" alt="AU.ColorPicker"><br><b><code>AU.ColorPicker</code></b> · <sub>动效 GIF</sub><br><sub>支持 HSV / HCT / RGB 切换、透明棋盘格与 WCAG 对比度徽章的取色板</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ColorWell.gif" width="260" alt="AU.ColorWell"><br><b><code>AU.ColorWell</code></b> · <sub>动效 GIF</sub><br><sub>色块触发按钮，点击按需懒加载弹出完整 <code>AU.ColorPicker</code> 浮层</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/Menu.gif" width="260" alt="AU.Menu"><br><b><code>AU.Menu</code></b> · <sub>动效 GIF</sub><br><sub>非线性宽高展开与高亮滑块跟踪的上下文/下拉菜单（支持子菜单）</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/MenuItem.png" width="260" alt="AU.MenuItem"><br><b><code>AU.MenuItem</code></b><br><sub>等宽图标对齐、右对齐快捷键提示、勾选态与危险红动作项</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/MenuSectionHeader.png" width="260" alt="AU.MenuSectionHeader"><br><b><code>AU.MenuSectionHeader</code></b><br><sub>菜单分组小标题，清晰区分菜单内各操作域</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/MenuSeparator.png" width="260" alt="AU.MenuSeparator"><br><b><code>AU.MenuSeparator</code></b><br><sub>菜单项之间的高对比度 1 物理像素水平分割线</sub></td>
    <td width="33%"></td>
    <td width="33%"></td>
  </tr>
</table>

### 7. Text Inputs 文本输入与表单（10）

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/TextField.gif" width="260" alt="AU.TextField"><br><b><code>AU.TextField</code></b> · <sub>动效 GIF</sub><br><sub>前置/后置前后缀文本、一键清空、密文显隐切换与焦点光环</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/TextArea.png" width="260" alt="AU.TextArea"><br><b><code>AU.TextArea</code></b><br><sub>支持自动撑高、字数统计、只读等宽与错误校验态的多行输入框</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/ComboBox.gif" width="260" alt="AU.ComboBox"><br><b><code>AU.ComboBox</code></b> · <sub>动效 GIF</sub><br><sub>支持内置搜索筛选、多选标签与弹簧下拉列表的组合选择框</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/SpinBox.gif" width="260" alt="AU.SpinBox"><br><b><code>AU.SpinBox</code></b> · <sub>动效 GIF</sub><br><sub>整数步进输入框：支持单位后缀、等宽数字与鼠标拖拽微调</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/DoubleSpinBox.gif" width="260" alt="AU.DoubleSpinBox"><br><b><code>AU.DoubleSpinBox</code></b> · <sub>动效 GIF</sub><br><sub>高精度浮点步进器：Shift 10× / Ctrl 0.1× 修饰键与四则表达式解析</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/FormField.png" width="260" alt="AU.FormField"><br><b><code>AU.FormField</code></b><br><sub>表单字段包装器：必填标识、帮助/成功/警告/错误反馈联动与抖动提示</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/DateTimePicker.gif" width="260" alt="AU.DateTimePicker"><br><b><code>AU.DateTimePicker</code></b> · <sub>动效 GIF</sub><br><sub>懒加载日历月视图 + 时分滚轮联合选择器（Date / Time / DateTime）</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/KeySequenceInput.gif" width="260" alt="AU.KeySequenceInput"><br><b><code>AU.KeySequenceInput</code></b> · <sub>动效 GIF</sub><br><sub>交互式快捷键录制框，支持单键与多段 Chord 和弦录制</sub></td>
    <td align="center" width="33%"><img src="docs/assets/components/Kbd.png" width="260" alt="AU.Kbd"><br><b><code>AU.Kbd</code></b><br><sub>自动拆分并渲染物理键盘快捷键帽（<code>Ctrl</code>+<code>Shift</code>+<code>P</code>）</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/assets/components/DropZone.gif" width="260" alt="AU.DropZone"><br><b><code>AU.DropZone</code></b> · <sub>动效 GIF</sub><br><sub>GPU SDF 动画虚线边框拖拽文件上传区，内置扩展名校验与回弹反馈</sub></td>
    <td width="33%"></td>
    <td width="33%"></td>
  </tr>
</table>

---

## 文档与展厅

- 完整组件与 C++ API 手册：[docs/COMPONENTS.md](docs/COMPONENTS.md)
- 交互物理规范：[docs/INTERACTION_SPEC.md](docs/INTERACTION_SPEC.md)
- 性能优化路线与方案：[docs/PERFORMANCE_OPTIMIZATION_PLAN.md](docs/PERFORMANCE_OPTIMIZATION_PLAN.md)
- 启动 7 分类交互展厅 `AetherGallery`（`Foundations | Actions | Communication | Containment | Navigation | Selection | Text inputs` 及右滑 `Theme Studio`）：

```powershell
$env:PATH = "G:\Dev\Qt\6.8.3\msvc2022_64\bin;$env:PATH"
$env:QT_PLUGIN_PATH = "G:\Dev\Qt\6.8.3\msvc2022_64\plugins"
.\build-static\AetherGallery.exe
```

> 若所在构建目录带有权限隔离限制导致 `0xC0000142`，请将可执行文件及共享库（若为 SHARED 模式）复制到常规用户目录运行。

---

## 开源协议

- 本项目主体源码基于 **[MIT License](LICENSE)** 开源。
- 第三方依赖声明：
  - `third_party/mcu`（Google Material Color Utilities C++ 子集）与 `src/Aether/UI/assets/MaterialSymbolsRounded*.ttf`（Google Material Symbols 图标字体子集）遵循各自原有开源许可（[third_party/mcu/LICENSE](third_party/mcu/LICENSE) / Apache License 2.0）。
