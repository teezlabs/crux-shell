# Settings

Read this before adding a setting or touching the settings panel.

## Storage

- `Commons/Settings.qml` is crux's own lean JSON store, backed by `~/.config/crux/settings.json`. It's not a copy of noctalia's
- The schema is split by domain: `Commons/SettingsSchema/<Domain>Settings.qml`. Add a setting to the matching domain file, or create a new one
- `Commons/` must never import `Modules/` or `Widgets/`. Settings once collected six such imports by accident
- **Write sub-properties, not whole objects.** `data.bar.widgets = widgets` silently doesn't persist. Assign `data.bar.widgets[section] = list` instead

## Panel pages

- `Modules/SettingsPanel/SettingsWindow.qml` holds the `tabs` array: groups of `{id, label, section, icon, pages}`, in sidebar order. The sidebar leaves a gap wherever `section` changes. A page is `{id, label}`, plus a `title` when the label alone is unclear above the content ("Monitors" → "Bar monitors"). A group with no `pages` is a page itself
- The open group expands in the sidebar. Don't add tab bars inside a page
- Group by what the user is trying to change, not by which service or file implements it. A new feature becomes a page in the group it belongs to; the list of groups stays short
- A new page is one entry there plus a component in `SettingsContent.qml`, shown with `visible: panel.path === "<group>/<page>"`. Group `icon` is a symbolic icon name that resolves through pixora-dark → breeze-dark (not Adwaita)
- `openTab` callers and `SettingsSearchIndex.qml` use ids, not labels (`subTab` in the index is the page id). Moving a setting means updating its search entry too
- `tabAliases` in `SettingsWindow.qml` maps ids that used to be groups to their page. Renaming or merging a group means adding its old id there
- A plugin's page comes from its `SettingsPage.qml`, at `plugins/plugin:<id>`. It's the one kind of page built only while open
- Every page is built eagerly, so a clean boot log covers every page's bindings, not just the one on screen
- Add a page once a feature has a real setting rather than a hardcoded constant

## Look

- The panel matches the bar: one `Colors.barSurface` surface with one outline. No cards or outlines inside it
- Use the `Flat*` controls from `Controls/` (`FlatToggle`, `FlatButton`, `FlatTextInput`, `FlatSlider`, `FlatComboBox`), and `Colors.flatFill`, `flatHover` and `flatActive` for anything custom. The open page in the sidebar is a filled cell, like the bar's focused workspace. An outline means keyboard focus, or a shape the user is editing
- Ordered lists use `Controls/DragTiles.qml`, never up/down buttons. Grids that share a `DragTiles.Group` take each other's tiles
- Text has three sizes: `BodyLg` for names and values, `Body` for descriptions (in `Colors.hintText`, not `labelText`), `Caption` for small labels. `SettingRow` uses the size to tell a trailing description from a readout
- Accent color marks the open page, section titles and what's on
- Skip a section title that repeats the page title. Write a description only when the label isn't enough, in words someone who hasn't read the code would use

## Row layout

Use `Controls/SettingRow.qml`. The title (and description) sit on the left, the controls on the right, and every row after the first in a section gets a divider above it.

- Give a description with `description: "..."`, or as a trailing `NText` with `size: NText.Size.Caption`, which the row moves under the title. A trailing `BodySm` `NText` is a readout and stays beside its control
- A control with `Layout.fillWidth: true` (a text field) makes the control side share the row with the title. Layouts default `fillWidth` to true, so a `RowLayout` control such as `NValueSlider` doesn't count
- Fixed-width `Layout` children next to a `fillWidth` sibling need `Layout.minimumWidth` and `Layout.maximumWidth` as well; `preferredWidth` alone gets ignored

Every page is a `Flickable`. A new slider's drag `MouseArea` needs `preventStealing: true`, as in `Widgets/NSlider.qml`, or the tab scrolls instead of the slider moving.
