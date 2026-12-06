# AetherUI Interactive & Engineering Specification

Every component and subagent task in `AetherUI` **MUST** obey all four design and Qt 6.8 engineering rules below so interaction feel, visual polish, AOT compilation, and `qmllint` cleanliness remain uniform across the entire library.

## 1. Input & Trigger Focus DNA
- **Single crisp border only**: Always use `border.width: AU.Theme.hairline` (`1px`) on the background surface; **never** stack a `2px` border with a solid `AU.FocusRing`.
- **Elastic outward focus expansion**: Drive background expansion with `focusExpandSpring` (`stiffness: _focused ? 520.0 : 560.0`, `dampingRatio: _focused ? 0.42 : 0.52`, velocity impulse `>= 12.0` on focus gain under `!AU.Theme.reduceMotion`), expanding `+2px` outward on all four sides without shifting inner content or layout metrics.
- **Flush translucent halo**: Place `focusHalo` (`z: -1`) inside `bgRect` with `anchors.margins: -3.0 * _haloSpread`, `border.width: 4`, opacity `min(1.0, _haloSpread)`, and accent alpha `0.26` (dark) / `0.18` (light).

## 2. Shared Pointer-Tracking Gliding Hover Pill
- Discrete grids, option lists, segmented tracks, tabs, and time columns **MUST** use a single **shared gliding hover pill** instead of per-item isolated blinking `AU.StateLayer` hover rectangles.
- Use `AU.SpringBehavior` (`stiffness: 680.0`, `dampingRatio: 0.72`) for pill X/Y/W geometry and `1400.0 / 0.90` for hover opacity.
- **Snap on entry**: When the pointer enters from outside (`prevHovered < 0`), snap the hover spring to the entered cell/row before animating so the pill never flies in from `(0, 0)`.
- Hide the hover pill while dragging or when hovering the currently active/selected item so hover never fights the active pill.

## 3. Press-and-Drag Scrubbing & Apple Grab Lift
- Any selectable track, calendar grid, month grid, or discrete time column **MUST** support **press-and-drag continuous selection** via a unified `MouseArea` (`hoverEnabled: true`, `preventStealing: true`).
- **Grab lift (`grabSpring`)**: `stiffness: _dragging ? 1600.0 : 950.0`, `dampingRatio: _dragging ? 0.66 : 0.64`, scaling the active pill by `+10%–14%` during press/drag and releasing cleanly.
- **Continuous tracking + elastic snap**: While `_dragging`, drive the active pill smoothly at `stiffness: 1800.0, dampingRatio: 0.92` (`velocity`-proportional subtle squash & stretch where appropriate) and live-update the underlying selection as the pointer scrubs across items; on release, switch to `stiffness: 780.0, dampingRatio: 0.66–0.70` for an elastic snap into the final cell/row.
- For scrollable columns (`ListView`), set `interactive: false` so press-and-drag scrubbing never fights `Flickable`, wire `onWheel` for desktop mouse-wheel scrolling, and drive smooth edge auto-scroll during drag near the top/bottom 24px edges.

## 4. Non-Uniform Popups & Qt 6.8 AOT / `qmllint` Discipline
- Popups/menus expand **non-uniformly** (width leads: `640–680 / 0.72–0.77`, height unfurls elastically: `320–360 / 0.64–0.71`), reveal unstretched content inside a `clip: true` `clipViewport`, and auto-flip (`_openAbove` / `_alignRight`) against window edges.
- Always declare `pragma ComponentBehavior: Bound`, prefix `AU.ThemeScope` with `<controlId>.AU.ThemeScope`, use `Layout.preferredWidth/Height` (never `width`/`height`) inside Layouts, use `Window.width`/`Window.height`, position `ListView` internal pills via `list.originY + spring.value - list.contentY`, include every active spring in `springRunning`, and in test `finally` blocks always restore `AU.Theme.reduceMotion = true` **before** closing/blurring springs.
- **One-shot kick/slide springs**: Calling `spring.snapTo(kick)` overwrites BOTH `solver.value` AND `solver.target` (stopping the spring). You **MUST** immediately set `spring.solver.target = restValue` (e.g. `0.0` or `1.0`) right after `snapTo(kick)`, and always `snapTo(restValue)` on popup open/close so offset springs can never freeze mid-flight.
