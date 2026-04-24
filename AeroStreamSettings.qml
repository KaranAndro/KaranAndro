import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import ReadDatabaseLib 1.0
import NPNT_Data_helperLib 1.0
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import RestApiHelperLib 1.0
import FlightModesControllerLib 1.0
import AeromeghAccountHandlerLib 1.0

Rectangle {
    id : aeromeghCloudLoginWindow
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property bool getAeromeghLoginStatus : false

    FontLoader {
        id:openSansRegular
        source:'/Fonts/Open_Sans_Regular.ttf'
    }

    FontLoader {
        id: montserratRegular
        source:'/Fonts/Montserrat-Regular.ttf'
    }

    FontLoader {
        id: robotoRegular
        source:'/Fonts/Roboto-Regular.ttf'
    }

    FontLoader{
        id: redHatRegular
        source: '/Fonts/RedHatDisplay-Regular.ttf'
    }

    ReadDatabase
    {
        id: readData
    }

    MessageBox{
        id: flightModesMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            flightModesMessage.hide()
        }
    }

    function pop()
    {

    }

    onFocusChanged:
    {
        if(focus){
            AeromeghAccountHandler.checkUserData()
            if(AeromeghAccountHandler.getIsSaveOfflineVideo())
                enableVideoSave.checked = true
            else
                enableVideoSave.checked = false
            console.log("enableVideoSave.checked  : "+enableVideoSave.checked?"true":"false")
        }
    }

    Rectangle {
        id : flightModesMainRect
        height: aeromeghCloudLoginWindow.height
        width: aeromeghCloudLoginWindow.width
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id : flightModesRect
            width: StyleGlobalConsts.getRectWidth()
            height: StyleGlobalConsts.getRectHeight()
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            anchors.top: flightModesMainRect.top
            anchors.horizontalCenter: flightModesMainRect.horizontalCenter
            Flickable {
                id: flickable1
                contentHeight:  Qt.platform.os == "android" ? StyleGlobalConsts.getBatteryFailsafeScrollViewHeight() * 1.5 : StyleGlobalConsts.getFlightModesScrollViewHeight()
                width: parent.width

                Label{
                    id: flightModesLabel1
                    height: flightModesRect.height * 0.05
                    width: flightModesRect.width * 0.5
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                    anchors.top: parent.top
                    anchors.topMargin: flightModesRect.height * 0.05

                    Text{
                        id: flightModesLabelText1
                        anchors.left: parent.left
                        text: "AeroStream"//LocalStrings.getLocalTextValue("powsetting")
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                        color: StyleGlobalConsts.getThemeColor()//"#040404"
                    }
                }
                Label {
                    id: recordOffLiveVideo
                    text: "Record offline Video while streaming."
                    height: contentHeight
                    width: contentWidth
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*1.1//12
                    color: StyleGlobalConsts.getTextPrimaryColor()//"#040404"
                    opacity: 0.5
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                    anchors.top: flightModesLabel1.bottom
                    anchors.topMargin: flightModesRect.height * 0.05
                }
                GCSSwitch{
                    id : enableVideoSave
                    anchors.verticalCenter: recordOffLiveVideo.verticalCenter
                    anchors.left: recordOffLiveVideo.right
                    anchors.topMargin: flightModesRect.height * 0.01
                    anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.03
                    anchors.top: flightModesLabel1.bottom
                    onCheckedChanged: {
                        AeromeghAccountHandler.setIsSaveOfflineVideo(checked)
                    }
                }
                //                Label{
                //                    id: accountSettingsLabel
                //                    anchors.left: parent.left
                //                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                //                    anchors.top: quotaText.bottom
                //                    width: parent.width * 0.5
                //                    height: parent.height * 0.05
                //                    anchors.topMargin: flightModesRect.height * 0.01

                //                    Text{
                //                        id: accountSettingsText
                //                        anchors.verticalCenter: accountSettingsLabel.verticalCenter
                //                        text: "Aeromegh Settings"
                //                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                //                        font.weight: "Bold"
                //                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                //                        color: StyleGlobalConsts.getTextSecondaryColor()
                //                    }
                //                }
            }
        }
        DropShadow {
            id: dropShadowFlightModesRect
            anchors.fill: flightModesRect
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: flightModesRect
        }
    }
}
