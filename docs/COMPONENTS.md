# AetherUI 组件与 API 参考手册

本文档列出 `Aether.UI`（`VERSION 1.0`）对外暴露的全部 **C++17 核心单例 / 附加属性 / 枚举** 以及 **38 个公共 QML 组件**（涵盖 M0 基础原语、M1 核心控件、M2 容器/表单/浮层、M3 导航/数据表格/应用壳层）。

> 用法前缀约定：`import Aether.UI as AU`

---

## 一、C++ 核心单例、附加属性与枚举

### 1. `AU.Theme`（全局单例，`QML_SINGLETON`）

全局主题状态与硬件能力总控：

| 属性 / 方法 | 类型 / 签名 | 说明 |
| --- | --- | --- |
| `colorMode` | `ThemeMode.Mode` | 极性策略：`System` / `Light` / `Dark` |
| `effectiveDark` | `bool` (readonly) | 当前实际生效的深色标志 |
| `seedColor` | `color` | 品牌种子色（默认 `#2563EB`） |
| `schemeVariant` | `SchemeVariant.Variant` | MCU 色板算法变体 |
| `contrastLevel` | `real` (`0.0 ~ 1.0`) | 连续对比度等级（`0.0` Std / `0.5` Med / `1.0` High AAA） |
| `density` | `Density.Level` | 桌面密度：`Compact` / `Standard` / `Touch` |
| `reduceMotion` | `bool` | 减弱动效（将 Spring 时长与动画收敛为瞬态切换） |
| `reduceTransparency` | `bool` | 降低半透明磨砂层对比透出 |
| `hardwareRhiAccelerated` | `bool` (readonly) | 检测底层是否运行在硬件 RHI（D3D11/Vulkan/Metal/OpenGL） |
| `simulateSoftwareFallback` | `bool` | 调试开关：强制模拟软件回退外观 |
| `rhiAccelerated` | `bool` (readonly) | 最终 RHI 着色器开关（`hardwareRhiAccelerated && !simulateSoftwareFallback`） |
| `devicePixelRatio` | `real` (readonly) | 与主窗口同步的当前 DPR |
| `hairline` | `real` (readonly) | 精确 `1 / DPR` 物理 1 像素线宽（高分屏不发虚） |
| `lastPaletteRebuildMs` | `real` (readonly) | 最近一次 HCT 色板重算耗时（毫秒） |
| `colors` | `ColorPalette*` (CONSTANT) | 54+4 角色调色板实例 |
| `metrics` | `ThemeMetrics*` (CONSTANT) | 当前密度与全局圆角/间距指标 |
| `uiFontFamily` / `monoFontFamily` / `iconOutlineFamily` / `iconFilledFamily` | `string` (readonly) | 已注册的 CJK+Latin、等宽、双态图标字体族名 |
| `iconGlyph(iconName)` / `iconGlyphByName(name)` | `string` | 通过 `IconName` 枚举或名称快速获取 PUA 字形码点 |
| `contrastRatio(fg, bg)` | `real` | 计算 WCAG 2.1 对比度比值 |
| `syncWithWindow(win)` | `void` | 手动绑定 `QQuickWindow` 同步 DPR 与 RHI 状态 |

### 2. `AU.ThemeScope`（附加属性，`QML_ATTACHED(ThemeScope)`）

基于 `QQuickAttachedPropertyPropagator` 向子树传播局部覆盖；未覆盖节点零分配直接复用父级指针。

| 附加属性 | 类型 | 说明 |
| --- | --- | --- |
| `AU.ThemeScope.colorMode` | `ThemeMode.Mode` | 局部深/浅色岛（支持 `RESET` 恢复继承） |
| `AU.ThemeScope.accentSeed` | `color` | 子树局部品牌种子色（立即触发子树 `ColorPalette` HCT 调和重算） |
| `AU.ThemeScope.density` | `Density.Level` | 子树密度（如侧栏 `Compact` + 主区 `Standard`） |
| `AU.ThemeScope.contrastLevel` | `real` | 子树对比度覆盖 |
| `AU.ThemeScope.effectiveDark` | `bool` (readonly) | 解析后当前节点实际生效的深色标志 |
| `AU.ThemeScope.colors` | `ColorPalette*` (readonly) | 当前节点实际解析的色板 |
| `AU.ThemeScope.metrics` | `ThemeMetrics*` (readonly) | 当前节点实际解析的指标 |

