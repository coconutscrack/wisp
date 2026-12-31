import QtQuick

QtObject {
  property real width: 340
  property int  timeoutLow: 3000
  property int  timeoutNormal: 5000
  property int  peekCount: 2
  property real peekInset: 7
  property real peekOffset: 5
  property real imageSize: 40
  property int  summaryMaxLines: 2
  property int  bodyMaxLines: 3
  property real headerLetterSpacing: 0.6
  property real criticalHeaderAlpha: 0.14
  property real criticalBadgeAlpha: 0.2
  property real criticalDividerAlpha: 0.35
  property real alertsMaxHeight: 380
}
