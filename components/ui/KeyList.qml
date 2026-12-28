import QtQuick
import qs.config

ListView {
	id: root
	
	property int maxVisible: 8
	property string emptyText: ""

  clip: true
  keyNavigationWraps: false
  boundsBehavior: Flickable.StopAtBounds

  spacing: Config.layout.spacingSmall
  implicitHeight: {
    if (count === 0) {
      return emptyText.length > 0 ? Config.layout.rowHeight : 0;
    } else {
      const rows = Math.min(count, maxVisible);
      return rows * Config.layout.rowHeight + (rows - 1) * spacing;
    }
  }

  highlightFollowsCurrentItem: true
  highlightResizeDuration: 0
  highlightMoveDuration: 0
  highlight: Rectangle {
    radius: Config.layout.radiusInner
    color: Colors.selection
  }

  signal activated(index: int)

  Text {
    text: root.emptyText
    visible: root.count === 0 && root.emptyText.length > 0
    color: Colors.textMuted
    font.family: Fonts.text
    font.pixelSize: Fonts.textSize
    anchors.centerIn: parent
  }

  Keys.onPressed: function(event) {
    switch (event.key) {
    	case Qt.Key_Tab:
    	case Qt.Key_Down:
      case Qt.Key_J:
        event.accepted = true
        root.incrementCurrentIndex()
        break
      case Qt.Key_Backtab:
      case Qt.Key_Up:
      case Qt.Key_K:
        event.accepted = true
        root.decrementCurrentIndex()
        break
      case Qt.Key_Return:
      case Qt.Key_Enter:
        event.accepted = true
        if (root.count > 0) root.activated(root.currentIndex);
      
    }
  }
}
