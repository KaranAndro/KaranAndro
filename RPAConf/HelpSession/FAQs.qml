import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../GenericComp"
import "../../"

Rectangle {
    id: helpWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.9
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property int firstListViewIndex : -1
    property int secondListViewIndex : -1

    function refresh() {
    }

    ListModel{
        id : fAQSModel1
        Component.onCompleted: {
            append({ name: LocalStrings.getLocalTextValue("question1") , answer: LocalStrings.getLocalTextValue("ans1")})
            append({ name: LocalStrings.getLocalTextValue("question2") , answer: LocalStrings.getLocalTextValue("ans2")})
            append({ name: LocalStrings.getLocalTextValue("question3") , answer: LocalStrings.getLocalTextValue("ans3")})
            append({ name: LocalStrings.getLocalTextValue("question4") , answer: LocalStrings.getLocalTextValue("ans4")})
        }
    }

    ListModel{
        id : fAQSModel2
        Component.onCompleted: {
            append({ name: LocalStrings.getLocalTextValue("question5") , answer: LocalStrings.getLocalTextValue("ans5")})
            append({ name: LocalStrings.getLocalTextValue("question6") , answer: LocalStrings.getLocalTextValue("ans6")})
            append({ name: LocalStrings.getLocalTextValue("question7") , answer: LocalStrings.getLocalTextValue("ans7")})
        }
    }

    ListModel {
        id: searchModel
    }

    function updateSearchModel(searchText) {
        searchModel.clear();

        // Search in fAQSModel1
        for (var i = 0; i < fAQSModel1.count; i++) {
            var item = fAQSModel1.get(i);
            if (item.name.toLowerCase().includes(searchText.toLowerCase()) ||
                    item.answer.toLowerCase().includes(searchText.toLowerCase())) {
                searchModel.append(item);
            }
        }

        // Search in fAQSModel2
        for (var j = 0; j < fAQSModel2.count; j++) {
            var item2 = fAQSModel2.get(j);
            if (item2.name.toLowerCase().includes(searchText.toLowerCase()) ||
                    item2.answer.toLowerCase().includes(searchText.toLowerCase())) {
                searchModel.append(item2);
            }
        }
    }

    Rectangle{
        id: fAQMainRec
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.9
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: 8
        z: 1

        Rectangle{
            id: fAQSearchRect
            width: parent.width * 0.3235
            height: parent.height * 0.05
            anchors.top:parent.top
            anchors.topMargin:parent.height * 0.09
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.045
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            radius: StyleGlobalConsts.getSwitchRadius() * 0.27
            Image {
                id: searchIconImage
                height: parent.height * 0.4
                width:  parent.height * 0.4
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "searchIcon.png"
            }
            TextInput {
                id: fAQSSearchText
                height: parent.height
                width: parent.width * 0.75
                color: StyleGlobalConsts.getTextPrimaryColor()
                verticalAlignment: Text.AlignVCenter
                anchors.left: searchIconImage.right
                clip: true
                focus: true
                anchors.leftMargin: parent.width * 0.03
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                property string placeholderText: LocalStrings.getLocalTextValue("searchFAQ")

                onCursorPositionChanged: {
                    if(fAQSSearchText.text.length < 2)
                    {
                        searchModelListRect.visible = false
                    }
                    else{
                        searchModelListRect.visible = true
                        updateSearchModel(fAQSSearchText.text)
                    }
                }

                Text {
                    width: fAQSSearchText.width
                    height: fAQSSearchText.height
                    text: LocalStrings.getLocalTextValue("searchFAQ")
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    visible: !fAQSSearchText.text && !fAQSSearchText.activeFocus
                    clip: true
                }
            }
        }

        Rectangle{
            id: searchModelListRect
            visible: false
            width: fAQSearchRect.width
            height: fAQSearchRect.height * 3
            anchors.top: fAQSearchRect.bottom
            anchors.left: fAQSearchRect.left
            color : StyleGlobalConsts.getBackgroundSecondaryColor()
            radius: StyleGlobalConsts.getSwitchRadius() * 0.27
            z:1

            ScrollView {
                id: searchFrame
                clip: true
                anchors.fill: parent
                ScrollBar.vertical.policy: ScrollBar.AsNeeded
                Flickable {
                    contentHeight: searchModelListRect.height * 3.3
                    width: parent.width * 0.98
                    anchors.topMargin: parent.height*0.1
                    ListView {
                        id: serchListView
                        anchors.fill: parent
                        anchors.centerIn: parent
                        spacing: 5
                        model: searchModel
                        property bool current: ListView.isCurrentItem
                        focus: currentItem
                        delegate: Rectangle{
                            id: searchRec
                            width: searchModelListRect.width
                            height: searchModelListRect.height * 0.33
                            color: StyleGlobalConsts.getBackgroundSecondaryColor()
                            radius: 8
                            Image {
                                id: innerSearchIconImage
                                height: parent.height * 0.385
                                width:  parent.width * 0.064
                                anchors.left: parent.left
                                anchors.leftMargin: parent.width * 0.027
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                                source: StyleGlobalConsts.getThemeAssetPath("asset") + "searchIcon.png"
                            }

                            Label{
                                id: searchLabel
                                visible: true
                                anchors.left: innerSearchIconImage.left
                                anchors.leftMargin: parent.width*0.075
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.name
                                wrapMode: Text.WordWrap
                                clip: false
                                color: StyleGlobalConsts.getTextPrimaryColor()
                                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                MouseArea{
                                    id: searchListMouseArea
                                    width: parent.width
                                    height: parent.height
                                    onClicked: {
                                        serchListView.focus = true
                                        searchModelListRect.visible = false
                                        fAQSSearchText.text = ""
                                        var itemName = searchLabel.text;

                                        // Find the index of the clicked item in fAQSModel1
                                        var indexInModel1 = -1;
                                        for (var i = 0; i < fAQSModel1.count; i++) {
                                            var item = fAQSModel1.get(i);
                                            if (item.name === itemName) {
                                                indexInModel1 = i;
                                                break;
                                            }
                                        }

                                        // Find the index of the clicked item in fAQSModel2
                                        var indexInModel2 = -1;
                                        for (var j = 0; j < fAQSModel2.count; j++) {
                                            var item2 = fAQSModel2.get(j);
                                            if (item2.name === itemName) {
                                                indexInModel2 = j;
                                                break;
                                            }
                                        }
                                        if (indexInModel1 !== -1) {
                                            firstListViewIndex = indexInModel1
                                            secondListViewIndex = -1
                                        }

                                        if (indexInModel2 !== -1) {
                                            secondListViewIndex = indexInModel2
                                            firstListViewIndex = -1
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle{
            id: mainRectangle
            width: parent.width
            height: parent.height * 0.825
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.105
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            ScrollView {
                id: frame
                clip: true
                anchors.fill: parent
                ScrollBar.vertical.policy: ScrollBar.AlwaysOff
                Flickable {
                    // contentHeight:  StyleGlobalConsts.getCameraScrollViewHeight() * 0.18
                    width: parent.width

                    Rectangle {
                        id: listViewRect1
                        width: parent.width/2
                        height: parent.height
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()

                        ListView {
                            id: fAQSGridView1
                            width: parent.width
                            height: parent.height
                            anchors.left: parent.left
                            anchors.leftMargin: StyleGlobalConsts.getRectWidth() * 0.06
                            model: fAQSModel1
                            delegate: fAQSDelegate1
                            spacing: StyleGlobalConsts.windowHeight() * 0.028
                            interactive: false
                        }
                        Component {
                            id: fAQSDelegate1
                            Rectangle{
                                id: fAQSGridViewRect1
                                width: StyleGlobalConsts.getRectWidth() * 0.61
                                height:index === firstListViewIndex ?  StyleGlobalConsts.getRectHeight() * 0.2248: StyleGlobalConsts.getRectHeight() * 0.092
                                color: StyleGlobalConsts.getBackgroundNavbarColor()
                                radius: StyleGlobalConsts.getSwitchRadius() * 0.25

                                Text{
                                    id: fAQSQuestionText1
                                    anchors.left: parent.left
                                    anchors.leftMargin: parent.width * 0.04
                                    anchors.top: parent.top
                                    anchors.topMargin: parent.width * 0.025
                                    text: model.name
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.weight: "Normal"
                                    font.pixelSize:Qt.platform.os == "android" ? StyleGlobalConsts.getSmallLabelPixelSize() : StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                                    color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                                }
                                Text{
                                    id: fAQSAnsText1
                                    width: parent.width * 0.93
                                    height: parent.height * 0.55
                                    anchors.left: parent.left
                                    anchors.leftMargin: parent.width * 0.04
                                    anchors.top: fAQSQuestionText1.top
                                    anchors.topMargin: parent.width * 0.1
                                    text: index === firstListViewIndex ? model.answer : ""
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.weight: "Normal"
                                    wrapMode: Text.WordWrap
                                    font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()//15
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }

                                Rectangle{
                                    id: plusImgRec1
                                    width:  parent.width * 0.054
                                    height: parent.width * 0.054
                                    anchors.right: parent.right
                                    anchors.rightMargin: parent.width * 0.04
                                    color: StyleGlobalConsts.blackColor()
                                    anchors.top: parent.top
                                    anchors.topMargin: parent.width * 0.038
                                    radius: StyleGlobalConsts.getSwitchRadius() * 0.2
                                    Image {
                                        id: plusImg1
                                        width:  fAQSGridViewRect1.width * 0.02
                                        height: fAQSGridViewRect1.height * 0.25
                                        anchors.centerIn: parent
                                        fillMode: Image.PreserveAspectFit
                                        source: index === firstListViewIndex ? StyleGlobalConsts.getThemeAssetPath("asset") + "minus-icon.png" : StyleGlobalConsts.getThemeAssetPath("asset") + "plus-icon.png"
                                    }
                                    MouseArea{
                                        id: classMouseArea1
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            if (index === firstListViewIndex) {
                                                firstListViewIndex = -1 // Reset firstListViewIndex to its default value
                                            } else {
                                                firstListViewIndex = index
                                                secondListViewIndex = -1
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: listViewRect2
                        width: parent.width /2
                        height: parent.height
                        anchors.left: listViewRect1.right
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        ListView {
                            id: fAQSGridView2
                            width: parent.width
                            height: parent.height
                            anchors.left: parent.left
                            anchors.leftMargin: StyleGlobalConsts.getRectWidth() * 0.025
                            model: fAQSModel2
                            delegate: fAQSDelegate2
                            spacing: StyleGlobalConsts.windowHeight() * 0.028
                            interactive: false
                        }
                        Component {
                            id: fAQSDelegate2
                            Rectangle{
                                id: fAQSGridViewRect2
                                width: StyleGlobalConsts.getRectWidth() * 0.61
                                height:index === secondListViewIndex ?  StyleGlobalConsts.getRectHeight() * 0.2248: StyleGlobalConsts.getRectHeight() * 0.092
                                color: StyleGlobalConsts.getBackgroundNavbarColor()
                                radius: StyleGlobalConsts.getSwitchRadius() * 0.25

                                Text{
                                    id: fAQSQuestionText2
                                    anchors.left: parent.left
                                    anchors.leftMargin: parent.width * 0.04
                                    anchors.top: parent.top
                                    anchors.topMargin: parent.width * 0.025
                                    text: model.name
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.weight: "Normal"
                                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                                    color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                                }
                                Text{
                                    id: fAQSAnsText2
                                    width: parent.width * 0.9
                                    height: parent.height * 0.55
                                    anchors.left: parent.left
                                    anchors.leftMargin: parent.width * 0.04
                                    anchors.top: fAQSQuestionText2.top
                                    anchors.topMargin: parent.width * 0.1
                                    text: index === secondListViewIndex ? model.answer : ""
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.weight: "Normal"
                                    wrapMode: Text.WordWrap
                                    font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()//15
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }

                                Rectangle{
                                    id: plusImgRec2
                                    width:  parent.width * 0.054
                                    height: parent.width * 0.054
                                    anchors.right: parent.right
                                    anchors.rightMargin: parent.width * 0.04
                                    color: StyleGlobalConsts.blackColor()
                                    anchors.top: parent.top
                                    anchors.topMargin: parent.width * 0.038
                                    radius: StyleGlobalConsts.getSwitchRadius() * 0.2
                                    Image {
                                        id: plusImg2
                                        width:  fAQSGridViewRect2.width * 0.02
                                        height: fAQSGridViewRect2.height * 0.25
                                        anchors.centerIn: parent
                                        fillMode: Image.PreserveAspectFit
                                        source: index === secondListViewIndex ? StyleGlobalConsts.getThemeAssetPath("asset") + "minus-icon.png" : StyleGlobalConsts.getThemeAssetPath("asset") + "plus-icon.png"
                                    }
                                    MouseArea{
                                        id: classMouseArea2
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            if (index === secondListViewIndex) {
                                                secondListViewIndex = -1 // Reset firstListViewIndex to its default value
                                            } else {
                                                secondListViewIndex = index;
                                                firstListViewIndex = -1
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
