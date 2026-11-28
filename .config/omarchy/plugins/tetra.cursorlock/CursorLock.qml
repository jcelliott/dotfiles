import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui
import qs.Commons
import qs.Commons as Commons

BarWidget {
  id: root
  moduleName: "tetra.cursorlock"

  // The patched Deskflow server writes 1 or 0 here whenever the lock-to-screen
  // state changes (Hyper+P), and removes the file when it exits.
  property bool locked: false

  FileView {
    id: stateFile
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/deskflow-cursor-locked"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.locked = String(text()).trim() === "1"
    onLoadFailed: root.locked = false
  }

  visible: locked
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
      text: "CURSOR LOCKED"
      color: root.bar ? root.bar.background : Commons.Color.background
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
    }
  }
}
