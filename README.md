# AetherUI

> **Qt 6.8.3+ / C++17 Desktop-First UI Component Library** — Material Design 3 HCT dynamic color system meets Apple HIG spring physics, GPU analytical SDF shaders & desktop craft.

AetherUI (`QML URI: Aether.UI`, `CMake target: AetherUI::AetherUI`, version `0.1.0`) 是一套面向现代桌面与工业控制软件的独立可复用 Qt Quick / QML 组件库。全库坚持 **100% Qt Public API**（零私有头文件、零外部 `QtQuick.Controls` 主题依赖），在 MSVC Release 下同时通过 **STATIC** 与 **SHARED** 构建与外部消费者集成验证。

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
- **高 AOT 编译率与零警告质量门禁**
  - 全库 **86 个公共 `Aether.UI` QML 组件（7 核心原语 + 79 交互控件）+ 1 个内部 `Aether.UI.Impl` 组件 + 25 个 C++ 模块头文件**，`all_aotstats` 达到 **8,665 / 8,887 (97.5%)**，`AetherUILib_qmllint` 退出码 0，单元测试 `QTest::failOnWarning()` 零警告通过。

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

- **QML 编译统计 (`all_aotstats`)**：`8,665 / 8,887`（**97.5%**）
- **QML 静态检查 (`AetherUILib_qmllint`)**：退出码 `0`（零错误）
- **Qt Private API 审计**：**0** 个 `*Private` 头文件引用，**0** 个内部 `QtQuick.Controls` 样式导入
- **单元测试（STATIC & SHARED 双版本）**：
  - `tst_aether_core`：**20 passed, 0 failed, 0 skipped**（WCAG AA/AAA 全色板校验、Spring 物理一致性、视口门控、`trimMemory`、字体图标注册）
  - `tst_aether_qml`：**128 passed, 0 failed, 0 skipped**（开启 `QTest::failOnWarning()` 零警告通过）
- **高分屏与渲染后端**：Windows 实机 D3D11 RHI 与 150% 分数倍缩放及软件回退路径全数截屏实检通过（`CAPTURE_DONE warnings=0`）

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
