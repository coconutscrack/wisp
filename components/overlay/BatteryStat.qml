import Quickshell
import QtQuick
import qs.config
import Quickshell.Services.UPower

Column {
  required property string statName
  required property string statVal
  Text {
    text: statName
    color: Colors.textMuted
    font.family: Fonts.text
    font.pixelSize: 14
  }
  Text {
    text: statVal
    color: Colors.text
    font.family: Fonts.text
    font.pixelSize: 17
  }
}
