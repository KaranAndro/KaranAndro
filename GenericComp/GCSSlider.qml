import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Controls.Styles 1.4
import QtGraphicalEffects 1.12
import QtQuick.Controls.Material 2.2

import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0

Slider {
    id: control
    value: 0
    from: gcsSliderFrom
    to: gcsSliderTo
    enabled: gcsSliderEnable
    onValueChanged:
    {
        gcsSliderValue =  control.value
        gcsSliderChanged()
    }


    signal gcsSliderChanged()
    property double gcsSliderValue : control.value
    property double gcsSliderValue2 : 0
    property double gcsSliderHeight: gcsSliderRectangle.implicitHeight
    property double gcsSliderWidth: gcsSliderRectangle.width
    property double gcsSliderHandleWidth: handleRect.width
    property double gcsSliderHandleHeight: handleRect.height
    property double gcsSliderhandleRadius
    property double gcsSliderHandleImplicitWidth: gcsSliderRectangle.height * 1.32
    property double gcsSliderHandleImplicitHeight: gcsSliderRectangle.height * 1.35

    property double gcsSliderFrom: 800
    property double gcsSliderTo: 2200
    property bool gcsSliderEnable: false
    property string sliderColor: StyleGlobalConsts.getSliderBckGrdColor()
    property string handlerColor: StyleGlobalConsts.getTabbarSelectionColor()
    property string fillColor :StyleGlobalConsts.getThemeColor()
    property string  sliderlabelText: ""
    property string  sliderValueText
    property string sliderlabelMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.getRectHeight() * 0.442 * 0.15 : StyleGlobalConsts.getRectHeight() * 0.442 * (-0.25)



    Gradient {
        id: horizontalGrad
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: StyleGlobalConsts.whiteColor() }
        GradientStop { position: 0.0; color: StyleGlobalConsts.dialogBackgroundColor() }
        GradientStop { position: 0.001; color: StyleGlobalConsts.gradientLightGrayColor() }
        GradientStop { position: 0.003; color: StyleGlobalConsts.gradientGrayColor() }
        GradientStop { position: 0.45; color: StyleGlobalConsts.gradientDarkBlueColor() }
        GradientStop { position: 0.7; color: "#238E28" }
    }
    background: Rectangle {
        id: gcsSliderRectangle
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: StyleGlobalConsts.getRectHeight() * 0.4
        implicitHeight: StyleGlobalConsts.getRectHeight() * 0.014
        width: control.availableWidth
        height: gcsSliderHeight
        radius: StyleGlobalConsts.defaultButtonRadius()
        color: sliderColor


        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: StyleGlobalConsts.defaultButtonRadius() * 1.2
            color: StyleGlobalConsts.getThemeColor()
        }
    }
    Label{
        id : genericTexLabel
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: sliderlabelMargin
        text: sliderlabelText
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color: StyleGlobalConsts.getTextSecondaryColor()
    }

    Label{
        id : genericRollValueLabel
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.right
        anchors.leftMargin:Qt.platform.os === "android" ?  parent.width * 0.15 : parent.width * 0.03
        text:sliderValueText
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color: StyleGlobalConsts.getTextSecondaryColor()
    }

    handle: Rectangle {
        id: handleRect
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: gcsSliderHandleImplicitWidth
        implicitHeight: gcsSliderHandleImplicitHeight
        radius: gcsSliderhandleRadius
        color:handlerColor
    }

}