### 3. `ColorPalette` 角色矩阵（54+ 角色）

- **Surface & Neutral**: `surface`, `surfaceDim`, `surfaceBright`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`, `onSurface`, `onSurfaceVariant`, `outline`, `outlineVariant`, `scrim`, `shadow`, `inverseSurface`, `inverseOnSurface`, `inversePrimary`
- **Brand Accents**: `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `secondary`, `onSecondary`, `secondaryContainer`, `onSecondaryContainer`, `tertiary`, `onTertiary`, `tertiaryContainer`, `onTertiaryContainer`
- **Semantic Harmonized**: `info`, `onInfo`, `infoContainer`, `onInfoContainer`, `success`, `onSuccess`, `successContainer`, `onSuccessContainer`, `warning`, `onWarning`, `warningContainer`, `onWarningContainer`, `danger`, `onDanger`, `dangerContainer`, `onDangerContainer`, `error`, `onError`, `errorContainer`, `onErrorContainer`

### 4. `ThemeMetrics` 指标

- **随密度动态缩放**: `controlHeight`, `smallControlHeight`, `touchTargetMin`, `rowHeight`, `menuItemHeight`, `menuPaddingH`, `toolbarHeight`, `railCollapsedWidth`, `railExpandedWidth`, `formPaddingH`, `iconSizeButton`, `iconSizeNav`
- **常量圆角与间距**: `radiusNone`, `radiusXs`, `radiusSm`, `radiusMd`, `radiusLg`, `radiusXl`, `radiusFull`, `space2`, `space4`, `space6`, `space8`, `space12`, `space16`, `space20`, `space24`, `space32`, `focusRingWidth`, `focusRingGap`

### 5. `AU.SpringSolver`（C++ 闭式弹簧解算器）

- 属性：`value`, `target`, `velocity`, `stiffness`, `dampingRatio`, `running` (readonly), `precision`
- 方法：`setSwiftUISpring(duration, bounce)`、`step(dtSeconds)`、`snapTo(v)`

### 6. 枚举命名空间（`Enums.h`）

