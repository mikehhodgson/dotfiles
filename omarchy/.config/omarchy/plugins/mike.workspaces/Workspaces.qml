import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  function specialWorkspaceVisible(name) {
    return Hyprland.monitors.values.some(function(monitor) {
      return monitor.lastIpcObject?.specialWorkspace?.name === name
    })
  }

  function workspaceByKey(key) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (workspaceKey(values[i]) === key) return values[i]
    }

    return null
  }

  function workspaceKeys() {
    var ids = [1, 2, 3, 4, 5]
    var specials = []
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var key = workspaceKey(values[i])
      if (typeof key === "string") {
        if (specials.indexOf(key) === -1) specials.push(key)
      } else if (key > 0 && key <= 10 && ids.indexOf(key) === -1) {
        ids.push(key)
      }
    }

    ids.sort(function(left, right) { return left - right })
    return ids.concat(specials.sort())
  }

  function workspaceKey(workspace) {
    return workspace.name.indexOf("special:") === 0 ? workspace.name : workspace.id
  }

  function focusWorkspace(key) {
    if (!root.bar) return
    if (typeof key === "string") {
      var name = key.replace(/^special:/, "")
      root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.workspace.toggle_special(" + JSON.stringify(name) + ")"))
      return
    }
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + key + "\" })"))
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : workspaceRepeater.count
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      id: workspaceRepeater
      model: root.workspaceKeys()

      WidgetButton {
        required property var modelData

        readonly property var workspace: root.workspaceByKey(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool focused: workspace !== null && workspace.focused

        bar: root.bar
        text: {
          if (typeof modelData === "string") return modelData === "special:qconsole" ? "QC" : "SP"
          return modelData === 10 ? "0" : String(modelData)
        }
        active: modelData === "special:qconsole" || modelData === "special:scratchpad"
          ? root.specialWorkspaceVisible(modelData) : focused
        activeColor: "#E4002B"
        opacity: occupied || active ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Style.space(typeof modelData === "string" ? 25 : 20)
        fixedHeight: root.barSize
        onPressed: function() { root.focusWorkspace(modelData) }
      }
    }
  }
}
