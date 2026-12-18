import QtQuick
import QtQuick.Layouts
import qs.Commons

// Drag editor for one Control Center id list (Settings.data.controlCenter[key]).
DragTiles {
  id: root

  // "toggles" or "shortcuts".
  property string key: ""
  // A CcToggleRegistry or CcShortcutRegistry: needs `ids`, `labelFor(id)` and `symbolFor(id)`.
  property var registry: null

  readonly property var list: Array.from(Settings.data.controlCenter[root.key] || [])

  Layout.fillWidth: true
  items: root.list.map(id => ({
                                "label": root.registry.labelFor(id),
                                "symbol": root.registry.symbolFor(id)
                              }))
  addModel: root.registry.ids.filter(id => root.list.indexOf(id) === -1).map(id => ({
                                                                                      "key": id,
                                                                                      "label": root.registry.labelFor(id)
                                                                                    }))
  onAdded: id => Settings.addCcItem(root.key, id)
  onRemoved: index => Settings.removeCcItem(root.key, index)
  onMoved: (from, target, to) => Settings.moveCcItem(root.key, from, to)
}
