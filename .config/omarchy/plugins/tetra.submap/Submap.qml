import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.Ui
import qs.Commons
import qs.Commons as Commons

BarWidget {
  id: root
  moduleName: "tetra.submap"

  // Empty in the default keymap, which keeps the widget hidden.
  property string submap: ""

  // Hyprland raises `submap>>name` on every mode change, with an empty name
  // when it resets to the default keymap.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event || !event.name) return
      if (event.name === "submap") root.submap = String(event.data || "")
      // A reload drops any active submap without raising the event.
      else if (event.name === "configreloaded") queryProc.running = true
    }
  }

  // Pick up a mode that was already active when the shell (re)started.
  Component.onCompleted: queryProc.running = true

  Process {
    id: queryProc
    command: ["hyprctl", "submap"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var name = String(text || "").trim()
        root.submap = name === "default" ? "" : name
      }
    }
  }

  visible: submap !== ""
  implicitWidth: vertical ? barSize : label.implicitWidth + 12
  implicitHeight: vertical ? label.implicitHeight + 12 : barSize

  Rectangle {
    anchors.fill: parent
    anchors.margins: 3
    radius: Style.cornerRadius
    color: Commons.Color.accent

    Text {
      id: label
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: root.submap.toUpperCase()
      color: root.bar ? root.bar.background : Commons.Color.background
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
    }
  }
}
