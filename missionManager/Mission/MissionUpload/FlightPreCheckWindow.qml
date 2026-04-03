import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1

import StyleGlobalConstsLib 1.0
import UIUpdaterLib 1.0
import FlightStatesticsLib 1.0
import WeatherForcastLib 1.0
import LocalStringsLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"

Dialog{
    id: flightPrechecks
    width: Qt.platform.os == "android" ?StyleGlobalConsts.windowWidth() * 0.35 :StyleGlobalConsts.windowWidth() * 0.30
    height: Qt.platform.os == "android" ?StyleGlobalConsts.windowHeight() * 0.7:StyleGlobalConsts.windowHeight() * 0.5
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    anchors.centerIn: ApplicationWindow.overlay
    property bool crossed: false
    property string messageTitle: LocalStrings.getLocalTextValue("flgtPrechks")
    property alias listView: listView
    x: (Screen.width / 2) - (width / 2)
    y : (Screen.height / 2) - (height / 2)
    visible: false
    property string t: LocalStrings.getLocalTextValue("flgtPrecheck")
    property double counter;
    property var timerUpdate: timerLiveUpdate

    signal clickConfirm();
    signal clickCancel();

    background: Rectangle
    {
        color :StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: 7
    }

    Timer{
        id: timerLiveUpdate
        interval: 1000
        running: false
        repeat: true
        onTriggered: {
            if(counter === 0)
            {
                contactModel.setProperty(0,"val",UIUpdater.getGPSVelocityValue().toLocaleString()+ " GPS");
                ( UIUpdater.getGPSVelocityValue() < 0)  ? contactModel.setProperty(0,"ischecked",false) : contactModel.setProperty(0,"ischecked",true)

            }
            if(counter === 1)
            {
                contactModel.setProperty(1,"val",UIUpdater.getGPSSatelliteVisibleValue().toLocaleString()+ " Sats");
                ( UIUpdater.getGPSSatelliteVisibleValue() < 3)  ? contactModel.setProperty(1,"ischecked",false) : contactModel.setProperty(1,"ischecked",true)

            }
            else if(counter === 2)
            {
                contactModel.setProperty(2,"val",UIUpdater.getSystemBatteryVoltage().toFixed(2).toLocaleString()+" V");
                ( UIUpdater.getYawValue() === 0)  ? contactModel.setProperty(2,"ischecked",false) : contactModel.setProperty(2,"ischecked",true)

            }
            else if(counter === 3)
            {
                contactModel.setProperty(3,"val",FlightStatestics.getFlightCurrentAltitude().toFixed(2).toLocaleString()+" m");
                ( FlightStatestics.getFlightCurrentAltitude() > 0)  ? contactModel.setProperty(3,"ischecked",false) : contactModel.setProperty(3,"ischecked",true)

            }
            else if(counter === 4)
            {
                contactModel.setProperty(4,"val",UIUpdater.getCustomeMode());
                ( UIUpdater.getCustomeMode() >= 20)  ? contactModel.setProperty(4,"ischecked",false) : contactModel.setProperty(4,"ischecked",true)

            }
            else if(counter === 5)
            {
                contactModel.setProperty(5,"val", WeatherForcast.getTemp().toFixed(2));
                ( WeatherForcast.getTemp() > 45)  ? contactModel.setProperty(5,"ischecked",false) : contactModel.setProperty(5,"ischecked",true)

            }

            else if(counter === 6)
            {
                contactModel.setProperty(6,"val", WeatherForcast.getCloudliness());
                (WeatherForcast.getCloudliness() !== 0) ? contactModel.setProperty(6,"ischecked",false) : contactModel.setProperty(6,"ischecked",true)

            }
            else if(counter === 7)
            {
                contactModel.setProperty(7,"val", WeatherForcast.getWindSpeed()+ " m/s");
                ( WeatherForcast.getWindSpeed() >= 3)  ? contactModel.setProperty(7,"ischecked",false) : contactModel.setProperty(7,"ischecked",true)
                timerLiveUpdate.stop()
                counter = 0

            }
            counter++
        }
    }

    ListModel {
        id:contactModel
        ListElement {
            descript: "GPS Velocity"
            val : ""
            stats  : " >= 0"
            rowBgColor :  "#50FF0000"
           ischecked : false
        }

        ListElement {
            descript: "GPS Satelite Count"
            val : ""
            stats  : " >= 3"
            rowBgColor  : "#5000FF00"
            ischecked : false
        }
        ListElement {
            descript: "Battery Level"
            val : ""
            stats  : " >= 30%"
            rowBgColor  : "#5000FFFF"
            ischecked : false
        }

        ListElement {
            descript: "Check Current Altitude"
            val : ""
            stats  : " == 0"
            rowBgColor  :"#50FF00FF"
            ischecked : false
        }

        ListElement {
            descript: "Current Mode"
            val : ""
            stats  : ""
            rowBgColor  :"#50FF00FF"
            ischecked : false
        }

        ListElement {
            descript: "Current Temperature"
            val : ""
            stats  : " <=45"
            rowBgColor  :"#50FF00FF"
            ischecked : false
        }

        ListElement {
            descript: "Possibility of Precipitation"
            val : ""
            stats  : " ==0"
            rowBgColor  :"#50FF00FF"
            ischecked : false
        }

        ListElement {
            descript: "Current Wind Speed"
            val : ""
            stats  : " <=3"
            rowBgColor  :"#50FF00FF"
            ischecked : false
        }
    }

    ListModel {
        id:listmodelTemp
        ListElement {
            descript: "GPS Velocity"
            val : ""
            stats  : " >= 0"
            rowBgColor :  "#50FF0000"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "GPS Satelite Count"
            val : ""
            stats  : " >= 3"
            rowBgColor  : "#5000FF00"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Battery Level"
            val : ""
            stats  : " >= 30%"
            rowBgColor  : "#5000FFFF"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Check Current Altitude"
            val : ""
            stats  : " == 0"
            rowBgColor  :"#50FF00FF"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Current Mode"
            val : ""
            stats  : ""
            rowBgColor  :"#50FF00FF"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Current Temperature"
            val : ""
            stats  : " <=45"
            rowBgColor  :"#50FF00FF"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Possibility of Precipitation"
            val : ""
            stats  : " ==0"
            rowBgColor  :"#50FF00FF"
            ischecked : false
            isCrossed : false
        }

        ListElement {
            descript: "Current Wind Speed"
            val : ""
            stats  : " <=3"
            rowBgColor  :"#50FF00FF"
            ischecked : false
            isCrossed : false
        }
    }
    Rectangle {
        id: listViewRectangle
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width
        height: parent.height*0.90
        radius: 7
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        Rectangle{
            id: messageTitleRect
            height: messageTitleText.height
            width: messageTitleText.width
            anchors.top: parent.top
            anchors.topMargin: messageTitleRect.height * 0.4
            anchors.left: dividerLineRectangle.left
            anchors.leftMargin: parent.height * 0.08
            radius: 7
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Text {
                id: messageTitleText
                text: messageTitle
                width: contentWidth
                height: contentHeight
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                font.weight: "DemiBold"
                font.letterSpacing: 1
                anchors.left: messageTitleRect.left
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }

        Rectangle{
            id : dividerLineRectangle
            width: flightPrechecks.width
            height: 1
            radius: 2
            color: "#9D9D9D"
            anchors.top: messageTitleRect.bottom
            anchors.topMargin: messageTitleRect.height * 0.8
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Rectangle{
            id: listVRectangleiewRect
            height: parent.height*0.75
            width: parent.width*0.87
            anchors.horizontalCenter:parent.horizontalCenter
            anchors.top: dividerLineRectangle.bottom
            anchors.topMargin: 9
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            Component {
                id: precheckDelegate
                Item {
                    id : precheckItem
                    width:  parent.width
                    height: listVRectangleiewRect.height*0.11

                    Rectangle{
                        id:outerRect
                        anchors.centerIn: parent
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        width:  parent.width
                        height: parent.height
                        radius: 5;
                        Rectangle{
                            id:checkBoxRect
                            width: parent.width*0.10
                            height: parent.height
                            anchors.left: outerRect.left
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            Image {
                                id: checkIcon
                                source: "qrc:/assets/HellaGCSTheme/CheckCircle.png"
                                height: parent.height * 0.55
                                width: parent.width * 0.55
                                anchors.left: parent.left
                                anchors.leftMargin:  parent.width * 0.07
                                anchors.verticalCenter: parent.verticalCenter
                                smooth: true
                                fillMode: Image.PreserveAspectFit
                                visible: ischecked
                            }
                        }
                        Rectangle{
                            id:descRect
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            width: parent.width*0.64
                            height: parent.height
                            anchors.left: checkBoxRect.right
                            Text
                            {
                                id: descText
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.weight: "DemiBold"
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                font.letterSpacing: 1
                                text: descript
                                color: StyleGlobalConsts.getTextPrimaryColor()
                            }
                        }
                        Rectangle{
                            id:currentValRect
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            height: parent.height
                            anchors.left: descRect.right
                            anchors.right: outerRect.right
                            Text
                            {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.weight: "DemiBold"
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                font.letterSpacing: 1
                                color: StyleGlobalConsts.getTextPrimaryColor()
                                text: val
                            }
                        }
                    }
                }
            }

            Component {
                id: listTitleDelegate
                Item {
                    width:  parent.width
                    height: 40
                    Rectangle{
                        width:  parent.width
                        height: 40
                        radius: 5;
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        Column {
                            id : col1
                            width: 80
                            Row {
                                x : parent.x+10
                                y : parent.y+10
                                Text { text: LocalStrings.getLocalTextValue("desc")}
                            }
                        }
                        Column {
                            id : col2
                            width: 80
                            x:col1.x+col1.width+100
                            Row {
                                Text { text: LocalStrings.getLocalTextValue("val")}
                            }
                        }
                        Column {
                            id : col3
                            width: 80
                            x:col2.x+col2.width+100
                            Row {
                                Text { text: LocalStrings.getLocalTextValue("stat")}
                            }
                        }
                    }
                }
            }

            Component{
                id : listViewHighlightBar
                Rectangle{
                    x: listView.currentItem.x-10;
                    y: listView.currentItem.y-10;
                    height: 40
                    Behavior on y { SpringAnimation { spring: 2; damping: 0.1 }}
                    radius: 5;
                }
            }

            ListView {
                id: listView
                width: parent.width
                height: parent.height
                anchors.horizontalCenter:parent.horizontalCenter
                flickableDirection: Flickable.VerticalFlick
                model: contactModel
                delegate: precheckDelegate
                anchors.topMargin: 2
                highlightFollowsCurrentItem: false
                focus: true
                spacing: 0
            }
        }
        Rectangle{
            id: flightApprovedRect
            width: parent.width * 0.87
            height: parent.height*0.1
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: listVRectangleiewRect.bottom
            anchors.topMargin: - flightApprovedRect.height * 0.01
            radius: 7
            color: StyleGlobalConsts.getBackgroundPrimaryColor()


            GenericRoundButton{
                id: cancelButton
                anchors.right: confirmButton.left
                anchors.rightMargin: parent.width *0.095
                visible: true
                isActive: true
                anchors.top: parent.top
                textBtn:LocalStrings.getLocalTextValue("cancel")
                onClicked: {
                    flightPrechecks.clickCancel()
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("preChkCncl"))
                }
            }

            GenericRoundButton{
                id: confirmButton
                visible:  true
                isActive: true
                anchors.top: parent.top
                anchors.right: flightApprovedRect.right
                textBtn: qsTr("Takeoff")
                onClicked: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("preChkTkof"))
                    GCSLogs.i(t,"batry Lvl: "+UIUpdater.getSystemBatteryVoltage().toFixed(2).toLocaleString()+" V" +
                              " Curr Alt: "+FlightStatestics.getFlightCurrentAltitude().toFixed(2).toLocaleString()+" m"+
                              " Curr mod: "+UIUpdater.getCustomeMode()+
                              " Curr Temp: "+WeatherForcast.getTemp().toFixed(2)+
                              " Posblty Precipi: "+WeatherForcast.getCloudliness())
                    flightPrechecks.clickConfirm()           
                }
            }
        }
    }

    function hide()
    {
        flightPrechecks.visible = false
    }

    function show()
    {
        contactModel.clear()
        contactModel.append(listmodelTemp.get(0))
        contactModel.append(listmodelTemp.get(1))
        contactModel.append(listmodelTemp.get(2))
        contactModel.append(listmodelTemp.get(3))
        contactModel.append(listmodelTemp.get(4))
        contactModel.append(listmodelTemp.get(5))
        contactModel.append(listmodelTemp.get(6))
        contactModel.append(listmodelTemp.get(7))
        flightPrechecks.counter = 0
        flightPrechecks.timerUpdate.start()
        flightPrechecks.visible = true
        cancelButton.setActive(false)
    }
}
