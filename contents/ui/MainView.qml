/*****************************************************************************
 *   Copyright (C) 2022 by Friedrich Schriewer <friedrich.schriewer@gmx.net> *
 *                                                                           *
 *   This program is free software; you can redistribute it and/or modify    *
 *   it under the terms of the GNU General Public License as published by    *
 *   the Free Software Foundation; either version 2 of the License, or       *
 *   (at your option) any later version.                                     *
 *                                                                           *
 *   This program is distributed in the hope that it will be useful,         *
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of          *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the           *
 *   GNU General Public License for more details.                            *
 *                                                                           *
 *   You should have received a copy of the GNU General Public License       *
 *   along with this program; if not, write to the                           *
 *   Free Software Foundation, Inc.,                                         *
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA .          *
 ****************************************************************************/
import QtQuick 2.15
import QtQuick.Layouts 1.12
import Qt5Compat.GraphicalEffects
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.coreaddons 1.0 as KCoreAddons

import org.kde.plasma.plasma5support 2.0 as P5Support
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Shapes 1.15

import "js/colorType.js" as ColorType

Item {
  id: main
  property bool searching: (searchBar.textField.text != "")
  property bool searchStartedInGrid: false
 // signal  newTextQuery(string text)

  readonly property color textColor: Kirigami.Theme.textColor
  readonly property string textFont: plasmoid.configuration.useSystemFontSettings ? Kirigami.Theme.defaultFont : "SF Pro Text"
  readonly property real textSize: plasmoid.configuration.useSystemFontSettings ? Kirigami.Theme.defaultFont.pointSize : 11
  readonly property color bgColor: Kirigami.Theme.backgroundColor
  readonly property color highlightColor: Kirigami.Theme.highlightColor
  readonly property color highlightedTextColor: Kirigami.Theme.highlightedTextColor
  readonly property color glowColor1: Kirigami.Theme.highlightColor
  readonly property color glowColor2: Kirigami.Theme.highlightColor
  readonly property bool isTop: plasmoid.location == PlasmaCore.Types.TopEdge & plasmoid.configuration.launcherPosition != 2 & !plasmoid.configuration.floating

  property bool showAllApps: true

  property bool isDarkTheme: ColorType.isDark(bgColor)
  property color contrastBgColor: isDarkTheme ? Qt.rgba(255, 255, 255, 0.15) : Qt.rgba(255, 255, 255, 0.25)


  property alias headerLabelRow: headerLabelRow
  property alias searchBar: searchBar
  property alias contentY: backdrop
  property int itemSpacing: 8

  KCoreAddons.KUser {
      id: kuser
  }

  function reset(){
    showAllApps = true;
    searchBar.textField.clear();
    stack.replace(allAppsComponent)
    headerLabelRow.reset();
  }


  Rectangle {
    id: backdrop
    x: 0
    y: 14
    width: main.width
    height: isTop ? main.height - y - Kirigami.Units.largeSpacing : main.height - y //- (searchBarContainer.height + 20)
    color: bgColor
    opacity: 0
  }
  Shape {
    id: toolbarSurface
    z: 0
    x: -15
    y: -15
    width: main.width + 30
    height: headerBar.height + 24
    ShapePath {
      fillColor: Qt.rgba(bgColor.r, bgColor.g, bgColor.b, 0.6)
      strokeColor: "transparent"
      startX: 0
      startY: toolbarSurface.height
      PathLine { x: toolbarSurface.width; y: toolbarSurface.height }
      PathLine { x: toolbarSurface.width; y: 9 }
      PathCubic { x: toolbarSurface.width - 9; y: 0; control1X: toolbarSurface.width; control1Y: 4; control2X: toolbarSurface.width - 4; control2Y: 0 }
      PathLine { x: 9; y: 0 }
      PathCubic { x: 0; y: 9; control1X: 4; control1Y: 0; control2X: 0; control2Y: 4 }
      PathLine { x: 0; y: toolbarSurface.height }
    }
  }
  RowLayout {
    id: headerBar
    z: 1
    width: main.width
    height: 42
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    spacing: 4

    PlasmaComponents.Button {
      text: "▦"
      checkable: true
      checked: plasmoid.configuration.showItemsInGrid
      Accessible.name: i18n("View as grid")
      onClicked: plasmoid.configuration.showItemsInGrid = true
    }
    PlasmaComponents.Button {
      text: "☷"
      checkable: true
      checked: !plasmoid.configuration.showItemsInGrid
      Accessible.name: i18n("View by category")
      onClicked: plasmoid.configuration.showItemsInGrid = false
    }

    SearchBar {
      id: searchBar
      Layout.fillWidth: true
      Layout.preferredHeight: 40
      Layout.maximumHeight: 40
    }

    Header {
      id: powerSettings
      iconSize: 20 
      Layout.preferredWidth: 72
      Layout.preferredHeight: 36
    }
  }
  
  // Fvorites / All apps label
  ColumnLayout {

    anchors.top: toolbarSurface.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.bottomMargin: -15

    spacing: itemSpacing

    RowLayout {
      id: headerLabelRow
      visible: false

      function reset() {
        var appList = stack.currentItem
        if (plasmoid.configuration.showItemsInGrid) {
          mainLabelGrid.text = i18n("All Applications")
          if (appList && appList.updateShowedModel) {
            appList.updateShowedModel(2)
          }
        } else if (appList && appList.getCurrentCategory) {
          var currentCategory = appList.getCurrentCategory()
          if (currentCategory) {
            mainLabelGrid.text = currentCategory.name
            sortingImage.source = currentCategory.icon
            appList.updateShowedModel(currentCategory.index)
          }
        }
      }
        
      Kirigami.Icon {
        id: headerLabel
        source:  Qt.resolvedUrl("icons/feather/star.svg")
        visible: false
        Layout.preferredHeight: 15
        Layout.preferredWidth: 15
        Layout.fillHeight: false
        isMask: true
        color: main.textColor
      }

      Kirigami.Icon {
        id: sortingImage
        Layout.preferredHeight: 15
        Layout.preferredWidth: 15
        Layout.fillHeight: false
        visible: main.showAllApps
      }

      PlasmaComponents.Label {
        id: mainLabelGrid
        font.family: textFont
        font.pointSize: textSize
        Layout.fillWidth: true
      }

      Component.onCompleted: headerLabelRow.reset()
    }

    StackView {
      id: stack
      initialItem: allAppsComponent
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: root.cellSizeHeight*root.rows + 24
      Keys.priority: Keys.AfterItem
      Keys.forwardTo: searchBar.textField
    }

    Component {
      id: allAppsComponent
      AllAppsList{
        id: appList
      }
    }
  }
  onSearchingChanged: {
    if(searching){
      searchStartedInGrid = plasmoid.configuration.showItemsInGrid;
      if (searchStartedInGrid) {
        plasmoid.configuration.showItemsInGrid = false;
      }
      if (stack.currentItem && stack.currentItem.setSearchActive) {
        stack.currentItem.setSearchActive(true)
      }
    } else if(showAllApps) {
      if (searchStartedInGrid) {
        plasmoid.configuration.showItemsInGrid = true;
      }
      if (stack.currentItem && stack.currentItem.setSearchActive) {
        stack.currentItem.setSearchActive(false)
      }
       headerLabelRow.reset();
    } else {
      if (stack.currentItem && stack.currentItem.setSearchActive) {
        stack.currentItem.setSearchActive(false)
      }
      headerLabelRow.reset();
    }
  }
}
