# QML Gotchas

Each of these has already cost a debugging session on this box (Qt 6.11–6.12, upstream quickshell). None of them produce a warning. The QML is valid and it silently misbehaves. Fuller stories live in [`design-notes.md`](design-notes.md).

## Input

- **`MouseArea` under a passive `TapHandler` gets nothing through.** With a `MouseArea` anywhere below, the ancestor `TapHandler` sees zero events. Use pointer handlers throughout bar widgets
- **An always-mapped layer surface captures input everywhere.** `enabled: false` on a `MouseArea` doesn't change the Wayland input region. Use `mask: anyOpen ? null : emptyMask` with `Region { id: emptyMask }`. Skipping it locks the whole desktop
- **A touchpad ends a scroll with a zero-delta wheel event.** `angleDelta.y > 0 ? up : down` counts it as one extra step down each time the fingers lift. Return early on a zero delta
- **`TextInput.cursorVisible: false` doesn't hide the cursor.** Use an empty `cursorDelegate`. Blinking elements can be in their off phase in any one screenshot

## Sizing and layout

- **A `ScrollBar` with an empty `background` collapses to zero width** and silently renders nothing, because it sizes itself from its background and content item. Give it an explicit `implicitWidth` (`NScrollView.qml`)
- **`Loader` with `anchors.fill: parent` on an unsized `Item` makes the item 0×0.** It still draws but can't be clicked. Bind real `width`/`height` to the implicit size on the wrapper
- **`Layout.preferredWidth` is only a hint.** A fixed-width child next to a `fillWidth` sibling needs `minimumWidth` and `maximumWidth` too. Then let something else shrink and elide
- **A `Chamfer` inside a `Layout` needs a sized wrapper `Item`**

## Bindings that don't re-run

