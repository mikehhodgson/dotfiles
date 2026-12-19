import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui

BarIndicator {
  id: root

  property bool stayAwake: false

  active: stayAwake
  activeText: "󰅶"
  inactiveText: "󰅶"
  activeTooltipText: "Allow Idle Lock & Screensaver"
  inactiveTooltipText: "Stay Awake"

  function refresh() {
    if (!statusProc.running) statusProc.running = true
  }

  Component.onCompleted: refresh()

  FileView {
    id: stateWatcher
    path: Quickshell.env("HOME") + "/.local/state/omarchy/indicators"
    watchChanges: true
    printErrors: false
    onFileChanged: root.refresh()
  }

  Process {
    id: statusProc
    command: ["omarchy-toggle-idle", "status"]
    stdout: StdioCollector {
      onStreamFinished: root.stayAwake = root.extractData(text).enabled === true
    }
    onExited: stateWatcher.reload()
  }

  Process {
    id: toggleProc
    command: ["omarchy-toggle-idle", "toggle"]
    onExited: root.refresh()
  }

  onPressed: function() { if (!toggleProc.running) toggleProc.running = true }
}
