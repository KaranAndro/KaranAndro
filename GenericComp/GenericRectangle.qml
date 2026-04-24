import QtQuick 2.0
import QtQuick 2.9
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.3
import QtQuick.Controls.Private 1.0

import StyleGlobalConstsLib 1.0

Rectangle{
    id: commonRect
    property double textBoxHeight: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.47
    property double textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
    property double textBoxTopMargin: StyleGlobalConsts.windowHeight() * 0.07
    property double textBoxTitleTopMargin: -(commonRect.width * 0.075)
    property alias textBoxText: commonRectTextEdit.text
    property alias textBoxTitle: commonRectLabelText.text
    property string titleTextColor: StyleGlobalConsts.getTextPrimaryColor()
    property alias textBoxUnit: commonRectUnitLabelText.text
    property alias textBoxRange: commonRectRangeLabelText.text
    property alias text: commonRectTextEdit.text
    property alias maximumLength: commonRectTextEdit.maximumLength
    property alias validator: commonRectTextEdit.validator
    property alias placeHolder: commonRectTextEditText.text
    property alias inputType: commonRectTextEdit.inputMethodHints
    property bool allowValidation: true
    // property var valid1: RegExpValidator { regExp: /[0-9_.]+/ }
    // property var valid2: RegExpValidator { regExp: /^[\x00-\x7F]*$/ }
    property var valid1: RegExpValidator { regExp: /^-?[0-9_.]+$/ }
    property var valid2: RegExpValidator { regExp: /^[\x00-\x7F]*$/ }

    property string recInptColr:StyleGlobalConsts.getTextSecondaryColor()
    property double recTextFont:StyleGlobalConsts.getTextEditLabelPixelSize()
    property double textBoxFontPixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()

    height: textBoxHeight
    width: textBoxwidth
    anchors.topMargin: textBoxTopMargin
    radius:StyleGlobalConsts.defaultButtonRadius()
    color: StyleGlobalConsts.getGenericComponentColor()
    border.color:StyleGlobalConsts.getGenericComponentColor()
    border.width: 0.7
    TextInput{
        id: commonRectTextEdit
        width: parent.width
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: parent.height*0.47
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        maximumLength: 6
        validator: if(allowValidation) {valid1} else {valid2}
        inputMethodHints: Qt.ImhDigitsOnly
        clip: true
        focus: true
        color: recInptColr
        Text {
            id : commonRectTextEditText
            verticalAlignment: Text.AlignVCenter
            color: StyleGlobalConsts.getTextSecondaryColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            visible: !commonRectTextEdit.text
            anchors.left: parent.left
            clip: true
        }
    }
    Label{
        id: commonRectTitle
        anchors.top: commonRect.top
        anchors.topMargin: textBoxTitleTopMargin
        anchors.left: commonRect.left
        width: commonRect.width * 0.5
        height: commonRect.height * 0.3
        Text{
            id: commonRectLabelText
            anchors.left: parent.left
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: recTextFont
            color: titleTextColor
        }
    }

    Label{
        id: commonRectUnitLabel
        width: commonRect.width * 0.1
        height: commonRect.height * 0.3
        anchors.verticalCenter: commonRect.verticalCenter
        anchors.right: commonRect.right
        anchors.rightMargin: parent.height * 0.47
        Text{
            id:commonRectUnitLabelText
            anchors.centerIn: parent
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.letterSpacing: 1
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color:StyleGlobalConsts.getTextSecondaryColor()
        }
    }

    Label{
        id: commonRectRangeLabel
        width: commonRect.width * 0.30
        height: commonRect.height * 0.3
        anchors.right: commonRect.right
        anchors.top: commonRect.top
        anchors.topMargin: textBoxTitleTopMargin
        Text{
            id: commonRectRangeLabelText
            anchors.right: parent.right
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.letterSpacing: 1
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()

        }
    }
}
