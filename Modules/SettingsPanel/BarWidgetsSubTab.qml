import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets
import qs.Modules.Bar.Extras
import qs.Modules.SettingsPanel.Controls
import qs.Services

// Add, remove, reorder and set up bar widgets per section; long-press dragging on the bar does the moving live.
NScrollView {
  id: root
  property string screenName: ""
  contentHeight: col.implicitHeight

  signal navigate(string tab, string page)

  readonly property var barWidgets: Settings.isLoaded ? Settings.getBarWidgetsForScreen(screenName) : ({
                                                                                                          "left": [],
                                                                                                          "center": [],
                                                                                                          "right": []
                                                                                                        })
  readonly property bool barVertical: ["left", "right"].indexOf(Settings.getBarPositionForScreen(screenName)) !== -1
  readonly property var sections: [
    {
      "id": "left",
      "title": root.barVertical ? "Top" : "Left"
    },
    {
      "id": "center",
      "title": "Center"
    },
    {
      "id": "right",
      "title": root.barVertical ? "Bottom" : "Right"
    }
  ]

  // Widgets whose settings are shared with the rest of crux: the cog opens that page.
  readonly property var pages: ({
      "Bluetooth": ["devices", "bluetooth"],
      "Brightness": ["soundDisplay", "brightness"],
      "Clipboard": ["launcher", ""],
      "Clock": ["advanced", "region"],
      "ControlCenter": ["controlCenter", ""],
      "KeyboardLayout": ["devices", "keyboard"],
      "Launcher": ["launcher", ""],
      "LockKeys": ["devices", "keyboard"],
      "Media": ["soundDisplay", "media"],
      "Network": ["devices", "wifi"],
      "NightLight": ["soundDisplay", "nightLight"],
      "NotificationHistory": ["notifications", ""],
      "PowerButton": ["lockPower", "powerMenu"],
      "Sound": ["soundDisplay", "volume"],
      "SystemMonitor": ["advanced", "stats"],
      "Updates": ["advanced", "updates"],
      "VPN": ["devices", "vpn"],
      "Wallpaper": ["look", "library"],
      "Wifi": ["devices", "wifi"]
    })
  // Widgets with options of their own, edited under the section.
  readonly property var ownOptions: ["CustomButton", "Spacer", "Tray"]

  function pageFor(id: string): var {
    return root.pages[id] || (Plugins.has(id, "settings") ? ["plugins", "plugin:" + id] : null);
  }

  // "NotificationHistory" -> "Notification History"; acronyms like VPN stay whole.
  function displayName(id: string): string {
    return Plugins.ids.indexOf(id) !== -1 ? Plugins.labelFor(id) : id.replace(/([a-z])([A-Z])/g, "$1 $2");
  }

  readonly property var addModel: BarWidgetRegistry.ids.concat(Plugins.ids).map(id => ({
                                                                                         "key": id,
                                                                                         "label": root.displayName(id)
                                                                                       }))

  DragTiles.Group {
    id: dragGroup
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    NText {
      text: "Drag widgets to reorder them or move them to another section."
      color: Colors.hintText
      size: NText.Size.Body
      Layout.fillWidth: true
      Layout.bottomMargin: -Tokens.spaceLg
    }

    Repeater {
      model: root.sections

      delegate: SettingsSection {
        id: sectionBlock
        required property var modelData
        readonly property string sectionId: modelData.id
        readonly property var widgets: root.barWidgets[sectionId] || []
        title: modelData.title
        z: tiles.dragging ? 1 : 0

        DragTiles {
          id: tiles
          readonly property string sectionId: sectionBlock.sectionId
          Layout.fillWidth: true
          group: dragGroup
          addText: "Add widget"
          addModel: root.addModel
          items: sectionBlock.widgets.map(w => ({
                                                  "label": root.displayName(w.id || ""),
                                                  "options": root.pageFor(w.id || "") !== null || root.ownOptions.indexOf(w.id) !== -1
                                                }))
          onAdded: key => Settings.addBarWidget(root.screenName, sectionId, key)
          onRemoved: index => {
            openIndex = -1;
            Settings.removeBarWidget(root.screenName, sectionId, index);
          }
          onMoved: (from, target, to) => {
            openIndex = -1;
            target.openIndex = -1;
            Settings.moveBarWidget(root.screenName, sectionId, from, target.sectionId, to);
          }
          onOptionsRequested: index => {
            const page = root.pageFor(sectionBlock.widgets[index].id);
            if (page)
              root.navigate(page[0], page[1]);
            else
              openIndex = openIndex === index ? -1 : index;
          }
        }

        BarWidgetOptions {
          readonly property var entry: sectionBlock.widgets[tiles.openIndex]
          visible: entry !== undefined
          widget: entry || ({})
          onChanged: patch => Settings.updateBarWidget(root.screenName, sectionBlock.sectionId, tiles.openIndex, patch)
        }
      }
    }
  }
}
