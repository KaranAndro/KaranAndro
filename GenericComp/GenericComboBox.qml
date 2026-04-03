import QtQuick 2.9
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.3
import QtQuick.Controls.Private 1.0

import StyleGlobalConstsLib 1.0

ComboBox {
    id : genericComboBox
    property bool isHighlightedEnable: true
    property bool isTextEditable: false
    property bool ismodelData : true
    property bool isWeatherData: false
    property string currentComboboxText: comboboxText.text
    property string setText: genericComboBox.displayText
    property bool popupAbove: false
    property bool indicatorVisibleT: comboboxIndicater.visible=false
    property bool indicatorVisibleF: comboboxIndicater.visible=true
    property int disableComboboxIndex: -1
    property string rangeText: ""
    property string titleText: ""
    property double titleTextSize: StyleGlobalConsts.getTextEditLabelPixelSize()
    property string titleTextColor: StyleGlobalConsts.getTextPrimaryColor()
    property double titleTopMargin: Qt.platform.os === "android" ?  -(genericComboBox.width * 0.12) :  -(genericComboBox.width * 0.072)
    property double comboboxHeight: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.47
    property double comboboxWidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
    property double comboboxTopMargin: StyleGlobalConsts.windowHeight() * 0.07
    property string borderColor: StyleGlobalConsts.getGenericComponentColor()
    property double indicatorHeight: genericComboBox.height * 0.2
    property double indicatorWidth: genericComboBox.height * 0.2
    property string backrecColor: StyleGlobalConsts.getGenericComponentColor()

    property double popupWidth : genericComboBox.width
    property double xVal : 0
    property double yVal : popupAbove ? -comboboxListview.contentHeight + 1 : genericComboBox.height - 1
    signal textUpdate()

    height: comboboxHeight
    width: comboboxWidth
    anchors.topMargin: comboboxTopMargin
    visible: true
    background: Rectangle {
        id:backrec
        radius:  StyleGlobalConsts.defaultButtonRadius()
        color: backrecColor
        border.color: borderColor
        border.width: 0.7
    }

    delegate: ItemDelegate {
        id: itemDelegate
        width: genericComboBox.width
        contentItem: Text {
            id: delegateModelData
            text: {
                if(ismodelData === true){
                    modelData
                }
                else{
                    modelData.displayName
                }
            }
            color:  StyleGlobalConsts.getTextSecondaryColor()
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        onHighlightedChanged: {
            delegateModelData.color = itemDelegate.highlighted ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getTextSecondaryColor()
            focus: true
        }
        background: Rectangle{
            id : itemDelegateRect
            anchors.centerIn: parent
            color: StyleGlobalConsts.getTransparentColor()
        }
        highlighted:{
            if(isHighlightedEnable === true){
                genericComboBox.highlightedIndex === index
            }
            else{
                genericComboBox.highlightedIndex ===  disableComboboxIndex
            }
        }
    }

    indicator: Image {
        id: comboboxIndicater
        visible: indicatorVisibleT
        x: genericComboBox.width - width - genericComboBox.rightPadding
        y: genericComboBox.topPadding + (genericComboBox.availableHeight - height) / 2
        source: StyleGlobalConsts.getThemeAssetPath("asset") +  "rpaDropDown.png"
        rotation: 360
        fillMode: Image.PreserveAspectFit
        height: genericComboBox.height * 0.3
        width: genericComboBox.height * 0.35
        anchors.verticalCenter: genericComboBox.verticalCenter
        anchors.right: genericComboBox.right
        anchors.rightMargin: genericComboBox.height * 0.5
    }
    contentItem: TextInput {
        id: comboboxText
        leftPadding: genericComboBox.height * 0.3
        rightPadding: (genericComboBox.indicator.width * 2) + (genericComboBox.spacing)
        height: genericComboBox.height
        width: genericComboBox.width * 0.8
        text: setText
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:  StyleGlobalConsts.getTextSecondaryColor()
        verticalAlignment: Text.AlignVCenter
        clip:true
        enabled: isTextEditable === true ? true : false
        onTextEdited: {
            textUpdate()
            if(isWeatherData === true){
                comboPopupBox.open()
            }
            else{
                isTextEditable=false;
            }
        }
    }

    Label{
        id: comboboxRange
        anchors.top: genericComboBox.top
        anchors.topMargin: -(genericComboBox.width * 0.068)
        anchors.right: genericComboBox.right
        width: contentWidth
        height: genericComboBox.height * 0.3
        text: rangeText
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
        font.letterSpacing: 0.1
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: StyleGlobalConsts.getTextSecondaryColor()
    }

    Label{
        id: comboboxTiltle
        anchors.top: genericComboBox.top
        anchors.topMargin: titleTopMargin
        anchors.left: genericComboBox.left
        width: genericComboBox.width * 0.3
        height: genericComboBox.height * 0.31
        Text{
            id: comboboxTitleText
            anchors.centerIn: parent
            height: parent.height
            width: parent.width
            text: titleText
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: titleTextColor
        }
    }

    hoverEnabled: false
    popup: Popup {
        id: comboPopupBox
        width: popupWidth
        implicitHeight: contentItem.implicitHeight
        x : xVal
        y: yVal
        padding: 1
        contentItem: ListView {
            id : comboboxListview
            clip: true
            implicitHeight: comboboxListview.count > 12 ? StyleGlobalConsts.getRectHeight() * 0.7 :  contentHeight
            model: genericComboBox.popup.visible ? genericComboBox.delegateModel : null
            currentIndex: genericComboBox.highlightedIndex
            ScrollIndicator.vertical: ScrollIndicator
            {
            }
        }
        background: Rectangle {
            border.color: StyleGlobalConsts.getGenericComponentColor()
            color: StyleGlobalConsts.getGenericComponentColor()
            radius:  StyleGlobalConsts.defaultButtonRadius()
        }
    }
}
