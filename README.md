# AetherUI

> **Qt 6.8.3+ / C++17 Desktop-First UI Component Library** — Material Design 3 HCT dynamic color system meets Apple HIG spring physics & desktop craft.

AetherUI (`QML URI: Aether.UI`, `CMake target: AetherUI::AetherUI`, version `0.1.0`) 是一套面向现代桌面与工业控制软件的独立可复用 Qt Quick / QML 组件库。全库坚持 **100% Qt Public API**（零私有头文件、零外部 `QtQuick.Controls` 主题依赖），在 MSVC Release 下同时通过 **STATIC** 与 **SHARED** 构建与外部消费者集成验证。

---

## 核心特性

- **Material Design 3 HCT 动态色板（54+ 角色 + 4 语义调和色）**
  - 内置精简版 Google Material Color Utilities (`aether_mcu`)，基于 HCT（Hue / Chroma / Tone）色彩空间从任意种子色生成完整浅/深色、9 种 `SchemeVariant`、连续对比度级别 (`0.0 ~ 1.0`)，并对 `Info / Success / Warning / Danger` 进行色相调和，保障 WCAG AA/AAA 对比度。
  - `AU.ThemeScope` 基于 `QQuickAttachedPropertyPropagator` 实现局部子树主题覆盖（极性、强调种子色、密度、对比度），未覆盖节点零分配直接复用父作用域指针。
- **Apple HIG 物理动效与桌面人机工学**
  - `SpringSolver` 使用闭式解析解 ($O(1)$ per frame)，支持 `setSwiftUISpring(duration, bounce)`、60/120/144Hz 刷新率无关与打断速度保留。
  - `Compact (28 px)` / `Standard (34 px)` / `Touch (40 px)` 三档密度自适应，支持 1 物理像素 `Theme.hairline` 边框、纯键盘 `visualFocus` 外环 (`FocusRing`) 与桌面状态层 (`StateLayer`)。
- **单通道双层解析 SDF 阴影 + 无缝软件回退**
  - `ElevationShadow` 预烘焙 `.qsb` 片段着色器在 D3D11/RHI 下单通道同时渲染 Key + Ambient 两层圆角 SDF 阴影；在 `offscreen` / `software` 渲染或 `forceSoftwareFallback` 下自动切换为纯 QtQuick `Aether.UI.Impl` `SoftwareShadowFallback`（100% AOT 编译）。
- **零构建摩擦离线资产**
  - 仓库直接提交精简双态 Material Symbols Rounded 图标子集字体（150 个精选双态图标，Outline 29 KB + Filled 43 KB）及预烘焙 `.qsb` 着色器，消费者接入无需安装 Python / FontTools / `qsb`。
- **高 AOT 编译率与零警告质量门禁**
  - 全库 38 个公共 `Aether.UI` QML 组件 + 1 个内部 `Aether.UI.Impl` 组件，`all_aotstats` 达到 **1,666 / 1,695 (98.29%)**（`Aether.UI.Impl` **100%**），`all_qmllint` **0 warnings / 0 errors**，单元测试 `QTest::failOnWarning()` 零警告通过。

---

## 环境要求

| 依赖 | 最低/验证版本 | 说明 |
| --- | --- | --- |
| **Qt** | Qt 6.8.3 LTS+ | 需包含 `Core`, `Gui`, `Qml`, `Quick`, `QuickControls2`, `QuickTemplates2`, `QuickLayouts`（测试另需 `Test`, `QuickTest`） |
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
| `AETHER_BUILD_GALLERY` | `${PROJECT_IS_TOP_LEVEL}` | 是否构建 4 页交互展厅 `AetherGallery` |
| `AETHER_INSTALL_GALLERY` | `OFF` | 是否在 `cmake --install` 时安装并部署 `AetherGallery` |
| `AETHER_BUILD_TESTS` | `${PROJECT_IS_TOP_LEVEL}` | 是否构建 C++ 单测、QML QuickTest 与基准测试 |
| `AETHER_REBAKE_SHADERS` | `OFF` | 默认使用仓库预烘焙 `.qsb` 着色器 |

