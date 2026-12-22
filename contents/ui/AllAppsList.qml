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

import QtQuick 2.12
import QtQuick.Controls 2.15

import QtQuick.Layouts 1.0

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents

import org.kde.kirigami as Kirigami

import org.kde.draganddrop 2.0


Item {
  id: allApps

  property QtObject allAppsModel: rootModel.modelForRow(2)

  property var currentStateIndex: 0

  property bool showItemsInGrid: plasmoid.configuration.showItemsInGrid
  property bool searchActive: main.searching
  property var visibleSearchCategories: []
  property var selectedSearchResultUrls: []
  property var selectedSearchResultNames: []

  property Component preferredAppsViewComponent: showItemsInGrid ? applicationsGridViewComponent : applicationsListViewComponent

  property alias viewItem: appViewLoader.item

  property var appsCategoriesList: { 

    var categories = [];
    var categoryName;
    var categoryIcon;

    var seenCategoryNames = {};
    for (var i = 2; i < rootModel.count; i++) {
      categoryName  = rootModel.data(rootModel.index(i, 0), Qt.DisplayRole);
      categoryIcon  = rootModel.data(rootModel.index(i, 0), Qt.DecorationRole);
      if (categoryName && String(categoryName).trim().length > 0 && !seenCategoryNames[categoryName]) {
        categories.push({
          name: String(categoryName).trim(),
          index: i,
          icon: categoryIcon
        });
        seenCategoryNames[categoryName] = true;
      }
    }
    allApps.allAppsModel =  rootModel.modelForRow(2)
    return categories;
  }

  function updateModels() {
      allApps.allAppsModel = rootModel.modelForRow(2)
  }

  function updateShowedModel(index){
    if (!viewItem) {
      return
    }
    const categoryModel = rootModel.modelForRow(index)
    if (categoryModel) {
      viewItem.model = categoryModel
      viewItem.currentIndex = 0
    }
  }

  function updateSearchQuery() {
    if (!searchActive) return
    runnerModel.query = main.searchBar.textField.text.trim()
  }

  function modelRole(model, row, name) {
    try {
      const role = model.KItemModels.KRoleNames.role(name)
      return role >= 0 ? model.data(model.index(row, 0), role) : null
    } catch (error) {
      return null
    }
  }

  function modelText(model, row) {
    let value = modelRole(model, row, "name")
    if (value === null || value === undefined || String(value) === "") value = modelRole(model, row, "display")
    if (value === null || value === undefined || String(value) === "") value = model.data(model.index(row, 0), Qt.DisplayRole)
    return value === null || value === undefined ? "" : String(value).trim().toLocaleLowerCase()
  }

  function refreshSearchCategories() {
    const results = runnerModel.count ? runnerModel.modelForRow(0) : null
    const resultUrls = []
    const resultNames = []
    if (results) {
      for (let row = 0; row < results.count; row++) {
        const url = modelRole(results, row, "url")
        if (url !== null && url !== undefined) resultUrls.push(String(url))
        const name = modelText(results, row)
        if (name) resultNames.push(name)
      }
    }

    const matching = []
    for (let i = 0; i < appsCategoriesList.length; i++) {
      const category = appsCategoriesList[i]
      const categoryModel = rootModel.modelForRow(category.index)
      const categoryUrls = []
      const categoryNames = []
      if (categoryModel) {
        for (let row = 0; row < categoryModel.count; row++) {
          const url = modelRole(categoryModel, row, "url")
          if (url !== null && url !== undefined) categoryUrls.push(String(url))
          const name = modelText(categoryModel, row)
          if (name) categoryNames.push(name)
        }
      }
      const matches = resultUrls.filter(url => categoryUrls.indexOf(url) >= 0)
      const matchingNames = resultNames.filter(name => categoryNames.indexOf(name) >= 0)
      if (matches.length || matchingNames.length) matching.push({ name: category.name, index: category.index, icon: category.icon, resultUrls: matches, resultNames: matchingNames })
    }

    visibleSearchCategories = matching
    const currentCategory = getCurrentCategory()
    let selected = matching.find(category => currentCategory && category.index === currentCategory.index)
    if (!selected && matching.length) {
      currentStateIndex = Math.max(0, appsCategoriesList.findIndex(category => category.index === matching[0].index))
      selected = matching[0]
    }
    selectedSearchResultUrls = selected ? selected.resultUrls : []
    selectedSearchResultNames = selected ? selected.resultNames : []
  }

  function setSearchActive(active) {
    searchActive = active
    if (active) {
      updateSearchQuery()
      refreshSearchCategories()
    } else {
      runnerModel.query = ""
      visibleSearchCategories = []
      selectedSearchResultUrls = []
      selectedSearchResultNames = []
    }
  }

  Connections {
    target: runnerModel
    function onQueryFinished() {
      if (allApps.searchActive) allApps.refreshSearchCategories()
    }
  }

  function incrementCurrentStateIndex() {
    currentStateIndex +=1;
    if (currentStateIndex > appsCategoriesList.length - 1) {
        currentStateIndex = 0;
    }
  }

  function decrementCurrentStateIndex() {
    currentStateIndex -=1;
    if (currentStateIndex < 0) {
      currentStateIndex = appsCategoriesList.length - 1;
    }
  }

  function resetCurrentStateIndex() {
    currentStateIndex = 0;
  }

  function getCurrentCategory(){
    return appsCategoriesList[currentStateIndex];
  }

  function reset(){
    currentStateIndex = 0
  }

  Connections {
      target: root
      function onVisibleChanged() {
        currentStateIndex = 0
      }
  }

  Loader {
    id: appViewLoader
    // Explicitly set the size of the
    // Loader to the parent item's size
    anchors.fill: parent
    anchors.leftMargin: showItemsInGrid ? 0 : categoryPane.width
    sourceComponent: searchActive ? searchResultsComponent : preferredAppsViewComponent
    active: true
  }

  onShowItemsInGridChanged: {
    currentStateIndex = 0
    updateShowedModel(allAppsModel ? 2 : 2)
  }

  Connections {
    target: main.searchBar.textField
    function onTextChanged() {
      if (allApps.searchActive) {
        allApps.updateSearchQuery()
        allApps.visibleSearchCategories = []
        allApps.selectedSearchResultUrls = []
        allApps.selectedSearchResultNames = []
      }
    }
  }

  Rectangle {
    id: categoryPane
    visible: !showItemsInGrid
    width: visible ? 142 : 0
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    color: Qt.rgba(0, 0, 0, 0.12)

    ListView {
      anchors.fill: parent
      anchors.margins: 8
      model: allApps.searchActive ? allApps.visibleSearchCategories : allApps.appsCategoriesList
      clip: true
      delegate: Rectangle {
        required property int index
        required property var modelData
        width: ListView.view.width
        height: 34
        radius: 5
        color: modelData.index === (allApps.getCurrentCategory() ? allApps.getCurrentCategory().index : -1) ? Qt.rgba(1,1,1,0.18) : "transparent"
        Text {
          anchors.fill: parent
          anchors.leftMargin: 9
          verticalAlignment: Text.AlignVCenter
          text: modelData.name
          color: Kirigami.Theme.textColor
          elide: Text.ElideRight
        }
        MouseArea {
          anchors.fill: parent
          onClicked: {
            const categoryIndex = parent.modelData.index
            const selectedIndex = allApps.appsCategoriesList.findIndex(category => category.index === categoryIndex)
            allApps.currentStateIndex = Math.max(0, selectedIndex)
            if (allApps.searchActive) {
              allApps.selectedSearchResultUrls = parent.modelData.resultUrls
              allApps.selectedSearchResultNames = parent.modelData.resultNames
            } else {
              allApps.updateShowedModel(categoryIndex)
            }
          }
        }
      }
    }
  }

  Component {
    id: applicationsListViewComponent
    AppListView {
      id: appList

      anchors.fill: parent
      showSectionSeparator: false
      model: allAppsModel
    }
  }

  Component {
    id: searchResultsComponent
    RunnerList {
      anchors.fill: parent
      model: runnerModel.count ? runnerModel.modelForRow(0) : null
      showSectionSeparator: false
      categoryFilterUrls: allApps.selectedSearchResultUrls
      categoryFilterNames: allApps.selectedSearchResultNames
    }
  }

  Component {
    id: applicationsGridViewComponent

    AppGridView {
      id: grid
      anchors.fill: parent
      model: allAppsModel
    }
  }
}
