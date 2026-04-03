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
    height: StyleGlobalConsts.getRectHeight() * 0.61
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    function refresh() {
        if(focus)
        {
        }
    }

    Rectangle{
        id: helpMainRec
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.623
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: 8
        z:1

        Label{
            id: helpTtitle
            width: contentWidth
            height: contentHeight
            text: LocalStrings.getLocalTextValue("helpTitle")
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.062
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.055
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getThemeColor()
        }

        Rectangle{
            id:helpImageRec
            width: StyleGlobalConsts.getRectWidth() * 0.345
            height: StyleGlobalConsts.getRectHeight() * 0.375
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.062
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.099
            color: StyleGlobalConsts.getBackgroundNavbarColor()
            radius: StyleGlobalConsts.getSwitchRadius() * 0.28
            z:1

            Image{
                id:image
                width: parent.width * 0.179
                height: parent.height * 0.186
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.width * 0.13
                source:StyleGlobalConsts.getThemeAssetPath("asset") + "aerogcs-defence.png"
                fillMode: Image.PreserveAspectFit
                antialiasing: true
                mipmap: true
            }
            Text{
                id: aeroGCSConfigText
                anchors.top: image.bottom
                anchors.topMargin: parent.width * 0.075
                anchors.horizontalCenter: parent.horizontalCenter
                text: LocalStrings.getLocalTextValue("gcs_title")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
            }
            Text{
                id: aeroGCSConfigMsg
                width: parent.width * 0.87
                height: parent.height * 0.3
                anchors.top: aeroGCSConfigText.bottom
                anchors.topMargin: parent.width * 0.09
                anchors.horizontalCenter: parent.horizontalCenter
                text: LocalStrings.getLocalTextValue("aeroGCSDefenceMsgText")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                wrapMode: Text.WordWrap
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize() //14
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: {
                    Qt.openUrlExternally("https://aerogcs.com/docs/")
                }
                onEntered: {
                    rectShadow.visible = true
                }
                onExited: {
                    rectShadow.visible = false
                }
            }
        }
        DropShadow {
            id: rectShadow
            visible: false
            anchors.fill: helpImageRec
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: 8//StyleGlobalConsts.getDropshadowRadius()
            samples: 10//StyleGlobalConsts.getDropshadowSamples()
            color: "#E2E2E2" //StyleGlobalConsts.getDropshadowColor()
            source: helpImageRec
        }
    }
}
