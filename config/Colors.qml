pragma Singleton

import Quickshell
import QtQuick
import qs.services

Singleton {
  readonly property var palette: Theme.current.palette

  readonly property color background:    palette.background
  readonly property color surface:       palette.surface
  readonly property color surfaceHover:  palette.surfaceHover
  readonly property color selection:     palette.selection
  readonly property color border:        palette.border
  readonly property color borderFocused: palette.borderFocused
  readonly property color text:          palette.text
  readonly property color textMuted:     palette.textMuted
  readonly property color accent:        palette.accent
  readonly property color success:       palette.success
  readonly property color warning:       palette.warning
  readonly property color critical:      palette.critical
  readonly property color shadow:        palette.shadow
  readonly property real  alpha:         palette.alpha
  readonly property real  overlayAlpha:  palette.overlayAlpha
}
