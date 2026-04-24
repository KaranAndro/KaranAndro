import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import SettingsHandlerLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import QtMultimedia 5.4
import CameraGimbleControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import SerialPortLib 1.0
import "../../GenericComp"
import "../../"
Rectangle{
    id: cameraConfigurationWndw
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    onFocusChanged: {
        if(focus)
        {
            cameraSelector.currentIndex = CameraGimbleController.getCameraCurretIndex();
        }
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraConfigRect
        width: StyleGlobalConsts.getRectWidth() * 1.5
        height: StyleGlobalConsts.getRectHeight()
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.left: parent.left
        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.35
        anchors.top: cameraConfigurationWndw.top

        Label{
            id: cameraConfigLabel
            height: cameraConfigRect.height * 0.05
            width: cameraConfigRect.width * 0.5
            anchors.left: cameraConfigRect.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.35
            anchors.top: parent.top
            anchors.topMargin: cameraConfigRect.height * 0.05
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()
            font.weight: "DemiBold"
            GenericRPAHeader{
                id:cameraconfigtext
                textContent: LocalStrings.getLocalTextValue("camViewSett")
            }
        }

        GenericComboBox {
            id : cameraSelector
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.35
            anchors.top: cameraConfigLabel.bottom
            anchors.topMargin: cameraConfigRect.height * 0.1
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            model: QtMultimedia.availableCameras
            textRole: LocalStrings.getLocalTextValue("displayName")
            titleText: LocalStrings.getLocalTextValue("cam")
            focus: true
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.02
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowWidth() * 0.017
            isActive: true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                if((cameraSelector.count > 0) && (cameraSelector.currentIndex > -1))
                {
                    CameraGimbleController.setCameraId(QtMultimedia.availableCameras[cameraSelector.currentIndex].deviceId,cameraSelector.currentIndex)
                    generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("paramUpdate")
                }
                else
                    generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("cameraNotSelected")
                generalSettingsMessage.show()
            }
        }
    }

    DropShadow {
        id: dropshadowGeneralSettings
        anchors.fill: cameraConfigRect
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: cameraConfigRect
    }
}