`AetherUIConfig.cmake` 导出的变量与目标：
- 目标：`AetherUI::AetherUI`（统一外观目标，内部正确串联 `AetherUILib`、`AetherUIImplLib`、静态资源/插件初始化目标及 `aether_mcu`）
- 变量：`AETHER_UI_SHARED`（BOOL）、`AETHER_UI_QML_IMPORT_DIR`（`<prefix>/lib/qml`）

---

## 实测性能基准（Windows MSVC 19.51 Release x64）

由 [tst_aether_bench.cpp](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/tests/cpp/tst_aether_bench.cpp) 实测记录：

| 基准项 | 样本规模 | 实测性能 | 说明 |
| --- | --- | --- | --- |
| `PaletteEngine::populate` | 21 种子色 × 2 极性 × 3 对比度 × 5 轮 = **630 次重建** | 平均 **`0.2691 ms`**（中位 `0.2530 ms`，P95 `0.3534 ms`，Max `0.4433 ms`） | 约 **3,715 次/秒**，完整重算 54+4 色板与 WCAG 对比度修正无感知掉帧 |
| `SpringSolver::step` | 3 组刚度/阻尼预设循环 **1,000,000 步** | **`17.25 ns/step`**（**57.96 M steps/s**） | 闭式解析解 $O(1)$ 无数值积分漂移 |
| `PaletteEngine::contrastRatio` | **1,000,000 次** | **`50.00 ns/op`**（**20.00 M ops/s**） | WCAG 2.1 相对亮度比值实时校核 |
| `iconGlyphFromCode / Name` | 枚举 **1,000,000 次** / 名称 **200,000 次** | 枚举 **`43.45 ns/op`** / 名称 **`49.68 ns/op`** | 零字符串解析，常量时间查表 |

---

## 质量验证矩阵

- **QML 编译统计 (`all_aotstats`)**：`1,666 / 1,695`（**98.29%**，`Aether.UI` `98.26%`，`Aether.UI.Impl` **100%**）
- **QML 静态检查 (`all_qmllint`)**：**0 warnings / 0 errors**（覆盖全库 39 个 QML 文件）
- **Qt Private API 审计**：**0** 个 `*Private` 头文件引用，**0** 个内部 `QtQuick.Controls` 样式导入
- **单元测试（STATIC & SHARED 双版本）**：
  - `tst_aether_core`：**5/5 PASS**（WCAG AA/AAA 全色板校验、Spring 60/120/144Hz/50ms 卡顿一致性、字体图标注册）
  - `tst_aether_qml`：**37/37 PASS**（覆盖 M0~M3 全部 38 个公共组件，开启 `QTest::failOnWarning()` 零警告通过）
- **外部消费者实测**：`find_package(STATIC)`、`find_package(SHARED)`、`add_subdirectory` 三种方式全部编译通过且运行期 `warnings=0`
- **高分屏与渲染后端**：Windows 实机 D3D11 RHI 100% (`1280×820`) 与 **150% 分数倍缩放 (`QT_SCALE_FACTOR=1.5`, `1920×1230`, `DPR 1.50×`)** 及软件回退路径全部截屏实检通过

---

## 组件文档与展厅

- 完整组件与 C++ API 手册：[docs/COMPONENTS.md](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/docs/COMPONENTS.md)
- 启动交互式 4 页展厅 `AetherGallery`（切换 `M0 | M1 | M2 | M3`、Seed、Dark/Light、Contrast、Density、Software Fallback）：

```powershell
$env:PATH = "G:\Dev\Qt\6.8.3\msvc2022_64\bin;$env:PATH"
$env:QT_PLUGIN_PATH = "G:\Dev\Qt\6.8.3\msvc2022_64\plugins"
.\build-static\AetherGallery.exe
```

> 若所在构建目录带有低完整性权限限制导致 `0xC0000142`，请将可执行文件复制到常规用户目录运行。