| 命名空间 | 可选值 |
| --- | --- |
| `AU.ThemeMode` | `System`, `Light`, `Dark` |
| `AU.SchemeVariant` | `TonalSpot`, `Neutral`, `Content`, `Expressive`, `Fidelity`, `Vibrant`, `Monochrome`, `Rainbow`, `FruitSalad` |
| `AU.Density` | `Compact`, `Standard`, `Touch` |
| `AU.ControlSize` | `Small`, `Standard`, `Large` |
| `AU.Tone` | `Neutral`, `Primary`, `Info`, `Success`, `Warning`, `Danger` |
| `AU.ButtonVariant` | `Filled`, `Tonal`, `Outlined`, `Text`, `Elevated` |
| `AU.CardVariant` | `Elevated`, `Filled`, `Outlined` |
| `AU.IconName` | `None` 及 150 个精选双态图标枚举（如 `Home`, `Settings`, `Search`, `CheckCircle`, `Warning`, `Delete`, `Dashboard`, `Palette`, `AutoAwesome`, `Bolt` 等，详见 [IconCodepoints.h](file:///G:/Projects/CodexProjects/Scompetition/AetherUI/src/Aether/UI/cpp/IconCodepoints.h)） |

---

## 二、L0 基础原语（6 个，M0）

1. **`Text`** (`Text`)：内置桌面排版阶梯（`typescale: "bodyMedium"` 等）、可选 `tabularNumbers`（启用 `tnum` 防止表格/速率跳动）、`monospace` 与 `animatedTransform`。
2. **`Icon`** (`Item`)：双态图标字体与可选 SVG `source` 混合渲染；核心属性 `name` (`AU.IconName`)、`filled`、`size`、`color`、`source`。
3. **`StateLayer`** (`Rectangle`)：桌面级极克制悬停/按压/拖拽/选中状态层；支持 `hovered`、`pressed`、`dragged`、`selected`、`touchRippleEnabled`、`stateColor`。
4. **`FocusRing`** (`Rectangle`)：仅在键盘导航 (`visualFocus`) 激活的双层外焦点环；属性 `active`、`tone`、`gap`、`ringWidth`、`targetRadius`。
5. **`ElevationShadow`** (`Item`)：单通道 RHI 解析 SDF 阴影（`0..4` 级）+ 自动软件回退；属性 `elevation`、`radius` 及四角独立圆角、`blur`、`spread`、`offsetX`、`offsetY`、`shadowColor`、`fallbackBorderColor`、`forceSoftwareFallback`。
6. **`SpringBehavior`** (`QtObject`)：QML 声明式弹簧控制器；属性 `targetValue`、`preset` (`"microSnappy"`, `"popoverSnappy"`, `"sheetSmooth"`, `"dialogEnter"`, `"custom"`)、`stiffness`、`dampingRatio`、`value` (readonly)、`velocity` (readonly)、`running` (readonly)。

---

## 三、M1 核心控件（11 个）

1. **`Button`** (`T.Button`)：5 种变体 (`ButtonVariant`) × 6 种语义色 (`Tone`) × 3 档尺寸 (`ControlSize`)；支持前后图标 `iconName` / `trailingIconName`、`iconFilled`、`loading`（阻塞点击并显示加载环）、`cornerRadius` 与按压 0.98× 微缩放。
2. **`IconButton`** (`T.Button`)：紧凑方形或圆形图标按钮；核心属性 `iconName`、`checkedIconName`、`iconFilled`、`filledWhenChecked`、`variant`、`tone`、`controlSize`、`circular`。
3. **`CheckBox`** (`T.CheckBox`)：三态复选框 (`tristate` / `Qt.PartiallyChecked`)；支持 `tone` 语义高亮、动画勾选矢量与 `visualFocus` 焦点环。
4. **`RadioButton`** (`T.RadioButton`)：平滑缩放心圆单选按钮；支持 `tone` 与群组键盘方向键导航。
5. **`Switch`** (`T.Switch`)：Apple HIG 弹簧位移拨动开关；按压态拇指横向微延展，支持 `tone`。
6. **`Slider`** (`T.Slider`)：支持连续值与离散 `stepSize`；属性 `tone`、`showTicks`、`showValueBubble`（拖拽气泡数值）、`valueDecimals`。
7. **`TextField`** (`T.TextField`)：桌面表单输入框；支持 `leadingIcon`、`trailingIcon`、`clearable`（一键清空）、`passwordToggle`（密文切换）、`invalid`（危险态边框）、`monospace`、`tabularNumbers`、`controlSize` 及图标遮罩防文本透撞。
8. **`SegmentedControl`** (`T.Control`)：滑动药丸指示器分段控制器；属性 `model`（字符串数组或 `{label, icon}` 对象数组）、`currentIndex`、`controlSize`、`fillWidth`，信号 `activated(index)`，支持 `Left/Right/Home/End` 键盘导航。
9. **`Tag`** (`T.Control`)：状态/筛选标签；属性 `text`、`tone`、`iconName`、`iconFilled`、`outlined`、`closable`、`checkable`、`checked`、`tabularNumbers`，信号 `clicked()` / `closed()`。
10. **`ProgressBar`** (`T.ProgressBar`)：确定态进度条与流畅不确定态穿梭动效 (`indeterminate`)；属性 `tone`、`trackHeight`。
11. **`BusyIndicator`** (`T.BusyIndicator`)：硬件 `Shape` / 平滑旋转等待指示器；属性 `tone`、`indicatorSize`、`indicatorColor`。

---

## 四、M2 容器、桌面表单与浮层（11 个）

1. **`Card`** (`T.Control`)：Surface Container 分层卡片；属性 `variant` (`Elevated` / `Filled` / `Outlined`)、`elevation`、`cornerRadius`、`interactive`、`selected`，信号 `clicked()`。
2. **`Divider`** (`Item`)：1 物理像素 `Theme.hairline` 分割线；属性 `orientation` (`Qt.Horizontal` / `Qt.Vertical`)、`insetStart`、`insetEnd`、`strong`、`color`。
3. **`Badge`** (`Item`)：数字/文本/红点角标；属性 `count`、`maxCount`、`text`、`dot`、`showZero`、`tone`、`bordered`。
4. **`FormField`** (`Item`)：桌面表单字段包装器；属性 `label`、`helperText`、`errorText`、`requiredField`、`trailingMeta`，自动联动错误态高亮文本。
5. **`ToastBanner`** (`T.Control`)：页内状态横幅通知；属性 `title`、`message`、`tone`、`iconName`、`actionText`、`closable`、`elevated`，信号 `actionTriggered()` / `closed()`。
6. **`SpinBox`** (`T.SpinBox`)：桌面步进器；内置减/加按钮、`controlSize`、`invalid`、`suffix`、`tabularNumbers`。
7. **`ComboBox`** (`T.ComboBox`)：下拉选择框，自带自适应 `Popup` 列表、键盘筛选与滚轮选择；属性 `controlSize`、`invalid`、`placeholderText`、`leadingIcon`。
8. **`Menu`** (`T.Menu`) & **`MenuItem`** (`T.MenuItem`)：原生桌面上下文/下拉菜单；`Menu` 自动测量所有子项最宽宽度 (`_measuredWidth`) 避免截断，超出视口自动滚动；`MenuItem` 支持 `iconName`、`iconFilled`、`shortcutText`（右对齐等宽快捷键提示）及 `tone: AU.Tone.Danger` 危险动作。
9. **`Tooltip`** (`T.ToolTip`)：反色高对比悬浮提示，支持带边框键帽风格 `shortcut`（如 `"Ctrl+S"`）。
10. **`Dialog`** (`T.Dialog`)：模态/非模态对话框；支持居中弹性缩放进场、渐变 `scrim` 遮罩；属性 `title`、`subtitle`、`iconName`、`tone`、`showCloseButton`、`acceptText`、`rejectText`、`destructive`。

---

## 五、M3 桌面导航、虚拟化表格与 AppShell（10 个）

1. **`ScrollBar`** (`T.ScrollBar`)：纤细桌面自动淡出滚动条，悬停适度加宽并遵循 `AlwaysOff` / `alwaysVisible` 策略。
2. **`ScrollView`** (`T.ScrollView`)：集成 Aether `ScrollBar` 的通用滚动容器。
3. **`ListItem`** (`T.ItemDelegate`)：设置项/侧栏/状态列表行；支持 `title`、`subtitle`、`leadingIcon`、`leadingIconFilled`、`trailingIcon`、`trailingText`、`badgeCount`、`badgeTone`、`selected`、`showDivider`、`tabularNumbers`、`tone`。
4. **`TabButton`** (`T.TabButton`) & **`TabBar`** (`T.TabBar`)：桌面多页标签栏；`TabBar` 支持 `SpringBehavior` 滑动下划线或分段胶囊模式 (`pillStyle`) 与 `showBottomDivider`；`TabButton` 支持 `iconName`、`iconFilled`、`badgeCount` 与可关闭按钮 (`closable` + `closeRequested()`)。
5. **`NavigationRail`** (`T.Control`)：可展开/折叠桌面主导航栏；支持品牌图标/标题 (`title`, `brandIcon`)、角标、头部/底部插槽 (`headerContent`, `footerContent`)、`expanded` / `collapsible` 及 `activated(index)` 信号。
6. **`Drawer`** (`T.Drawer`)：支持左右/上下边缘滑入的模态抽屉，内置 `title`、`subtitle`、`showCloseButton`、`drawerContent` 与 `footerContent`。
7. **`SplitView`** (`T.SplitView`)：带悬停/按压视觉抓手 (`SplitHandle`) 的桌面分栏容器。
8. **`DataTable`** (`T.Control`)：高性能虚拟化表头排序桌面表格；属性 `columns`、`rows`、`currentRow`、`sortColumn`、`sortAscending`、`striped`、`emptyText`，支持点击/双击行 (`rowClicked`, `rowDoubleClicked`)、列头排序 (`sortRequested`) 与键盘行切换，数据单元格自动应用 `tnum`。
9. **`AppShell`** (`T.Control`)：一体式桌面工作台壳层（`NavigationRail` + 顶栏 `pageTitle` / `pageSubtitle` / `toolbarActions` + 主内容区 + 可选右侧 `inspectorVisible` 检查器面板）；属性 `navModel`、`currentNavIndex`、`navExpanded`、`appTitle`、`brandIcon`、`pageTitle`、`pageSubtitle`、`inspectorVisible`、`inspectorWidth`、`toolbarActions`、`inspectorContent`，信号 `navActivated(index)`。

---

## 内部私有模块：`Aether.UI.Impl`

- `SoftwareShadowFallback`：仅供 `ElevationShadow` 在非硬件加速 RHI 或调试回退模式下内部调用（100% AOT 编译）。外部消费者仅需 `import Aether.UI`。
