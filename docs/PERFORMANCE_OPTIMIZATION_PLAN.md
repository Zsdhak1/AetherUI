# AetherUI 性能剖析与分阶段优化计划书

> [!IMPORTANT]
> **核心目标**：在 **100% 保留类苹果物理交互手感与 Material Design 3 视觉品质** 的前提下，系统性消除每帧 CPU 软光栅、滚出视口后的 60Hz 空转动画、重型弹窗控件提前实例化以及局部 QML AOT 退化。
> **范围边界**：全部改造严格限定在 `AetherUI/` 内，绝不触碰 `Scompetition/` 主工程。

---

## 1. 背景与当前性能基线（Baseline · Build v72）

基于 Build v72 的 `tst_aether_bench.exe` C++ 微基准、`all_aotstats` QML AOT 统计、源码管线静态审计与 `AetherGallery.exe` 实机进程采样，当前框架性能基线如下：

| 维度 / 指标 | 当前实测基线（Build v72） | 评估结论 |
| :--- | :--- | :--- |
| **物理弹簧求解** (`SpringSolver::step`) | `21.17 ns/step`（`4,723 万步/秒`） | 极快，非瓶颈 |
| **MD3 HCT 调色板重建** (`PaletteEngine::populate`) | 均值 `0.289 ms`，p95 `0.418 ms`（`3,460 次/秒`） | 极快，切主题占单帧预算 `< 2%` |
| **对比度计算 / 图标查表** (`contrastRatio` / `IconLookup`) | `53.99 ns/op`；枚举 `49.65 ns/op`，名称 `66.42 ns/op` | 极快，非瓶颈 |
| **QML AOT 编译覆盖率** (`all_aotstats`) | `8,548 / 8,800`（`97.14%`） | 整体优秀，但单文件存在严重退化（`SettingGroup.qml` 仅 `13.95%`） |
| **离屏 FBO 与阴影管线** | `0` 处 `layer.enabled: true`、`0` 处 `MultiEffect`；[ElevationShadow.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/core/ElevationShadow.qml) + [rounded_shadow.frag](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/tools/shaders/rounded_shadow.frag) 为单 Pass 解析 SDF | 架构优秀，零 FBO 显存与合批开销 |
| **大数据虚拟化** | [DataTable.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/DataTable.qml#L1016)（`ListView`）、[TreeView.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/TreeView.qml#L129)（`TableView`） | 均已虚拟化 |
| **静态页实机待机**（`AetherGallery.exe` PID `43632`） | 工作集 `74.5 MB`，空闲 CPU 约 `1.6%` 单核 | 表现良好 |
| **动画重页 / 多页切换后实机观测**（`AetherGallery.exe`） | 工作集峰值 `388.5 MB`，累计 CPU `89.8 s` | **主要优化靶点**：每帧 CPU 软光栅 + 滚出视口空转 + 预建弹窗对象 |

---

## 2. 总体优化路线图

```mermaid
flowchart LR
    P0["Phase 0: qmlprofiler 实机帧级建档 (0.5h)"]
    P1["Phase 1: 零风险速赢 (AOT 修复 + 弹窗懒加载, 1.5-2h)"]
    P2["Phase 2: 视口感知动画节流 (消除屏幕外 60Hz 空转, 1.5-2h)"]
    P3["Phase 3: 3 个 QQuickPaintedItem 纯 GPU 化 (4-6h)"]
    P4["Phase 4: 性能回归基准与门禁 (1h)"]

    P0 --> P1 --> P2 --> P3 --> P4
```

---

## 3. 四大核心瓶颈与分阶段实施方案

### Phase 0：建立帧级实机基线（`qmlprofiler` 量化建档 · 预计 0.5h）

- **工具链确认**：本机已安装 `G:\Dev\Qt\6.8.3\msvc2022_64\bin\qmlprofiler.exe`，可直接搭配 `qt-qml-profiler` 的解析脚本输出 JSON 指标与源码行热点报告。
- **构建独立分析目录**（不污染现有 `build-static` / `build-shared`，不修改 `CMakeLists.txt`）：
  ```powershell
  cmd.exe /c "call `"D:\11AndroidLearnings\Env\Visual Studio 2026\VC\Auxiliary\Build\vcvars64.bat`" && cmake -B G:\Projects\CodexProjects\Scompetition\AetherUI\build-profile -S G:\Projects\CodexProjects\Scompetition\AetherUI -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_FLAGS=`"-DQT_QML_DEBUG`" -DCMAKE_PREFIX_PATH=`"G:\Dev\Qt\6.8.3\msvc2022_64`" && cmake --build G:\Projects\CodexProjects\Scompetition\AetherUI\build-profile --target AetherGallery"
  ```
- **录制 3 个标准交互场景 `.qtd` Trace**：
  1. **冷启动 + 快速切换全部 7 个 Gallery 页面**：重点观测 `Creating` / `Compiling` 耗时与 QV4 内存峰值。
  2. **`Communication` 动画重页滚动与悬停**：重点观测多波浪 `ProgressBar` + `BusyIndicator` + `Skeleton` 并存时的 `frame_ms_p95` / `frame_ms_p99` 与 `frames_over_33ms`。
  3. **`Containment` / `TextInputs` 交互压力**：展开 `DateTimePicker`、`ComboBox`、`DataTable` 滚动与悬停滑移，重点观测每帧 `Binding` / `Javascript` 毫秒占比及 QV4 GC 分配量。
- **阶段产出**：保存一份独立基线剖析报告，作为 Phase 1–3 优化前后客观验收基准。

---

### Phase 1：高收益低风险速赢（AOT 修复 + 重型控件懒加载 · 预计 1.5–2h）

#### 1.1 修复 `SettingGroup.qml` AOT 严重退化（`13.95%` → `≥ 95%`）
- **现状问题**：[SettingGroup.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/SettingGroup.qml#L6-L25) 当前 AOT 编译率仅 **`6 / 43 (13.95%)`**（全库平均 `97.14%`），原因是直接继承 `AU.Card` 并覆写了 `default property alias rowsData`，导致 `qmlcachegen` 无法解析组件内 `id`（`hoverYSpring`、`rowsColumn`、`rowsHover`、`group`），高频行悬停与布局回调全部退化回 JS 解释执行。
- **改造方案**：
  - 将 [SettingGroup.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/SettingGroup.qml) 根元素改为 `Item`（或 `T.Control`），内部组合一个 `AU.Card { id: cardFrame }` 并透传 `variant`、`elevation`、`cornerRadius`、`padding` 等必要属性，彻底消除 `default property` 继承遮蔽冲突。
  - 顺手检查其余 AOT `< 90%` 的文件：[PageStack.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/PageStack.qml)（`77.78%`）、[Accordion.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/Accordion.qml)（`80%`）、[MenuSectionHeader.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/MenuSectionHeader.qml)（`83.33%`）、[FabMenu.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/FabMenu.qml)（`89.39%`）、[SwipeListItem.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/SwipeListItem.qml)（`89.63%`），补充低成本显式类型注解。

#### 1.2 `DateTimePicker.qml` 弹窗子树与 31 个弹簧懒加载
- **现状问题**：单个 [DateTimePicker.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/DateTimePicker.qml#L568-L855) 实例创建时即实例化 **34 个 `AU.SpringBehavior`**（每个包含 1 个 C++ `SpringSolver` + 1 个 `FrameAnimation` + 1 个 `Connections`，折叠态就预创建 `100+` 个 `QObject` 与完整日历/4 列时间滚轮子树），而未展开时触发输入框实际仅用到其中 **3 个**（`focusExpandSpring`、`chevronSpring`、`clearSpring`）。
- **改造方案**：
  - 在 `DateTimePicker` 根部仅保留折叠态所需的 3 个弹簧，新增 `property bool _popupInstantiated: false`。
  - 首次调用 `openPopup()` 时将 `_popupInstantiated = true`，通过 `Loader` 延迟实例化 `pickerPopup` 及其内部日历网格、时间滚轮和其余 **31 个弹窗专用 `AU.SpringBehavior`**（`popupWidthSpring`、`popupHeightSpring`、`day*`、`month*`、`year*`、`hour*`、`minute*`、`second*`、`amPm*`）。
  - 保持对外属性（`popupOpened`、`springRunning`、`formattedText`、`popup`）与所有 `objectName` 100% 兼容现有 [tst_m2_overlays.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/tests/qml/tst_m2_overlays.qml) 断言。

#### 1.3 `ColorPicker.qml` 与 `ColorWell.qml` 按需实例化检查
- **现状问题**：[ColorPicker.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/ColorPicker.qml) 含 **12 个 `AU.SpringBehavior`** 及 2 个 `Canvas`。
- **改造方案**：核查并确保 [ColorWell.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/ColorWell.qml) 的弹窗内 `ColorPicker` 采用 `Loader` 懒加载，表单中放置多个 `ColorWell` 时不在初始化阶段预创建色板与 `Canvas`。

- **Phase 1 预期收益**：含多个表单/选择器的复杂页面首次实例化耗时下降 **50%–75%**，`SettingGroup.qml` AOT 率从 `13.95%` 升至 **`≥ 95%`**。

---

### Phase 2：视口感知动画节流（消除屏幕外 60Hz 空转 · 预计 1.5–2h）

- **现状问题**：[ProgressBar.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/ProgressBar.qml#L75)、[BusyIndicator.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/BusyIndicator.qml#L87)、[Skeleton.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/Skeleton.qml#L19)、[Badge.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/Badge.qml#L146)、[ExpressiveShape.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/core/ExpressiveShape.qml#L92) 与 [ExpressiveButton.qml](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/qml/controls/ExpressiveButton.qml#L241) 中的无限循环动画（`loops: Animation.Infinite` / `FrameAnimation`）仅判断 `visible && !AU.Theme.reduceMotion`。在 `ScrollView` / `Flickable` 长页面里，滚出屏幕外的控件 `visible` 依然为 `true`，导致后台持续以 60Hz 唤醒渲染线程提交整窗重绘。
- **工程方案**：
  - 在 C++ 层新增轻量级附加对象（例如 `AU.ViewportActivity`），自动挂钩所属 `QQuickWindow::visibility` / `active` 状态及最近祖先 `Flickable`（`ScrollView`）的 `contentY` / `contentX` / `height` / `width` 变化事件（零每帧 JS 轮询）。
  - 暴露只读布尔属性 `inViewport`（自带 `64 px` 视口外预热缓冲区，避免滚入瞬间动画突变）与全局开关 `AU.Theme.pauseAnimationsWhenHidden`。
  - 将上述 6 个控件的无限动画 `running` 条件统一并入 `inViewport` 门控；滚出视口或窗口最小化时自动暂停，滚回视口时无缝恢复。
- **Phase 2 预期收益**：长页面停留在无可见动画区域时，即使页面其他位置存在大量 `Skeleton`、`BusyIndicator` 或波浪 `ProgressBar`，待机空闲 CPU 降至 **`< 1%`**、零无效帧提交。

---

### Phase 3：核心自绘控件纯 GPU 化（消除 `QQuickPaintedItem::Image` 逐帧 CPU 软光栅 · 预计 4–6h）

- **现状问题**：以下 3 个自绘控件全部继承 `QQuickPaintedItem` 并固定使用 `QQuickPaintedItem::Image`，动画每帧在 CPU 上执行 `QPainter` 软光栅化再把 `QImage` 上传到 D3D11 纹理：
  - [LinearProgressPainter.h](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/LinearProgressPainter.h) / [LinearProgressPainter.cpp](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/LinearProgressPainter.cpp#L189)
  - [CircularProgressPainter.h](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/CircularProgressPainter.h) / [CircularProgressPainter.cpp](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/CircularProgressPainter.cpp#L135)
  - [ExpressiveShapePainter.h](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/ExpressiveShapePainter.h) / [ExpressiveShapePainter.cpp](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/ExpressiveShapePainter.cpp#L90)（开启 `glowEnabled` 时每帧还会循环构造 `kGlowLayers` 层 `QPainterPath`）
- **架构原则**：
  - 对外 QML 类型名、全部 `Q_PROPERTY` 以及 `ExpressiveShapePainter::containsShapePoint(x, y)` 命中检测 API **100% 向后兼容**。
  - 复用现有 [rebake_shaders.ps1](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/tools/rebake_shaders.ps1) 与 `qsb.exe`（`--glsl "150,330,300es" --hlsl 50 --msl 12`）预烘焙 `.frag.qsb`。
  - 严格保留 `AU.Theme.rhiAccelerated && !AU.Theme.simulateSoftwareFallback` 开关，在 Software 渲染后端下自动回退至现有 `QPainter` 软渲染路径（或在 Software 下自动裁剪高成本发光层），确保零黑屏/零白屏。
- **分步替换顺序（按收益 / 复杂度排序）**：
  1. **`LinearProgressPainter` → 单 Pass 解析 SDF `ShaderEffect`（`linear_progress.frag.qsb`）**
     - 完整覆盖全部 14 个属性：`progress`、`indeterminate`、`indeterminatePhase`、`wavy` 正弦波（`waveAmplitude` / `waveAmplitudeFactor` / `waveLength` / `wavePhase`）、`trackHeight`、`trackGap`、`showStopIndicator`、`activeColor`、`trackColor`、`completionSheen`。
     - 收益：整条宽进度条从每帧 CPU 光栅 + 纹理上传降为 **1 个 GPU Quad**，且任意 DPI 下边缘抗锯齿更锐利。
  2. **`CircularProgressPainter` → 单 Pass 极坐标解析 SDF `ShaderEffect`（`circular_progress.frag.qsb`）**
     - 完整覆盖全部 17 个属性：`progress`、`indeterminate` 旋转弧、`wavy` 极坐标波浪、`morphing` / `morphPhase` 形状变形、`contained` 容器底圆、`strokeWidth`、`trackGap`、`showTrack`、`completionPulse`。
     - 收益：页面并发显示多个加载圈时 CPU 占用近零，彻底消除纹理上传抖动。
  3. **`ExpressiveShapePainter` → GPU 解析轮廓 SDF `ShaderEffect`（`expressive_shape.frag.qsb`）**
     - 完整覆盖全部 17 个属性（`shape` / `fromShape` 极坐标半径插值、`morphProgress`、`shapeRotation`、`amplitudeScale`、`contentInset`、单 Pass 连续指数衰减外发光 `glowEnabled`/`glowRadius`/`glowOpacity`、顶部光泽 `topSpecular`、描边 `strokeWidth`），保留 C++ 精确命中检测 `containsShapePoint(x, y)`。
     - 收益：消除 `kGlowLayers` 多层路径描摹导致的 CPU 尖刺，并使外发光过渡比离散多层叠加更细腻。

---

### Phase 4：性能回归基准与长期门禁（预计 1h）

- **扩展 [tst_aether_bench.cpp](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/tests/cpp/tst_aether_bench.cpp)**：
  - 新增 QML 组件实例化微基准（批量创建 20 个 `DateTimePicker`、50 个 `Button`、100 行 `DataTable` 的耗时与 `QObject` 数量），形成自动化防退化基线。
- **建立发布前性能检查清单**：
  - `AetherUILib_qmllint`：退出码 `0`，零错误、零新增非 `[compiler]` 警告。
  - `all_aotstats`：总 AOT 编译率 `≥ 97.5%`，单文件最低不低于 `80%`。
  - 双模式回归（`static` & `shared`）：`tst_aether_core` 与 `tst_aether_qml` 100% 通过且 `QWARN = 0`。
  - D3D11 实机截图验收：`ProgressBar`、`BusyIndicator`、`ExpressiveButton`、`CommunicationPage` 在暗/亮模式与 Software 回退下视觉像素一致，`CAPTURE_DONE warnings=0`。
  - `qmlprofiler` 复测：与 Phase 0 基线并排对照，验证帧时间、JS/Binding 占比与 QV4 分配均达标。

---

## 4. 量化验收指标（KPI 目标表）

| 验收指标 | 当前基线（v72） | 目标值 | 对应阶段 |
| :--- | :--- | :--- | :--- |
| `SettingGroup.qml` AOT 编译率 | `13.95%`（`6 / 43`） | **`≥ 95%`** | Phase 1 |
| 全库 `all_aotstats` AOT 编译率 | `97.14%`（`8,548 / 8,800`） | **`≥ 97.8%`**（无单文件 `< 80%`） | Phase 1 |
| 单个未展开 `DateTimePicker` 预建 `SpringBehavior` 数 | `34` 个 | **`≤ 3` 个**（降幅 `91%`） | Phase 1 |
| 长页面滚出视口后后台空闲 CPU | 持续 60Hz 刷新 | **`< 1%`**（0 无效帧提交） | Phase 2 |
| `Communication` 动画重页 60Hz 帧时间 | Phase 0 `qmlprofiler` 实测值 | **`frame_ms_p95 ≤ 16.7 ms`**，**`frames_over_33ms = 0`** | Phase 2 + 3 |
| 动画重页 / 多页切换工作集内存峰值 | `~388.5 MB` | **`≤ 180 MB`**（静态页保持 `≤ 80 MB`） | Phase 1 + 3 |

---

## 5. 次日开工前待确认项与工程注意事项

1. **开工起点决策**：明天继续时，请确认你想先执行 **Phase 0（先用 `qmlprofiler` 录一段实机交互作为精确基线）**，还是直接从 **Phase 1（`SettingGroup` AOT 修复 + `DateTimePicker`/`ColorWell` 懒加载速赢）** 开始动手。
2. **构建与链接注意事项**：
   - 在执行静态全量构建前，请先关闭当前打开的旧版 `build-static\AetherGallery.exe` 窗口，避免 MSVC `LNK1104` 文件句柄占用。
   - Phase 2 / Phase 3 若改动了任何 C++ `.h` 头文件，需沿用中文区域设置下的 Ninja 依赖防呆规程（清理受影响的 `.obj` 后编译），确保静态与动态构建均加载最新符号。
   - 双模式测试 staging 目录严格禁止运行 `windeployqt.exe`，通过环境变量 `PATH` / `QT_PLUGIN_PATH` / `QML_IMPORT_PATH` 运行 `tst_aether_core` 与 `tst_aether_qml`。
