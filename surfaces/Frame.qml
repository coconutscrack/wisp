import QtQuick
import Quickshell
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell.Wayland
import qs.config
import qs.components.frame
import qs.services

PanelWindow {
  id: root

  readonly property bool hasOpenPanel: topPanel.open || bottomPanel.open || leftPanel.open || rightPanel.open

  anchors {
    top: true
    bottom : true
    left: true
    right: true
  }

  mask: Region {
    Region {
      item: rightPanel
    }
    Region {
      item: leftPanel
    }
  }

  WlrLayershell.namespace: "qs"
  WlrLayershell.keyboardFocus: AppLauncherStatus.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  color: "transparent"
  exclusionMode: ExclusionMode.Ignore

  Shape {
    preferredRendererType: Shape.CurveRenderer
    layer.enabled: true
    layer.effect: MultiEffect {
      autoPaddingEnabled: false
      blurMax: 16
      shadowColor: Colors.shadow
      shadowEnabled: false
      shadowBlur: 1.0
    }

    anchors.fill: parent

    FrameInnerEdge {
      outerWidth: root.width
      outerHeight: root.height

      topPanel: topPanel
      bottomPanel: bottomPanel
      leftPanel: leftPanel
      rightPanel: rightPanel
      
      fillColor: Qt.alpha(Colors.background, Colors.alpha)

      PathRectangle {
        width: root.width
        height: root.height
      }
    }
  }

  FramePanel {
    id: topPanel

    direction: "top"
    openWidth: topLoader.width
    openHeight: topLoader.height
    openByChange: AppLauncherStatus.open

    property Component desiredComp: {
      if (AppLauncherStatus.open) {
        return launcherComp;
      } else if (OverlayStatus.open) {
         return clockComp;
      } else {
        return null;
      }
    }
    property Component activeComp: null
    onDesiredCompChanged: { if (desiredComp) activeComp = desiredComp; }
        
    Item {
      opacity: topPanel.open ? 1 : 0
      scale: topPanel.open ? 1 : 0
      anchors.centerIn: parent
      Loader {
        id: topLoader
        anchors.centerIn: parent
        sourceComponent: topPanel.activeComp
        onLoaded: anim.start()

        ParallelAnimation {
          id: anim
          NumberAnimation {
            target: topLoader
            property: "scale"
            from: 0
            to: 1
            easing.type: Config.anims.cardStateCurve
            duration: Config.anims.cardStateDuration
          }
          NumberAnimation {
            target: topLoader
            property: "opacity"
            from: 0
            to: 1
            easing.type: Config.anims.cardStateCurve
            duration: Config.anims.cardStateDuration
          }
        }
      }
    }
    Component {
      id: clockComp
      Clock {
        opacity: topPanel.openByOverlay ? 1 : 0
        scale: topPanel.openByOverlay ? 1 : 0
      }
    }
    Component {
      id: launcherComp
      AppLauncher {
      }
    }
  }

  FramePanel {
    id: bottomPanel

    direction: "bottom"
    openHeight: Config.workspaces.slotHeight
    openWidth: Config.workspaces.slotWidth * Config.workspaces.visibleSlots

    Connections {
      target: FocusedWorkspace
      function onWsIdChanged() { 
        bottomPanel.openByChange = true
        closeBottomPanelTimer.restart()
      }
    }

    Timer {
      id: closeBottomPanelTimer
      interval: Config.frame.panelPopOutDuration
      running: false
      repeat: false
      onTriggered: bottomPanel.openByChange = false
    }

    WorkspaceRow {
      anchors { top: bottomPanel.top; bottom: bottomPanel.bottom}
      anchors.horizontalCenter: bottomPanel.horizontalCenter
      width: bottomPanel.contentWidth

      opacity: bottomPanel.open ? 1 : 0
      scale: bottomPanel.open ? 1 : 0

      Behavior on cellOffset {
        SequentialAnimation {
          PauseAnimation { duration: Config.anims.framePanelDuration * (1 - (bottomPanel.contentHeight) / Config.workspaces.slotHeight) }
          NumberAnimation { 
            easing.type: Config.anims.workspaceIndicatorCurve
            duration: Config.anims.workspaceIndicatorDuration
          }
        }
      }
    }
  }

  FramePanel {
    id: leftPanel

    direction: "left"
    openWidth: brightness.width
    openHeight: brightness.height

    Connections {
      target: Backlight
      function onBrightnessKeyPressed() { 
        leftPanel.openByChange = true
        closeLeftPanelTimer.restart()
      }
    }

    onHoveredChanged: {
      if (!hovered) {
        closeLeftPanelTimer.restart()
      }
    }

    Timer {
      id: closeLeftPanelTimer
      interval: Config.frame.panelPopOutDuration
      running: false
      repeat: false
      onTriggered: { 
        if (brightness.sliderPressed || leftPanel.hovered) {
          restart()
        } else {
          leftPanel.openByChange = false
        }
      }
    }

    Brightness {
      id: brightness
      anchors.verticalCenter: leftPanel.verticalCenter
      anchors.horizontalCenter: leftPanel.horizontalCenter
      opacity: leftPanel.open ? 1 : 0
      scale: leftPanel.open ? 1 : 0

      onSliderPressedChanged: {
        if (!sliderPressed) {
          closeLeftPanelTimer.restart()
        }
      }
    }
  }

  FramePanel {
    id: rightPanel

    direction: "right"
    openWidth: volume.width
    openHeight: volume.height

    Connections {
      target: Audio
      function onVolumeKeyPressed() { 
        rightPanel.openByChange = true
        closeRightPanelTimer.restart()
      }
    }

    onHoveredChanged: {
      if (!hovered) {
        closeRightPanelTimer.restart()
      }
    }

    Timer {
      id: closeRightPanelTimer
      interval: Config.frame.panelPopOutDuration
      running: false
      repeat: false
      onTriggered: { 
        if (volume.sliderPressed || rightPanel.hovered) {
          restart()
        } else {
          rightPanel.openByChange = false
        }
      }
    }

    Volume {
      id: volume
      anchors.verticalCenter: rightPanel.verticalCenter
      anchors.horizontalCenter: rightPanel.horizontalCenter
      opacity: rightPanel.open ? 1 : 0
      scale: rightPanel.open ? 1 : 0

      onSliderPressedChanged: {
        if (!sliderPressed) {
          closeRightPanelTimer.restart()
        }
      }
    }
  }
}
