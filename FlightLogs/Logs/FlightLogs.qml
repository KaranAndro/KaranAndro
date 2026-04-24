import QtQuick 2.12
import QtCharts 2.2
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Particles 2.0
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls.Styles 1.4

import FlightLogsLib 1.0
import FlightLogsDownloadLib 1.0
import SelectPlanBackendLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../GenericComp"
import "../../"
import "../"
import "../../FlightLogs/Logs"

Rectangle{
    id: parentRect
    visible:true
    width:StyleGlobalConsts.windowWidth()*1.02
    height:StyleGlobalConsts.windowHeight()*0.99
    anchors.horizontalCenter:   parent.horizontalCenter
    anchors.bottom:  parent.bottom
    color: StyleGlobalConsts.getBackgroundSecondaryColor()
    objectName:LocalStrings.getLocalLogsTextValue("flightLogs")

    property string fc: ""
    property string uuid: ""

    Connections{
        target: FlightLogsDownload
        onFileLogsSaved:{
            if(MainWindowGlobalContext.getAndroidFlagStatus() === 1){
                fileSavedMessage.messageDescription = LocalStrings.getLocalTextValue("fileSaveMsg")
            }
            else{
                fileSavedMessage.messageDescription = LocalStrings.getLocalTextValue("flightLogsFileDownld")
            }
            fileSavedMessage.show()
        }
    }

    MessageBox{
        id: fileSavedMessage
        messageDetails:  LocalStrings.getLocalTextValue("no")
        onOkButtonClickSignal: {
            fileSavedMessage.hide()
        }
    }

    onFocusChanged: {
        if(focus && getCurrentViewName() === LocalStrings.getLocalLogsTextValue("flightLogs")){
            logsListView.model = FlightLogs.logsList
            fc = FlightLogs.getFileCount()
            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("flightLogs"))
        }

    }

    Rectangle{
        id: navBar
        width: mainWindowWithStackView.navBar.width
        height: mainWindowWithStackView.navBar.height
    }

    Rectangle{
        id: logsRect
        width: parent.width * 0.90
        height: parent.height * 0.93
        anchors.bottom: parent.bottom
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.horizontalCenter:   parent.horizontalCenter
        Component{
            id: logsDelegate

            Rectangle{
                id: viewListRect
                width: logsRect.width
                height: logsRect.height * 0.08
                anchors.horizontalCenter: parent.horizontalCenter
                property int ind: index
                property bool current: ListView.isCurrentItem
                property bool focused: ListView.view.activeFocus
                color: StyleGlobalConsts.getBackgroundPrimaryColor()

                Rectangle{
                    id: timeValueRect
                    width: viewListRect.width * 0.25
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: viewListRect.left

                    Label{
                        id: timeValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.14
                        text:  model.modelData.split(',')[2]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }


                Rectangle{
                    id: typeValueRect
                    width: viewListRect.width * 0.2
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: timeValueRect.right

                    Label{
                        id: typeValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[3]
                        anchors.leftMargin: parent.width*0.137
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Rectangle{
                    id: detailsValueRect
                    width: viewListRect.width * 0.35
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: typeValueRect.right

                    Label{
                        id: detailsValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[0]
                        anchors.leftMargin: parent.width*0.148
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }
                Rectangle{
                    id: replayFlightLogsRect
                    width: viewListRect.width  * 0.15
                    height: viewListRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: parent.width * 0.064
                     anchors.right: detailsValueRect.right
                    color:StyleGlobalConsts.getTransparentColor()
                    Image {
                        id: replayFlightLogsIcon
                        source: "qrc:/Assets/replay.png"
                        height: parent.height * 0.3
                        width: parent.width * 0.3
                        anchors.right: parent.right
                        anchors.rightMargin:  parent.width * 0.09
                        anchors.verticalCenter: parent.verticalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        MouseArea{
                            id :replayMouseArea
                            anchors.fill:parent
                            onClicked: {
                                replayScreenFlag = true
                                logsListView.currentIndex = ind
                                FlightLogs.setFileIndex(ind);
                                SelectPlanBackend.setPlanName("AeroGCSWorkspace/"+  model.modelData.split(',')[5]);
                                mainStackView.push(mainStackView.flightLogsAnalysis)
                            }
                        }
                    }
                }


                Rectangle{
                    id: downloadFlightLogsRect
                    width: viewListRect.width  * 0.15
                    height: viewListRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: detailsValueRect.right
                    color:StyleGlobalConsts.getTransparentColor()
                    Image {
                        id: downloadFlightLogsIcon
                        source: "qrc:/assets/HellaGCSTheme/download.png"
                        height: parent.height * 0.3
                        width: parent.width * 0.3
                        anchors.right: parent.right
                        anchors.rightMargin:  parent.width * 0.09
                        anchors.verticalCenter: parent.verticalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                        MouseArea{
                            id :downloadMouseArea
                            anchors.fill:parent
                            onClicked: {
                                uuid = model.modelData.split(',')[1]
                                if(MainWindowGlobalContext.getAndroidFlagStatus() === 1){
                                    FlightLogsDownload.setFilePath1("",uuid)
                                }
                                else{
                                    fileDialog1.open()
                                }
                            }

                            FileDialog{
                                id: fileDialog1
                                selectFolder: true
                                onAccepted: {
                                    FlightLogsDownload.setFilePath1(Lists.getJSONFile(fileDialog1.folder),uuid)
                                    fileDialog1.close()
                                }
                            }
                        }
                    }
                }

                MouseArea{
                    id: logsMouseArea
                    height: viewListRect.height
                    width: viewListRect.width * 0.7
                    onClicked: {
                        replayScreenFlag = false
                        logsListView.currentIndex = ind
                        FlightLogs.setFileIndex(ind);
                        SelectPlanBackend.setPlanName("AeroGCSWorkspace/"+  model.modelData.split(',')[5]);
                        mainStackView.push(mainStackView.flightLogsAnalysis)
                    }
                }
                GCSSeperator {
                    width: logsRect.width
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                }
            }
        }

        Rectangle{
            id : logsHeaderRect
            height: parent.height * 0.050
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logsRect.top
            color: StyleGlobalConsts.getGenericComponentColor()

            Rectangle{
                id : timeLabelRect
                width: logsHeaderRect.width * 0.18
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: parent.left
                color: StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: timeNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.28
                    text:LocalStrings.getLocalTextValue("starttime")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color:StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : typeLabelRect
                width: logsHeaderRect.width * 0.22
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: timeLabelRect.right
                color:StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: typeNameLabel
                    anchors.left: parent.left
                    anchors.leftMargin: typeLabelRect.width * 0.55
                    text: LocalStrings.getLocalTextValue("endtime")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  typeLabelRect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : detailsLabelRect
                width: logsHeaderRect.width * 0.2
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: typeLabelRect.right
                color: StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: detailsNameLabel
                    anchors.left: parent.left
                    anchors.leftMargin: detailsLabelRect.width * 0.8
                    text: LocalStrings.getLocalTextValue("drone")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  detailsLabelRect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : replayLabelRect
                width: logsHeaderRect.width * 0.2
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: detailsLabelRect.right
                color: StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: replayNameLabel
                    anchors.left: parent.left
                    anchors.leftMargin: replayLabelRect.width * 0.75
                    text: LocalStrings.getLocalTextValue("replay")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  replayLabelRect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }



            Rectangle{
                id : downloadRect
                width: logsHeaderRect.width * 0.2
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: replayLabelRect.right
                color: StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: downloadLabel
                    anchors.left: parent.left
                    anchors.leftMargin: downloadRect.width * 0.5
                    text: LocalStrings.getLocalTextValue("download")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  downloadRect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color:StyleGlobalConsts.getTextPrimaryColor()

                }
            }
        }
        ListView{
            id: logsListView
            anchors.top: logsHeaderRect.bottom
            anchors.left: parent.left
            height: parent.height * 0.9
            width: logsRect.width
            delegate: logsDelegate
            clip: true
        }
    }
}

