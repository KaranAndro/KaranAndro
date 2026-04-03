import QtQuick 2.9
import QtCharts 2.2
import QtGraphicalEffects 1.12
import QtQuick.Particles 2.0
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls.Styles 1.4

import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import SettingsHandlerLib 1.0
import FlightLogsAnalysisLib 1.0
import "../GenericComp"

Rectangle {
    id: parentRect
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color:  StyleGlobalConsts.getBackgroundSecondaryColor()
    objectName:qsTr("FlightStatusLogs")

    property double rollmin_y: 0
    property double rollmax_y: 0
    property double altmin_y: 0
    property double altmax_y: 0
    property double distmin_y: 0
    property double distmax_y: 0
    property double batterymin_y: 0
    property double batterymax_y: 0
    property int count: 0
    property int altIndex: 0
    property string avgAltUnit: SettingsHandler.currentAltUnit

    onFocusChanged: {
        if(focus)
        {
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("flgtStatusLgs"))
            {
                altIndex = 0
                altlineSeries.clear()
                rollLineSeries.clear()
                pitchLineSeries.clear()
                yawLineSeries.clear()
                batteryLineSeries.clear()
                count = FlightLogsAnalysis.getCount() - 1
                rollmax_y = FlightLogsAnalysis.getRollMaxY()
                rollmin_y = FlightLogsAnalysis.getRollMinY()
                distmax_y = FlightLogsAnalysis.getDistMaxY()
                altmax_y = FlightLogsAnalysis.getAltMaxY()
                altmin_y = FlightLogsAnalysis.getAltMinY()
                batterymax_y = FlightLogsAnalysis.getBatteryMaxY()
                batterymin_y = FlightLogsAnalysis.getBatteryMinY()
                logsListView.model = FlightLogsAnalysis.logsList
                mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("flightStatusLogs"))
            }
        }
    }

    Rectangle{
        id: chartRect
        width: parent.width * 0.8821
        height: parent.height * 0.333
        anchors.top: parent.top
        anchors.topMargin: Qt.platform.os == "android" ? parent.height * 0.1 : parent.height * 0.095
        anchors.horizontalCenter: parent.horizontalCenter
        color:  StyleGlobalConsts.getBackgroundSecondaryColor()

        Rectangle {
            id: rollChartRect
            width: parent.width * 0.3314
            height:  parent.height
            anchors.left: parent.left
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            radius: parent.height * 0.03
            ChartView {
                id: rollChartView
                width: parent.width
                height: parent.height * 0.93
                antialiasing: true
                legend.font.pointSize: 11
                legend.labelColor:StyleGlobalConsts.whiteColor()
                backgroundColor: StyleGlobalConsts.getBackgroundPrimaryColor()

                ValueAxis {
                    id: rollAxisY
                    min: rollmin_y
                    max: rollmax_y
                    labelsFont: Qt.font({pointSize:7})
                    titleFont: mainWindowWithStackView.aeroGCSDefaultFonts
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: true
                    color: StyleGlobalConsts.getTransparentColor()
                }

                ValueAxis {
                    id: rollAxisX
                    min: 0
                    max: count
                    labelsFont: Qt.font({pointSize:7})
                    titleFont: mainWindowWithStackView.aeroGCSDefaultFonts
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: false
                    color: StyleGlobalConsts.whiteColor()
                }

                LineSeries {
                    id: rollLineSeries
                    name: LocalStrings.getLocalTextValue("roll")
                    axisX: rollAxisX
                    axisY: rollAxisY
                    width: 3
                    color: "#209FDF"
                }
                LineSeries {
                    id: pitchLineSeries
                    name: LocalStrings.getLocalTextValue("pitch")
                    width: 3
                    color: "#99CA53"
                }
                LineSeries {
                    id: yawLineSeries
                    name: LocalStrings.getLocalTextValue("yaw")
                    width: 3
                    color: "#F6A625"
                }
            }
            Label{
                id: rollPitchYawUnit
                text: LocalStrings.getLocalTextValue("rollPitchYawUnit")
                anchors.bottom: rollChartView.bottom
                anchors.horizontalCenter: rollChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }
        }


        Rectangle{
            id: altChartRect
            width: parent.width * 0.3314
            height:  parent.height
            anchors.horizontalCenter: parent.horizontalCenter
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            radius: parent.height * 0.03

            ChartView {
                id: altChartView
                width: parent.width
                height:  parent.height * 0.93
                antialiasing: true
                legend.font.pointSize: 11
                legend.labelColor:StyleGlobalConsts.whiteColor()
                backgroundColor: StyleGlobalConsts.getBackgroundPrimaryColor()


                ValueAxis {
                    id: altAxisY
                    min: altmin_y
                    max: altmax_y
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: true
                    color: StyleGlobalConsts.getTransparentColor()
                }

                ValueAxis {
                    id: altAxisX
                    min: 0
                    max: count
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: false
                    color: StyleGlobalConsts.whiteColor()
                }

                LineSeries {
                    id: altlineSeries
                    name: LocalStrings.getLocalTextValue("alt")
                    axisX: altAxisX
                    axisY: altAxisY
                    width: 3
                    color: "#87B8FF"
                }
                Timer{
                    id: altChartUpdater
                    running: true
                    repeat: true
                    interval: 10
                    onTriggered: FlightLogsAnalysis.emitAltSignal()
                }
            }
            Label{
                id: altUnit
                text: LocalStrings.getLocalTextValue("altUnit") + "(" + avgAltUnit + ")"
                anchors.bottom: altChartView.bottom
                anchors.horizontalCenter: altChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }
        }

        Rectangle{
            id: batteryChartRect
            width: parent.width * 0.3314
            height:  parent.height
            anchors.right: parent.right
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            radius: parent.height * 0.03

            ChartView {
                id: batteryChartView
                width: parent.width
                height:  parent.height * 0.93
                antialiasing: true
                legend.font.pointSize: 11
                legend.labelColor:StyleGlobalConsts.whiteColor()
                backgroundColor: StyleGlobalConsts.getBackgroundPrimaryColor()


                ValueAxis {
                    id: batteryAxisY
                    min: batterymin_y
                    max: batterymax_y
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: true
                    color: StyleGlobalConsts.getTransparentColor()
                }

                ValueAxis {
                    id: batteryAxisX
                    min: 0
                    max: distmax_y
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: false
                    color: StyleGlobalConsts.whiteColor()
                }

                LineSeries {
                    id: batteryLineSeries
                    name: LocalStrings.getLocalTextValue("distanceBattery")
                    axisX: batteryAxisX
                    axisY: batteryAxisY
                    width: 3
                    color: "#FAFF00"
                }
            }
            Label{
                id: batteryUnit
                text: LocalStrings.getLocalTextValue("batteryUnit")
                anchors.bottom: batteryChartView.bottom
                anchors.horizontalCenter: batteryChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }
        }
    }

    Rectangle{
        id: logsRect
        width: parent.width * 0.8821
        height: parent.height * 0.5675
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        color:  StyleGlobalConsts.getBackgroundPrimaryColor()

        Component{
            id: logsDelegate

            Rectangle{
                id: viewListRect
                width: logsRect.width
                height: logsRect.height * 0.1176
                anchors.horizontalCenter: parent.horizontalCenter
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                GCSSeperator {
                    id: seperator1
                    width: parentRect.width
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Rectangle{
                    id: timeValueRect
                    width: viewListRect.width * 0.12
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: viewListRect.left
                    anchors.leftMargin: parent.width*0.05
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: timeValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[12]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }


                Rectangle{
                    id: rollValueRect
                    width: viewListRect.width * 0.25
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: timeValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: rollValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[7] + "," + model.modelData.split(',')[6] + "," + model.modelData.split(',')[10]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id: altValueRect
                    width: viewListRect.width * 0.1
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: rollValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: altValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[0]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id: speedValueRect
                    width: viewListRect.width * 0.1
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: altValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                    Label{
                        id: speedValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[9]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id: latValueRect
                    width: viewListRect.width * 0.14
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: speedValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: latValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[3]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id: lonValueRect
                    width: viewListRect.width * 0.14
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: latValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: lonValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[4]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id: batteryValueRect
                    width: viewListRect.width * 0.06
                    height: viewListRect * height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: lonValueRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: batteryValueLabel
                        width: parent.width
                        height: parent.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text:  model.modelData.split(',')[1]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
            }
        }

        Rectangle{
            id : logsHeaderRect
            width: parent.width
            height: parent.height * 0.086
            anchors.left: parent.left
            anchors.top: logsRect.top
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            Rectangle{
                id : timeLabelRect
                width: logsHeaderRect.width * 0.12
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.028
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: timeNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.2
                    text:LocalStrings.getLocalTextValue("time")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : rollLabelRect
                width: logsHeaderRect.width * 0.247
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: timeLabelRect.right
                anchors.leftMargin: parent.width * 0.023
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: rollNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: LocalStrings.getLocalTextValue("rollPitchYaw")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : altLabelRect
                width: logsHeaderRect.width * 0.1
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: rollLabelRect.right
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: altNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: LocalStrings.getLocalTextValue("alt")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : speedLabelRect
                width: logsHeaderRect.width * 0.1
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: altLabelRect.right
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: speedNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: LocalStrings.getLocalTextValue("speed")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : latLabelRect
                width: logsHeaderRect.width * 0.14
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: speedLabelRect.right
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: latNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:LocalStrings.getLocalTextValue("lat")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : lonLabelRect
                width: logsHeaderRect.width * 0.14
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: latLabelRect.right
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: lonNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:LocalStrings.getLocalTextValue("long")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : batteryLabelRect
                width: logsHeaderRect.width * 0.06
                height: logsHeaderRect.height
                anchors.top: logsHeaderRect.top
                anchors.left: lonLabelRect.right
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                Label{
                    id: batteryNameLabel
                    height: parent.height
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: LocalStrings.getLocalTextValue("batteryv")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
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

    Connections{
        target: FlightLogsAnalysis
        onAltDataUpdate:{
            if(altIndex < count){
                altlineSeries.append(altIndex,FlightLogsAnalysis.getAltChartData(altIndex))
                rollLineSeries.append(altIndex,FlightLogsAnalysis.getRollChartData(altIndex))
                pitchLineSeries.append(altIndex,FlightLogsAnalysis.getPitchChartData(altIndex))
                yawLineSeries.append(altIndex,FlightLogsAnalysis.getYawChartData(altIndex))
                batteryLineSeries.append(FlightLogsAnalysis.getDistanceChartData(altIndex),FlightLogsAnalysis.getBatteryChartData(altIndex))
                altIndex++
            }
        }
    }
}
