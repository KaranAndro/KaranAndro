import QtQuick 2.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import WeatherForcastLib 1.0
import WeatherDBLib 1.0
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import "qrc:/../GenericComp"
import "../GenericComp"


Dialog{
    id: root1
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    height:StyleGlobalConsts.windowHeight()
    width:StyleGlobalConsts.windowWidth()
    anchors.centerIn: parent
    signal okButtonClickSignal();

    background: Rectangle
    {
        id:bckRect
        color : StyleGlobalConsts.getTransparentColor()
        radius: 5
    }
    DropShadow {
        anchors.fill: parent
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: bckRect
    }

    Rectangle {
        id: messageBoxRectangle
        height:StyleGlobalConsts.windowHeight() *0.43
        width: StyleGlobalConsts.windowWidth() * 0.419
        radius: 5
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.2

        Label{
            id: weatherTodayTitle
            text: LocalStrings.getLocalTextValue("wethertoday")
            font.weight: "DemiBold"
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.03
            color:  StyleGlobalConsts.getTextPrimaryColor()
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.06
        }

        Image{
            id:closeButton
            width:parent.width*0.02
            height: parent.width*0.02
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.022
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.022
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "closeBtn.png"
            MouseArea{
                anchors.fill:parent
                onClicked: {
                    root1.close()
                }
            }
        }


        GCSSeperator {
            id: weatherTodayDivider
            width: parent.width
            anchors.top: weatherTodayTitle.bottom
            anchors.topMargin: parent.height * 0.03
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle{
            id: tempRect
            height: parent.height * 0.20
            width: parent.width * 0.25
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.12
            anchors.horizontalCenter: parent.horizontalCenter
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            Image {
                id: tempImage
                height: parent.height * 0.78
                width: parent.width * 0.63
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                opacity: 0.8
            }

            Label {
                id: tempText
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -tempRect.height * 0.15
                text: "--"
                color: StyleGlobalConsts.getTextSecondaryColor()
                anchors.left: tempImage.right
                anchors.leftMargin: tempImage.height * 0.05
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
            }
            Text {
                id: tempText2
                text:  qsTr("")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                anchors.left: tempText.right
                anchors.leftMargin: tempText.height * 0.03
                anchors.baseline: tempText.baseline
                color: StyleGlobalConsts.getTextSecondaryColor()
            }
            Label {
                id: mainText
                height: contentHeight
                width: contentWidth
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: tempRect.height * 0.12
                text: "--"
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: tempImage.right
                anchors.leftMargin: tempImage.height * 0.17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            }
        }

        Rectangle {
            id: weatherDataFrame
            visible: true
            height: parent.height * 0.15
            width: parent.width * 0.50
            color : StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: tempRect.bottom
            anchors.topMargin: weatherTodayTitle.height * 0.3
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle{
                id : weatherDataRowLayout
                height: parent.height
                width: parent.width
                anchors.left: parent.left
                anchors.top: parent.top
                color : StyleGlobalConsts.getBackgroundPrimaryColor()

                Rectangle{
                    id: humidityRect
                    height: parent.height * 0.9
                    width: parent.width * 0.23
                    anchors.left: parent.left
                    anchors.leftMargin: tempRect.height * 0.08
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: humidityImage
                        height: parent.height * 0.58
                        width: parent.width * 0.53
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "humidity.png"
                        opacity: 0.8
                    }
                    Label {
                        id: humidityText
                        height: contentHeight
                        width: contentWidth
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.left: humidityImage.right
                        anchors.leftMargin: tempImage.height * 0.01
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: Font.Bold
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    }
                    Text {
                        id: humidityText2
                        text:  qsTr("")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        anchors.left: humidityText.right
                        anchors.leftMargin: tempImage.height * 0.01
                        anchors.baseline: humidityText.baseline
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: windSpeedRect
                    height: parent.height * 0.85
                    width: parent.width * 0.35
                    anchors.left: humidityRect.right
                    anchors.leftMargin: humidityRect.height * 0.25
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()

                    Image {
                        id: windspeedImage
                        height: parent.height * 0.63
                        width: parent.width * 0.53
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "windsock.png"
                        opacity: 0.8
                    }

                    Label {
                        id: windspeedText
                        height: contentHeight
                        width: contentWidth
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.left: windspeedImage.right
                        anchors.leftMargin: tempImage.height * 0.01
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: Font.Bold
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    }
                    Text {
                        id: windspeedText2
                        text:  qsTr("")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        anchors.left: windspeedText.right
                        anchors.leftMargin: tempImage.height * 0.02
                        anchors.baseline: windspeedText.baseline
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: cloudlinessRect
                    height: parent.height * 0.9
                    width: parent.width * 0.15
                    anchors.left: windSpeedRect.right
                    anchors.leftMargin: windSpeedRect.height * 0.35
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()

                    Image {
                        id: cloudlinessImage
                        height: parent.height
                        width: parent.width * 0.68
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "pop.png"
                        opacity: 0.8
                    }

                    Label {
                        id: cloudlinessText
                        height: contentHeight
                        width: contentWidth
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.left: cloudlinessImage.right
                        anchors.leftMargin: cloudlinessImage.height * 0.15
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: Font.Bold
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    }
                    Text {
                        id: cloudlinessText2
                        text:  qsTr("")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        anchors.left: cloudlinessText.right
                        anchors.leftMargin: cloudlinessImage.height * 0.15
                        anchors.baseline: cloudlinessText.baseline
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
            }
        }
        Rectangle {
            id: timeDataFrame
            visible: true
            height: parent.height * 0.10
            width: parent.width * 0.90
            color : StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: weatherDataFrame.bottom
            anchors.topMargin: weatherTodayTitle.height * 0.4
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.07

            Rectangle{
                id : timeDataRowLayout
                height: parent.height
                width: parent.width
                anchors.left: parent.left
                anchors.top: parent.top
                color : StyleGlobalConsts.getBackgroundPrimaryColor()

                Label {
                    id: firstText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("first")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: parent.left
                    anchors.leftMargin: tempImage.height * 0.10
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: secondText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("2_pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: firstText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: thirdText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("3_pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: secondText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: fourthText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("4_pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: thirdText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: fifthText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("5-pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: fourthText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: sixthText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("6_pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: fifthText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
                Label {
                    id: seventhText
                    height: contentHeight
                    width: parent.width * 0.08
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("7_pm")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.left: sixthText.right
                    anchors.leftMargin: tempImage.height * 0.64
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                }
            }
        }

        GCSSeperator {
            width: timeDataFrame.width
            anchors.top: timeDataFrame.bottom
            anchors.topMargin: weatherTodayTitle.height * 0.1
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle {
            id: weath2DataFrame
            visible: true
            height: parent.height * 0.20
            width: parent.width * 0.90
            color : StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: timeDataFrame.bottom
            anchors.topMargin: weatherTodayTitle.height * 0.55
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.065

            Rectangle{
                id : weath2RowLayout
                height: parent.height
                width: parent.width
                anchors.left: parent.left
                anchors.top: parent.top
                color :StyleGlobalConsts.getBackgroundPrimaryColor()

                Rectangle{
                    id: firstRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: parent.left
                    anchors.leftMargin: tempRect.height * 0.04
                    anchors.verticalCenter: parent.verticalCenter
                    color:StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: firstImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }

                    Label {
                        id: firstDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: firstImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2

                    }
                    Text {
                        id: firstDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: firstDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }

                }

                Rectangle{
                    id: secRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: firstRect.right
                    anchors.leftMargin: tempRect.height * 0.52
                    anchors.verticalCenter: parent.verticalCenter
                    color:StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: secImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }
                    Label {
                        id: secDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: secImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2

                    }
                    Text {
                        id: secDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: secDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }

                }
                Rectangle{
                    id: thirdRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: secRect.right
                    anchors.leftMargin: tempRect.height * 0.47
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: thirdImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }

                    Label {
                        id: thirdDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: thirdImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
                    }
                    Text {
                        id: thirdDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: thirdDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: fourRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: thirdRect.right
                    anchors.leftMargin: tempRect.height * 0.48
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: fourImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }
                    Label {
                        id: fourDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: fourImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
                    }
                    Text {
                        id: fourDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: fourDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: fifthRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: fourRect.right
                    anchors.leftMargin: tempRect.height * 0.52
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: fifthImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }
                    Label {
                        id: fifthDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: fifthImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
                    }
                    Text {
                        id: fifthDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: fifthDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: sixthRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: fifthRect.right
                    anchors.leftMargin: tempRect.height * 0.52
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: sixthImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }
                    Label {
                        id: sixthDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: sixthImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
                    }
                    Text {
                        id: sixthDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: sixthDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
                Rectangle{
                    id: sevthRect
                    height: parent.height * 0.9
                    width: parent.width * 0.08
                    anchors.left: sixthRect.right
                    anchors.leftMargin: tempRect.height * 0.52
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Image {
                        id: sevthImage
                        height: parent.height * 0.67
                        width: parent.width * 0.62
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png"
                        opacity: 0.8
                    }
                    Label {
                        id: sevthDataText
                        height: contentHeight
                        width: contentWidth
                        text: "--"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        anchors.top: sevthImage.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.06
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()+2
                    }
                    Text {
                        id: sevthDataText2
                        text:  qsTr("--")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: sevthDataText.bottom
                        anchors.topMargin: weatherTodayTitle.height * 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        opacity: 0.8
                    }
                }
            }
        }
    }
    function hide()
    {
        root1.visible = false
    }

    function show()
    {
        root1.visible = true
    }

    Connections{
        target: WeatherForcast
        onSendWeatherData: showData()
    }
    function showData()
    {
        console.log("Location name: ",WeatherForcast.getCurrentCity())
        weatherTodayTitle.text = LocalStrings.getLocalTextValue("weatherTodayAt") + WeatherForcast.getCurrentCity()
        tempText.text = WeatherForcast.getTemp().toFixed(2) + "\xB0"
        tempText2.text = SettingsHandler.getUnitTemperature()
        humidityText.text = WeatherForcast.getHumidity()
        humidityText2.text= "%"
        windspeedText.text =WeatherForcast.getWindSpeed()
        windspeedText2.text =  "m/s"
        cloudlinessText.text = WeatherForcast.getCloudliness()
        cloudlinessText2.text = "%"
        mainText.text = WeatherForcast.getMain()
        if(mainText.text == "Clouds"){
            tempImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(mainText.text == "Clear"){
            tempImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";

        }
        else if(mainText.text == "Rain"){
            tempImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";

        }
        else if(mainText.text == "Thunderstorm"){
            tempImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        firstText.text = WeatherForcast.getd1()
        secondText.text = WeatherForcast.getd2()
        thirdText.text = WeatherForcast.getd3()
        fourthText.text = WeatherForcast.getd4()
        fifthText.text = WeatherForcast.getd5()
        sixthText.text = WeatherForcast.getd6()
        seventhText.text = WeatherForcast.getd7()

        firstDataText.text = WeatherForcast.gett1().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        secDataText.text = WeatherForcast.gett2().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        thirdDataText.text = WeatherForcast.gett3().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        fourDataText.text = WeatherForcast.gett4().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        fifthDataText.text = WeatherForcast.gett5().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        sixthDataText.text = WeatherForcast.gett6().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()
        sevthDataText.text = WeatherForcast.gett7().toFixed(1)+"\xB0 "+SettingsHandler.getUnitTemperature()

        firstDataText2.text = WeatherForcast.getm1()
        if(firstDataText2.text == "Clouds"){
            firstImage .source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(firstDataText2.text == "Clear"){
            firstImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";

        }
        else if(firstDataText2.text == "Rain"){
            firstImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";

        }
        else if(firstDataText2.text == "Thunderstorm"){
            firstImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        secDataText2.text = WeatherForcast.getm2()
        if(secDataText2.text == "Clouds"){
            secImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(secDataText2.text == "Clear"){
            secImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";

        }
        else if(secDataText2.text == "Rain"){
            secImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";

        }
        else if(secDataText2.text == "Thunderstorm"){
            secImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        thirdDataText2.text = WeatherForcast.getm3()
        if(thirdDataText2.text == "Clouds"){
            thirdImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(thirdDataText2.text == "Clear"){
            thirdImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";
        }
        else if(thirdDataText2.text == "Rain"){
            thirdImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";
        }
        else if(thirdDataText2.text == "Thunderstorm"){
            thirdImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        fourDataText2.text = WeatherForcast.getm4()
        if(fourDataText2.text == "Clouds"){
            fourImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(fourDataText2.text == "Clear"){
            fourImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";
        }
        else if(fourDataText2.text == "Rain"){
            fourImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";
        }
        else if(fourDataText2.text == "Thunderstorm"){
            fourImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        fifthDataText2.text = WeatherForcast.getm5()
        if(fifthDataText2.text == "Clouds"){
            fifthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(fifthDataText2.text == "Clear"){
            fifthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";
        }
        else if(fifthDataText2.text == "Rain"){
            fifthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";
        }
        else if(fifthDataText2.text == "Thunderstorm"){
            fifthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        sixthDataText2.text = WeatherForcast.getm6()
        if(sixthDataText2.text == "Clouds"){
            sixthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(sixthDataText2.text == "Clear"){
            sixthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";
        }
        else if(sixthDataText2.text == "Rain"){
            sixthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";
        }
        else if(sixthDataText2.text == "Thunderstorm"){
            sixthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }

        sevthDataText2.text = WeatherForcast.getm7()
        if(sevthDataText2.text == "Clouds"){
            sevthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "cloudy-3.png";
        }
        else if(sevthDataText2.text == "Clear"){
            sevthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "sun-3.png";
        }
        else if(sevthDataText2.text == "Rain"){
            sevthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rain-2.png";
        }
        else if(sevthDataText2.text == "Thunderstorm"){
            sevthImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "thunderstorm.png";
        }
    }
}

