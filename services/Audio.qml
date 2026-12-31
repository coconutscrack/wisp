pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick
import Quickshell.Services.Pipewire
import qs.config

Singleton {
  signal volumeKeyPressed()
  GlobalShortcut {
    name: "raise-volume"
    onPressed: {
      volumeKeyPressed()
    }
  }
  GlobalShortcut {
    name: "lower-volume"
    onPressed: {
      volumeKeyPressed()
    }
  }
  GlobalShortcut {
    name: "mute"
    onPressed: {
      volumeKeyPressed()
    }
  }

  PwObjectTracker {
    objects: [ Pipewire.defaultAudioSink ]
  }

  readonly property real volume: {
    if (Pipewire.defaultAudioSink == null) return 0
    Pipewire.defaultAudioSink.audio.volume
  }

  function setVolume(volume) {
    if (Pipewire.defaultAudioSink == null) return
    Pipewire.defaultAudioSink.audio.volume = volume
  }

  readonly property bool muted: {
    if (Pipewire.defaultAudioSink == null) return false
    Pipewire.defaultAudioSink.audio.muted
  }

  readonly property string icon: {
    if (muted) return Icons.volumeMute
    if (volume === 0) return Icons.volumeOff
    return volume < 0.5 ? Icons.volumeLow : Icons.volumeHigh
  }

  function toggleMuted() {
    if (Pipewire.defaultAudioSink == null) return
    Pipewire.defaultAudioSink.audio.muted = !muted
  }
}
