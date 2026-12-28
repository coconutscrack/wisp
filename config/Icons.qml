pragma Singleton

import Quickshell

Singleton {
  // Volume
  readonly property string volumeMute: "\ue1ac" // volume-x
  readonly property string volumeOff:  "\ue1a9" // volume
  readonly property string volumeLow:  "\ue1aa" // volume-1
  readonly property string volumeHigh: "\ue1ab" // volume-2

  // Brightness
  readonly property string sunDim:    "\ue299" // sun-dim
  readonly property string sunMedium: "\ue2b1" // sun-medium
  readonly property string sun:       "\ue178" // sun

  // Connectivity & hardware
  readonly property string wifi:            "\ue1ae" // wifi
  readonly property string wifiOff:         "\ue1af" // wifi-off
  readonly property string bluetooth:       "\ue05c" // bluetooth
  readonly property string bluetoothOff:    "\ue1b9" // bluetooth-off
  readonly property string battery:         "\ue053" // battery
  readonly property string batteryLow:      "\ue056" // battery-low
  readonly property string batteryMedium:   "\ue057" // battery-medium
  readonly property string batteryFull:     "\ue055" // battery-full
  readonly property string batteryCharging: "\ue054" // battery-charging

  // Shell & widgets
  readonly property string power:     "\ue140" // power
  readonly property string palette:   "\ue1dd" // palette
  readonly property string image:     "\ue0f6" // image
  readonly property string todo:      "\ue4c3" // list-todo
  readonly property string bell:      "\ue059" // bell
  readonly property string bellOff:   "\ue05a" // bell-off
  readonly property string music:     "\ue122" // music
  readonly property string cpu:       "\ue0a9" // cpu

  // UI controls & media
  readonly property string search:      "\ue151" // search
  readonly property string lock:        "\ue10b" // lock
  readonly property string check:       "\ue06c" // check
  readonly property string close:       "\ue1b2" // x
  readonly property string play:        "\ue13c" // play
  readonly property string pause:       "\ue12e" // pause
  readonly property string skipForward: "\ue160" // skip-forward
  readonly property string skipBack:    "\ue15f" // skip-back
}
