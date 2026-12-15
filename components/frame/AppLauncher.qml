import QtQuick
import Quickshell
import QtQuick.Effects
import qs.config
import qs.services
import "../../utils/fuzzysort.mjs" as Fuzzysort

Column {
	id: root
	padding: Config.wifiCard.entryHeight / 2
  width: 400
  height: 200

  Component.onCompleted: {
    searchBar.forceActiveFocus()
  }
  Connections {
		target: AppLauncherStatus
		function onOpenChanged() {
			searchBar.clear()
		}
	}

	Rectangle {
    color: Colors.surface
    border.color: Colors.border
    radius: Config.frame.panelRadius - root.padding
		height: Config.wifiCard.entryHeight
		width: root.width - root.padding * 2
    Text {
      id: icon
			text: ""
      x: root.padding
      width: font.pixelSize
      color: Colors.textMuted
      font.family: Fonts.icon
      font.pixelSize: Fonts.textIconSize
      verticalAlignment: Text.AlignVCenter
      horizontalAlignment: Text.AlignHCenter
      anchors.verticalCenter: parent.verticalCenter
    }
	  TextInput {
		  id: searchBar

		  anchors {
		  	left: icon.right
		  	right: parent.right
		  	bottom: parent.bottom
		  	top: parent.top
		  	leftMargin: 10
		  	rightMargin: 10
	  	}
		  verticalAlignment: Text.AlignVCenter

		  echoMode: TextInput.Normal

		  color: Colors.text
		  font.family: Fonts.text
		  font.pixelSize: Fonts.textSize

		  onTextChanged: listView.currentIndex = 0

		  Keys.onReturnPressed: {
			  event.accepted = true
			  listView.currentItem.modelData.execute();
		  }
		  Keys.onEscapePressed: function(event) {
	  		event.accepted = true
  		  AppLauncherStatus.open = false;
		  }
	  	Keys.onTabPressed: function(event) {
	  		event.accepted = true
		  	listView.incrementCurrentIndex()
		  }
	  }
  }

	ListView {
	  id: listView
	  height: Config.batteryCard.entryHeight * Math.min(8, listView.count);
	  width: root.width - root.padding * 2
	  clip: true

	  model: ScriptModel {
	    id: sModel
	    values: {
	      const apps = [... DesktopEntries.applications.values].filter((app) => !app.noDisplay)
	      const query = searchBar.text.trim()
	      if (!query) return apps.sort((a, b) => a.name.localeCompare(b.name));
		  return Fuzzysort.default.go(query, apps, {
		    keys: [
		      "name",
		      "genericName",
		      app => (app.keywords ?? []).join(" ")
		    ],
		    threshold: 0.2
		  }).map(r => r.obj)	    }
	  }

		delegate: Rectangle {
			id: row
			required property var modelData

			height: Config.batteryCard.entryHeight
			width: listView.width
			Text {
				text: modelData.name
				color: Colors.text
			}
		}
	  
  }
}
