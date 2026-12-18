import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Look tab: wallpaper, colors, fonts and window corners.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "library"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "library",
        "label": "Wallpaper"
      },
      {
        "id": "theme",
        "label": "Wallpaper colors"
      },
      {
        "id": "presets",
        "label": "Color presets"
      },
      {
        "id": "interface",
        "label": "Fonts & corners"
      },
      {
        "id": "transition",
        "label": "Transition"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  WallpaperLibrarySubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "library"
  }

  WallpaperThemeSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "theme"
  }

  AppearanceColorsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "presets"
  }

  AppearanceGeneralSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "interface"
  }

  WallpaperTransitionSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "transition"
  }
}
