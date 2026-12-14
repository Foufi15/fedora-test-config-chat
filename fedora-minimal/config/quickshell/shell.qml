import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
 id: root
 property string popup: ""
 property bool dark: true
 property color surface: dark ? "#25272c" : "#f0f0f2"
 property color ink: dark ? "#eeeeef" : "#22242a"
 property color hover: dark ? "#3b3e44" : "#dadce0"
 property var apps: []
 property string status: ""
 property string query: ""
 property var entries: []
 function run(args) { Quickshell.execDetached(args) }
 function toggle(name) { popup = popup === name ? "" : name; query = "" }
 function ws(n) { Hyprland.dispatch("workspace " + n); popup = "" }
 function search(q) { let a = DesktopEntries.applications.values; entries = a.filter(e => (e.name + " " + e.id).toLowerCase().includes(q.toLowerCase())).slice(0, 9) }
 onQueryChanged: search(query)
 onPopupChanged: if (popup === "launcher") search(query)
 IpcHandler {
  target: "desktop"
  function launcher(): void { root.toggle("launcher") }
  function overview(): void { root.toggle("overview") }
  function control(): void { root.toggle("control") }
 }
 SystemClock { id: clock; precision: SystemClock.Minutes }
 component Chip: Button {
  id: b
  property bool selected: false
  flat: true
  padding: 8
  contentItem: Text { text: b.text; color: root.ink; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
  background: Rectangle { radius: 7; color: b.hovered || b.selected ? root.hover : "transparent" }
 }
 Variants {
  model: Quickshell.screens
  PanelWindow {
   required property var modelData
   screen: modelData
   anchors { top: true; left: true; right: true }
   implicitHeight: 28
   color: root.dark ? "#181a1d" : "#e8e9eb"
   Row {
    anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 2
    Chip { text: "◈  Fedora"; onClicked: root.toggle("overview") }
    Repeater { model: 9; Chip { required property int index; text: String(index+1); selected: Hyprland.focusedWorkspace?.id === index+1; onClicked: root.ws(index+1) } }
   }
   Text { anchors.centerIn: parent; text: Hyprland.focusedWorkspace?.name ?? ""; color: root.ink; font.pixelSize: 12; width: parent.width * 0.26; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
   Row {
    anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
    Chip { text: "⌕"; onClicked: root.toggle("launcher") }
    Chip { text: "Controls"; onClicked: root.toggle("control") }
    Chip { text: Qt.formatDateTime(clock.date, "ddd HH:mm"); onClicked: root.toggle("control") }
   }
  }
 }
 PanelWindow {
  anchors { bottom: true }
  implicitWidth: 330; implicitHeight: dockHover.hovered ? 66 : 5
  exclusiveZone: 0
  color: "transparent"
  HoverHandler { id: dockHover }
  Rectangle {
   anchors.fill: parent; anchors.margins: dockHover.hovered ? 4 : 0; radius: 15; color: root.surface; border.color: root.hover
   Row { anchors.centerIn: parent; spacing: 3; visible: dockHover.hovered
    Chip { text: "Files"; onClicked: root.run(["nautilus"]) }
    Chip { text: "Web"; onClicked: root.run(["xdg-open", "https://www.google.com"]) }
    Chip { text: "Terminal"; onClicked: root.run([Quickshell.env("HOME")+"/.local/share/fedora-minimal/bin/action", "terminal"]) }
    Chip { text: "Apps"; onClicked: root.toggle("launcher") }
    Chip { text: "▦"; onClicked: root.toggle("overview") }
   }
  }
 }
 FloatingWindow {
  visible: root.popup === "launcher"
  title: "Spotlight"; implicitWidth: 490; implicitHeight: 460; color: root.surface
  onVisibleChanged: if (visible) input.forceActiveFocus()
  ColumnLayout {
   anchors.fill: parent; anchors.margins: 16; spacing: 7
   TextField { id: input; Layout.fillWidth: true; placeholderText: "Search applications…"; text: root.query; color: root.ink; onTextEdited: root.query = text; Keys.onEscapePressed: root.popup = ""; Keys.onReturnPressed: { if (root.entries.length) { root.entries[0].execute(); root.popup = "" } } }
   ListView {
    Layout.fillWidth: true; Layout.fillHeight: true; clip: true; model: root.entries
    delegate: ItemDelegate { required property var modelData; width: ListView.view.width; height: 40; contentItem: Text { text: modelData.name; color: root.ink; verticalAlignment: Text.AlignVCenter } onClicked: { modelData.execute(); root.popup = "" } }
   }
  }
 }
 FloatingWindow {
  visible: root.popup === "overview"; title: "Workspaces"; implicitWidth: 650; implicitHeight: 370; color: root.surface
  GridLayout {
   anchors.fill: parent; anchors.margins: 16; columns: 3
   Repeater {
    model: 9
    Chip { required property int index; Layout.fillWidth: true; Layout.fillHeight: true; text: "Workspace " + (index+1); selected: Hyprland.focusedWorkspace?.id === index+1; onClicked: root.ws(index+1) }
   }
  }
 }
 FloatingWindow {
  visible: root.popup === "control"; title: "Control Center"; implicitWidth: 330; implicitHeight: 355; color: root.surface
  ColumnLayout {
   anchors.fill: parent; anchors.margins: 16
   Text { text: "Control Center"; color: root.ink; font.pixelSize: 20 }
   RowLayout {
    Chip { text: "Wi-Fi"; onClicked: root.run(["kitty", "nmtui"]) }
    Chip { text: "Bluetooth"; onClicked: root.run(["blueman-manager"]) }
    Chip { text: root.dark ? "Light" : "Dark"; onClicked: root.dark = !root.dark }
   }
   Text { text: "Volume"; color: root.ink }
   RowLayout { Chip { text: "−"; onClicked: root.run(["wpctl","set-volume","@DEFAULT_AUDIO_SINK@","5%-"]) } Chip { text: "Mute"; onClicked: root.run(["wpctl","set-mute","@DEFAULT_AUDIO_SINK@","toggle"]) } Chip { text: "+"; onClicked: root.run(["wpctl","set-volume","-l","1","@DEFAULT_AUDIO_SINK@","5%+"]) } Chip { text: "Mixer"; onClicked: root.run(["pavucontrol"]) } }
   Text { text: "Brightness"; color: root.ink }
   RowLayout { Chip { text: "−"; onClicked: root.run(["brightnessctl","set","5%-"]) } Chip { text: "+"; onClicked: root.run(["brightnessctl","set","+5%"]) } }
   Chip { text: "Lock screen"; onClicked: { root.popup = ""; root.run(["hyprlock"]) } }
   Chip { text: "Close"; onClicked: root.popup = "" }
  }
 }
}