- **`Grid` implicit size goes stale** with the `rows: 1000`/`columns: 1000` trick. Don't bind to it
- **A binding whose body calls a singleton function doesn't reliably re-run** when the function's inputs change, even though a direct call returns the right answer. Inline the logic so every dependency is a plain property read (`Tray.qml`'s inline/drawer split)
- **Sums over `repeater.itemAt(i)` don't register dependencies.** Add an `int` counter, bump it in each item's `onWidthChanged`/`onHeightChanged`, and read it at the top of the binding
- **A `DragHandler` breaks the `x`/`y` bindings of its target** the moment it moves it. To send the item back (a "reset position"), reassign the binding with `Qt.binding` (`DesktopWidgets.qml`)
- **Anchors built from a size that changed that way go stale too.** Use plain `x`/`y` bindings (`x: (parent.width - width) / 2`)
- **Conditional anchors don't re-resolve after `Settings` loads.** Same fix
- **`Quickshell.screens[0]` doesn't reliably invalidate bindings,** and `===` against it fails on real multi-monitor hardware. Compute "am I primary" into a stored property from `onScreenChanged` and `Component.onCompleted`

## Modules and names

- **A singleton named after a QtQuick type gets shadowed.** Qt 6.12's `QtQuick.Color` hid crux's `Color`, and the whole shell went unthemed. Check `/usr/lib/qt6/qml/QtQuick/plugins.qmltypes` before naming one
- **A dynamically loaded file can't import a module nothing static references.** Add a bare `import qs.Modules.<Dir>` to `shell.qml`
- **Writing an undeclared property throws, reading one gives `undefined`.** Check before forwarding optional properties to a loaded item

## Repeaters and delegates

- **Keep live QObjects out of list-model rows.** A `WifiNetwork` or BlueZ `Device` in a row puts a wrapper in every delegate's `var` property, and NetworkManager or BlueZ churn can destroy the object while a delegate is still incubating, which segfaults quickshell. Store primitives and resolve the object on action (`NetworkModel.js`, `BluetoothModel.js`)
- **A call that rebuilds a `Repeater` destroys the delegate running the handler.** Capture what you need before the call
- **A refreshed JS-array model wipes delegate state.** Every reassignment rebuilds the rows, so the Wi-Fi panel's 1.5 s refresh closed an open ⋮ menu before Forget could be clicked, until 2026-12-16. Wrap the rows in a `ScriptModel` with `objectProp` set to a stable key
- **A `Repeater` removes delegates instantly,** so there's no exit animation. Use a `ListView` with a `remove` transition

## IPC

- **Two instances registering the same target means one silently loses.** It may only show after `Configuration Loaded`. Declare screen-agnostic targets once, outside `Variants`
- **`qs ipc call <target> show` runs the CLI's own `show`.** Don't name a function `show`

## Services

- **`PowerProfiles.hasPerformanceProfile` is false for about the first second.** Bind to it. Don't read it once at startup
- **Scroll Lock always reads "unknown".** `hyprctl devices -j` doesn't report it and this box has no scroll-lock LED in sysfs. Not a crux bug

## Text-input warning on every popup close

`qt.qpa.wayland.textinput: ... Trying to disable <surface> but 0x0 is focused` fires each time a layer surface drops `WlrKeyboardFocus.Exclusive`. It isn't crux: a 20-line config that only toggles keyboard focus reproduces it. Hyprland sends the text-input leave before the keyboard leave, so Qt's disable finds nothing focused. Crux launches with `--log-rules qt.qpa.wayland.textinput.warning=false` (in `exec.lua` and [`dev-loop.md`](../agents/skills/dev-loop.md)). `//@ pragma Env QT_LOGGING_RULES=...` does not work; quickshell's own log filter overrides it.

## Assigning an undeclared property throws, but only when it runs

Reading `root.foo` when `foo` was never declared gives `undefined` with no warning, so bindings that read it look fine and the boot log stays clean. Assigning `root.foo = true` throws `Cannot assign to non-existent property "foo"` and aborts the rest of the function. When a refactor moves a property out of a file, grep for every remaining `root.<name>` in it. This silently broke Wallhaven downloads from 2026-09-10 to 2026-10-17: `_downloadAndApply` threw on `root.downloading = true`, one line before it would have started curl.


## A reassigned array model resets the view

A `ListView` or `GridView` whose `model` is a JS array treats every reassignment as a brand-new model: it rebuilds every delegate and resets `contentY` and `currentIndex` to 0, even when the new array only appends to the old one. A list that grows while the user scrolls needs a `ListModel` that gets `append`ed to. The Wallhaven grid jumped back to the top on every page load until 2026-10-19.

## Two enabled `Escape` shortcuts cancel each other

When two enabled `Shortcut`s in one window share a sequence, Qt treats it as ambiguous and fires neither one. A surface layered inside an `NPanelWindow` that wants Escape for itself sets `escapeCloses: false` while it is open and enables its own `Shortcut`, as the wallpaper browser's preview does.

## `settings.json` on disk lags the live settings

`Settings` writes `settings.json` on a 300 ms debounce, so a script launched right after a settings change reads the previous values. Pass a hook script what it needs through its `Process` arguments or `environment` instead. `crux-sync-greeter` read the file and kept the SDDM greeter one wallpaper behind until 2026-10-31.

## An `Image` without `sourceSize` decodes at full size, even while hidden

An `Image` keeps its decoded bitmap at the file's own resolution unless `sourceSize` caps it, and it decodes whether or not it's visible. Every settings tab is built at boot and hidden, so the wallpaper library's thumbnail grid held the whole wallpaper folder in RAM at full size: about 680 MB for 32 wallpapers, around half of crux's memory, until 2026-11-09. Give thumbnails a `sourceSize` near their drawn size, and never let it bind to 0, which means uncapped (a hidden layout's width is 0).

## Chained `Canvas` arcs join with straight lines

Each `ctx.arc()` in one path is connected to the previous point by a line, so several circles filled as one path come out notched where those lines cross the shape. `WeatherIcon`'s cloud hid this at 24px and showed a dark wedge once the weather popup drew it at 2.4×. Give each circle its own `beginPath()`/`fill()`, or `moveTo` its start point first.

## Replacing a font file under a running shell scrambles its glyphs

Crux loads `Assets/Fonts/MaterialSymbolsRounded.ttf` once at boot. When the file changes on disk while crux runs (rebuilding it with `packaging/subset-symbols.py`, or a `git switch` between branches with different subsets), text already drawn keeps glyph indices from the old file and draws the wrong icons from the new one. Hot reload doesn't notice. Anything that redraws picks up the new file, so a `CcIconButton` showed the right icon only while hovered, because hover changes `FILL`. After the font changes, do a full restart ([`dev-loop.md`](../agents/skills/dev-loop.md)). Seen on 2026-11-28 after the network and device icons were added.

## Filled Material Symbols break under distance-field text

Some Material Symbols glyphs (`settings` is the clear case) build their filled form from overlapping contours. QtQuick's default `Text.QtRendering` draws text through distance fields, which punch dark holes and stray lines where those contours overlap, so the gear looked speckled at `FILL` 1. `NSymbol` uses `Text.NativeRendering`, which draws it cleanly. `Text.CurveRendering` still leaves faint seams.

## `DragHandler.activeTranslation` is zero by the time a drag ends

`activeTranslation` resets as soon as the handler goes inactive, so reading it in `onActiveChanged` on release gives `(0, 0)`. `DesktopCard` saved every card back where the drag started until 2026-11-28. Keep the last value from `onActiveTranslationChanged` while `active` is true, and use that on release.

## A handle's `DragHandler` measures from a handle that moves

`translation` and `activeTranslation` are relative to the handler's own item. When dragging resizes the card and the corner handle moves with it, the offset stays near zero and nothing resizes. `DesktopCard`'s resize handle measures from `centroid.scenePosition` instead, and switches the card's move handler off while the pointer is over the handle, so the two can't compete for the same drag.

## `FileView.setText` doesn't create a missing file

On a `FileView` whose file doesn't exist yet, `setText()` silently writes nothing: no file, no log line. The monitor layout page (since removed) lost its first saved layout this way on 2026-11-28. To create a file, write it through a `Process` (`printf "%s\n" "$2" > "$1.tmp" && mv "$1.tmp" "$1"`).

## A `WheelHandler` that declines a touchpad event doesn't hand it to its `Flickable`

`NSmoothWheel` used to set `event.accepted = false` on phased (touchpad) wheel events, expecting the `Flickable` to scroll them with its own kinetics. On Qt 6.12 under Hyprland the declined events never reach the `Flickable`: on shittop on 2026-11-30, a logging test got 782 touchpad events (`device.type` 4, `phase` 2) and `contentY` never moved, so no crux scroll view scrolled with a touchpad. The handler now moves `contentY` by `pixelDelta.y` itself. The compositor already sends decaying deltas after the fingers lift, so the momentum survives without Qt's.

## `layer.effect` adds items to the parent's `children`

An item with `layer.enabled` and a `layer.effect` puts a `QQuickShaderEffectSource` and the effect item into its parent's `children`, next to it. The count changes while the page loads: in `SettingsContent`, the first `onActiveTabChanged` saw 23 children and `Component.onCompleted` saw 29, so an index into `children` from one moment can point at a different item in another. `SettingsContent` matched each tab to its opening subtab by index until 2026-12-03 and threw `Cannot assign to non-existent property "subTab"` once the indexes moved. Hold references to the items instead of their indexes.
