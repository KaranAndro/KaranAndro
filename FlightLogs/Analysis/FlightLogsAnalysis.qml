import QtQuick 2.9
import QtQuick.Controls.Styles 1.4
import QtQuick 2.14
import QtMultimedia 5.14
import QtQuick.Controls 2.14
import QtCharts 2.2
import QtGraphicalEffects 1.12
import QtQuick.Particles 2.0
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2

import LocalStringsLib 1.0
import FlightLogsAnalysisLib 1.0
import StyleGlobalConstsLib 1.0
import SelectPlanBackendLib 1.0
import SettingsHandlerLib 1.0
import FlightLogsLib 1.0
import LiveTrackerLib 1.0
import "../../GenericComp"

Rectangle {
    id: parentRect
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color:  StyleGlobalConsts.getBackgroundSecondaryColor()
    objectName:LocalStrings.getLocalTextValue("flightLogsAnalysis")
    property string titleName: ""
    property string planName: ""
    property string projectName: ""
    property string dateCreated: ""
    property string duration: ""
    property string flightID: ""
    property string startTime: ""
    property string endTime: ""
    property string avgAlt: ""
    property string avgSpeed: ""
    property real altIndex: 0
    property int count: 0
    property double altmin_y: 0
    property double altmax_y: 0
    property double speedmin_y: 0
    property double speedmax_y: 0
    property double batterymin_y: 0
    property double batterymax_y: 0
    property alias videoSource: videoOutput.source
    property string myVideoUrl: ""; //SettingsHandler.findVideo(startTimeValueLabel.text, dateNameValueLabel.text)
    property string myImageUrl: "";
    property bool flightDataVisible: true
    // property bool resizeFlag: false

   // property bool isFullscreen: false
    property bool videoEnded: false

    property string avgAltUnit: SettingsHandler.currentAltUnit
    property string  speedUnits: SettingsHandler.currentSpeedUnit

    onFocusChanged: {
        if(focus)
        {
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("flightLogsAnalysis"))
            {
                altIndex = 0
                altlineSeries.clear()
                speedLineSeries.clear()
                batteryLineSeries.clear()
                var temp_str1 = SelectPlanBackend.getPlanName()
                FlightLogsAnalysis.parseFile()
                var temp_str2 = temp_str1.split("/")
                planName = temp_str2[1]
                dateCreated = FlightLogsAnalysis.getDate()
                duration = FlightLogsAnalysis.getDuration()
                var temp_str3 = FlightLogs.getLogsList()
                var temp_str4 = temp_str3.split(",")
                startTime =  FlightLogs.getTime(temp_str4[2])
                flightID = temp_str4[1]
                titleName = "Plan: " + planName + " | Fly On Date: " + dateCreated
                myVideoUrl = SettingsHandler.findVideo(LiveTracker.getOutputFilePath() + planName + "_" + flightID + ".mp4")//LiveTracker.getOutputFilePath())
                imageViewer.source =SettingsHandler.findImage(LiveTracker.getOutputFilePath() + planName + "_" + flightID + ".png");
                  //console.log("Image URL:", SettingsHandler.findImage(LiveTracker.getOutputFilePath() + planName + "_" + flightID + ".png"));
                console.log("Flight Idd palns",flightID)
                startTime =  FlightLogs.getTime(temp_str4[2])
                endTime = FlightLogs.getTime(temp_str4[3])
                count = FlightLogsAnalysis.getCount() - 1
                altmax_y = FlightLogsAnalysis.getAltMaxY()
                altmin_y = FlightLogsAnalysis.getAltMinY()
                speedmax_y = FlightLogsAnalysis.getSpeedMaxY()
                speedmin_y = FlightLogsAnalysis.getSpeedMinY()
                batterymax_y = FlightLogsAnalysis.getBatteryMaxY()
                batterymin_y = FlightLogsAnalysis.getBatteryMinY()
                avgAlt = FlightLogsAnalysis.getAvgAltitude()
                avgSpeed = FlightLogsAnalysis.getAvgSpeed()
                logsListView.model = FlightLogsAnalysis.dataList
                mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("flightLogsAnalysis"))
                altChartUpdater.start()
                videoSlider.value = 0
                currentMinute.text = "0.00"
                if(replayScreenFlag === false)
                 smallVideoScreen()
                else
                 fullVideoScreen()
                mediaPlayer.seek(0)
                imagePaus()
                videoEnded = true
            }
        }
    }


    function smallVideoScreen(){
        flightDataVisible = true
        resizeFlag = false
        replayScreenFlag = false
        mainRect.width = parentRect.width * 0.8822
        mainRect.height = parentRect.height * 0.8795
        mainRect.anchors.top = parentRect.top
        mainRect.anchors.topMargin = parentRect.width * 0.048
        videoDetaiRect.width = detailsRect.width * 0.5
        videoDetaiRect.height = detailsRect.height * 1.5
        videoDetaiRect.anchors.top = detailsRect.bottom
        videoDetaiRect.anchors.topMargin = mainRect.height * 0.005
        videoDetaiRect.anchors.right = mainRect.right
        videoOutput.anchors.fill = videoDetaiRect
        videoOutput.fillMode = VideoOutput.PreserveAspectCrop
        vDetaiRect.width = videoDetaiRect.width
        vDetaiRect.height = videoDetaiRect.height * 0.16
        vDetaiRect.anchors.top = videoDetaiRect.bottom
        vDetaiRect.anchors.left = videoDetaiRect.left
        screenResizeIcon.anchors.right = vDetaiRect.right
        screenResizeIcon.anchors.rightMargin = -(vDetaiRect.width * 0.145)
    }

    function fullVideoScreen(){
        flightDataVisible = false
        resizeFlag = true
        replayScreenFlag = true
        mainRect.width = parentRect.width
        mainRect.height = parentRect.height * 0.88
        videoDetaiRect.width = mainRect.width
        videoDetaiRect.height = mainRect.height
        mainRect.anchors.top = parentRect.top
        mainRect.anchors.topMargin = 0
        videoDetaiRect.anchors.top = headerRect.bottom
        videoDetaiRect.anchors.topMargin = 0
        videoOutput.anchors.fill = videoDetaiRect
        videoOutput.fillMode = VideoOutput.PreserveAspectCrop
        vDetaiRect.width = videoDetaiRect.width
        vDetaiRect.height = videoDetaiRect.height * 0.08
        vDetaiRect.anchors.top = videoDetaiRect.bottom
        vDetaiRect.anchors.left = videoDetaiRect.left
        vDetaiRect.anchors.leftMargin = 0
        screenResizeIcon.anchors.right = vDetaiRect.right
        screenResizeIcon.anchors.rightMargin = -(vDetaiRect.width * 0.18)

    }

  function imagePaus(){
      if (resizeFlag === false) {
          playPauseIcon.anchors.left = vDetaiRect.left
          playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.11)
          currentTimeRow.anchors.left = playPauseIcon.right
          currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.12)
      }
      else{
          playPauseIcon.anchors.left = vDetaiRect.left
          playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.145)
          currentTimeRow.anchors.left = playPauseIcon.right
          currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.15)

      }
      playPauseIcon.width = vDetaiRect.width * 0.34
      playPauseIcon.height = vDetaiRect.height * 0.34
      playPauseIcon.source = "qrc:/Assets/videoPause.png"
      mediaPlayer.pause()
  }


    function imagePlayPause() {
        if (mediaPlayer.playbackState === MediaPlayer.PlayingState) {
            if (resizeFlag === false) {
                playPauseIcon.anchors.left = vDetaiRect.left
                playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.11)
                currentTimeRow.anchors.left = playPauseIcon.right
                currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.12)
            }
            else{
                playPauseIcon.anchors.left = vDetaiRect.left
                playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.145)
                currentTimeRow.anchors.left = playPauseIcon.right
                currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.15)

            }
            playPauseIcon.width = vDetaiRect.width * 0.34
            playPauseIcon.height = vDetaiRect.height * 0.34
            playPauseIcon.source = "qrc:/Assets/videoPause.png"
            mediaPlayer.pause()
        } else {
            if (resizeFlag === false) {
                playPauseIcon.anchors.left = vDetaiRect.left
                playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.147)
                currentTimeRow.anchors.left = playPauseIcon.right
                currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.143)
            }
            else{

                playPauseIcon.anchors.left = vDetaiRect.left
                playPauseIcon.anchors.leftMargin = -(vDetaiRect.width * 0.175)
                currentTimeRow.anchors.left = playPauseIcon.right
                currentTimeRow.anchors.leftMargin = -(vDetaiRect.width * 0.18)
            }
            playPauseIcon.width = vDetaiRect.width * 0.4
            playPauseIcon.height = vDetaiRect.height * 0.4
            playPauseIcon.source = "qrc:/Assets/videoPlay.png"
            mediaPlayer.play()
        }
    }


    Rectangle{
        id: mainRect
        width: parent.width * 0.8822
        height: parent.height * 0.8795
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.width * 0.048
        color:  StyleGlobalConsts.getTransparentColor()
        radius: parent.height * 0.01
        ScrollView {
            anchors.fill: parent
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff

            Flickable {
                contentHeight: resizeFlag === false ? StyleGlobalConsts.getCameraScrollViewHeight() * 0.34 : 0

        Rectangle{
            id: headerRect
            width: mainRect.width
            height: mainRect.height * 0.058
            color:  StyleGlobalConsts.getGenericComponentColor()
            radius: mainRect.height * 0.01
            Label{
                id: headerLabel
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.25
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.037
                text: qsTr(titleName)
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getAboutTextPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }

            Image {
                id: moreReplayIcon
                visible: flightDataVisible
                width: parent.width * 0.45
                height: parent.height * 0.45
                anchors.right: parent.right
                anchors.rightMargin: -(parent.width * 0.18)
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: "qrc:/Assets/replay.png"
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                         fullVideoScreen()
                    }
                }
            }

            GenericRoundButton{
                id: viewDetailsButton
                visible: false
                height: parent.height * 0.58
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.037
                anchors.verticalCenter: parent.verticalCenter
                textBtn:LocalStrings.getLocalTextValue("viewDetails")
                onClicked: {
                    mainStackView.push(mainStackView.flightStatusLogs)
                }
            }
        }

        Rectangle{
            id: detailsRect
            width: mainRect.width
            height: mainRect.height * 0.28
            anchors.top: headerRect.bottom
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            Label{
                id: moreDetailsLabel
                visible: flightDataVisible
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.07
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.06
                text:LocalStrings.getLocalTextValue("moreDetails")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getThemeColor()
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                        mainStackView.push(mainStackView.flightStatusLogs)
                    }
                }
            }
            GCSSeperator {
                id: moreDetailSep
                visible: flightDataVisible
                width: moreDetailsLabel.width
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.06
                height: parent.height * 0.005
                anchors.top: moreDetailsLabel.bottom
                color: StyleGlobalConsts.getThemeColor()
                opacity: 1.0
            }

            Image {
                id: moreDetailsIcon
                visible: flightDataVisible
                width: parent.width * 0.05
                height: parent.height * 0.05
                anchors.left: moreDetailsLabel.left
                anchors.leftMargin: parent.width * 0.035
                anchors.verticalCenter: moreDetailsLabel.verticalCenter
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: "qrc:/Assets/moreDetailsArrow.png"
            }


            Label{
                id: flightNameLabel
                visible: flightDataVisible
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.22
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.037
                text: LocalStrings.getLocalTextValue("flightid")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : flightNameValueLabel
                visible: flightDataVisible
                anchors.top: flightNameLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: flightNameLabel.left
                text: qsTr(flightID)
                font.bold: true
                wrapMode: Text.WrapAnywhere
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: startTimeLabel
                visible: flightDataVisible
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.22
                anchors.left: flightNameLabel.right
                anchors.leftMargin: parent.width * 0.35
                text: LocalStrings.getLocalTextValue("starttime")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : startTimeValueLabel
                visible: flightDataVisible
                anchors.top: startTimeLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: startTimeLabel.left
                text: qsTr(startTime)
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: endTimeLabel
                visible: flightDataVisible
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.22
                anchors.left: startTimeLabel.right
                anchors.leftMargin: parent.width * 0.185
                text: LocalStrings.getLocalTextValue("endtime")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : endTimeValueLabel
                visible: flightDataVisible
                anchors.top: endTimeLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: endTimeLabel.left
                text: qsTr(endTime)
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: durationLabel
                visible: flightDataVisible
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.22
                anchors.left: endTimeLabel.right
                anchors.leftMargin: parent.width * 0.185
                text:LocalStrings.getLocalTextValue("duration")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : durationValueLabel
                visible: flightDataVisible
                anchors.top: durationLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: durationLabel.left
                text: qsTr(duration)
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: planNameLabel
                visible: flightDataVisible
                anchors.top: flightNameValueLabel.bottom
                anchors.topMargin: parent.height * 0.23
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.037
                text:LocalStrings.getLocalTextValue("plannm")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : planNameValueLabel
                visible: flightDataVisible
                anchors.top: planNameLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: planNameLabel.left
                text: qsTr(planName)
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: dateNameLabel
                visible: flightDataVisible
                anchors.top: startTimeValueLabel.bottom
                anchors.topMargin: parent.height * 0.23
                anchors.left: startTimeValueLabel.left
                text: LocalStrings.getLocalTextValue("dat")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label{
                id : dateNameValueLabel
                visible: flightDataVisible
                anchors.top: dateNameLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: dateNameLabel.left
                text: qsTr(dateCreated)
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: avgAltLabel
                visible: flightDataVisible
                anchors.top: endTimeValueLabel.bottom
                anchors.topMargin: parent.height * 0.23
                anchors.left: endTimeValueLabel.left
                text: LocalStrings.getLocalTextValue("avgAlt")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : avgAltValueLabel
                visible: flightDataVisible
                anchors.top: avgAltLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: avgAltLabel.left
                text: qsTr(avgAlt) + " " + avgAltUnit
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }

            Label{
                id: avgSpeedLabel
                visible: flightDataVisible
                anchors.top: durationValueLabel.bottom
                anchors.topMargin: parent.height * 0.23
                anchors.left: durationValueLabel.left
                text: LocalStrings.getLocalTextValue("avgSpeed")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getMsgBoxColor()
            }
            Label{
                id : avgSpeedValueLabel
                visible: flightDataVisible
                anchors.top: avgSpeedLabel.bottom
                anchors.topMargin: parent.height * 0.04
                anchors.left: avgSpeedLabel.left
                text: qsTr(avgSpeed) + " " + speedUnits
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }
        }

        GCSSeperator {
            id: videoSeperator
            visible: false//flightDataVisible
            width: mainRect.width
            height: mainRect.height * 0.005
            anchors.top: detailsRect.bottom
            anchors.topMargin: mainRect.height * 0.005
        }

        Rectangle {
              id: imageDetaiRect
              width: detailsRect.width * 0.502
              height: detailsRect.height * 1.74
              anchors.top: detailsRect.bottom
              anchors.topMargin: mainRect.height * 0.005
              color: StyleGlobalConsts.getBackgroundPrimaryColor()
              Image {
                  id: imageViewer
                  width: parent.width
                  height: parent.height
                  anchors.left: parent.left
                  fillMode: Image.PreserveAspectCrop
                  source: SettingsHandler.findImage(LiveTracker.getOutputFilePath() + planName + "_" + flightID + ".png");//myImageUrl // Use the updated property here
              }
          }
        GCSSeperator {
            id: imageViewSeperator
            width: imageDetaiRect.width * 0.01
            height: imageDetaiRect.height
            anchors.top: imageDetaiRect.top
            anchors.left: imageDetaiRect.right
            anchors.leftMargin: -(imageDetaiRect.width * 0.01)
            color:"#797979"
            opacity: 1.0
        }

        Rectangle {
            id: videoDetaiRect
            width: detailsRect.width * 0.497
            height: detailsRect.height * 1.5
            anchors.top: detailsRect.bottom
            anchors.topMargin: mainRect.height * 0.005
            anchors.right: parent.right
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
           property bool isFullscreen: false
         //  property bool videoEnded: false

            MediaPlayer {
                id: mediaPlayer
                volume: 0.5
                source: myVideoUrl
                onErrorStringChanged: {
                    console.log("Error: " + errorString)
                }
                onDurationChanged: {
                    videoSlider.to = duration
                    totalDuration.text = Math.floor(duration / 60000) + ":" + ("0" + Math.floor((duration % 60000) / 1000)).slice(-2)
                }
                onPositionChanged: {
                    videoSlider.value = position
                    currentMinute.text = Math.floor(position / 60000) + ":" + ("0" + Math.floor((position % 60000) / 1000)).slice(-2)
                    // Check if video has ended
                    if (position >= duration && duration > 0) {
                        imagePaus()
                        videoEnded = true

                    }
                }
            }

            VideoOutput {
                id: videoOutput
                anchors.fill: parent
                fillMode:VideoOutput.PreserveAspectCrop
                source: mediaPlayer
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                      imagePlayPause()
                    }
                }
            }
            Rectangle {
                id: detaiRectTab
                visible: false//flightDataVisible
                width: videoDetaiRect.width
                height: videoDetaiRect.height * 0.18
                anchors.top: videoOutput.top
                anchors.left: videoDetaiRect.left
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#262626" }  // Dark gray/black at the top
                    GradientStop { position: 1.0; color: "#9c9c9c" }  // Light gray at the bottom
                   }
            }

            Rectangle {
                id: vDetaiRect
                width: videoDetaiRect.width
                height: videoDetaiRect.height * 0.16//22//0.28
                anchors.top: videoDetaiRect.bottom
                anchors.left: videoDetaiRect.left
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#262626" }  // Dark gray/black at the top
                    GradientStop { position: 1.0; color: "#9c9c9c" }  // Light gray at the bottom
                   }

                Image {
                    id: playPauseIcon
                    width: parent.width * 0.34
                    height: parent.height * 0.34
                    anchors.left: parent.left
                    anchors.leftMargin: -(parent.width * 0.12)
                    anchors.verticalCenter: parent.verticalCenter
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    opacity: 1.0
                    source: "qrc:/Assets/videoPause.png"
                    visible: true
                    MouseArea {
                        id: playPauseIconMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            imagePlayPause()
                        }
                    }
                }

                Row {
                    id:currentTimeRow
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: playPauseIcon.right
                    anchors.leftMargin: -(parent.width * 0.11)
                    Text {
                        id: currentMinute
                        text: "0:00"
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Text {
                        text: " / "
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Text {
                        id: totalDuration
                        text: "0:00"
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Image {
                    id: screenResizeIcon
                    width: parent.width * 0.42
                    height: parent.height * 0.42
                    anchors.right: parent.right
                    anchors.rightMargin: -(parent.width * 0.13)
                    anchors.verticalCenter: parent.verticalCenter
                    fillMode: Image.PreserveAspectFit
                    opacity: 1.0
                    source: "qrc:/Assets/screenResize.png"
                    visible: true
                    MouseArea {
                        id: screenResizeIconMouseArea
                        anchors.fill: parent
                        onClicked: {
                            if (videoDetaiRect.isFullscreen) {
                                // Exit Fullscreen
                                smallVideoScreen()
                            } else {
                                // Enter Fullscreen
                              fullVideoScreen()
                            }
                            videoDetaiRect.isFullscreen = !videoDetaiRect.isFullscreen
                        }
                    }
                }

                GCSSlider {
                    id: videoSlider
                    width: parent.width
                    gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.005
                    gcsSliderHandleWidth: mainRect.width * 0.5
                    gcsSliderHandleHeight: mainRect.height * 0.5
                    gcsSliderHandleImplicitWidth: StyleGlobalConsts.getRectHeight() * 0.014 * 1.32
                    gcsSliderHandleImplicitHeight: StyleGlobalConsts.getRectHeight() * 0.014 * 1.35
                    gcsSliderhandleRadius: gcsSliderHandleImplicitWidth * 0.5
                    anchors.top: vDetaiRect.top
                    anchors.topMargin: -(parent.height * 0.14)
                    anchors.left: parent.left
                    sliderColor: StyleGlobalConsts.getTransparentColor()
                    handlerColor: StyleGlobalConsts.getThemeColor()
                    gcsSliderEnable: true
                    from: 0
                    onMoved: {
                        mediaPlayer.seek(videoSlider.value)
                    }
                }
            }
        }


        GCSSeperator {
            id: seperator
            visible: false//flightDataVisible
            width: mainRect.width
            height: mainRect.height * 0.005
            anchors.top: videoDetaiRect.bottom
            anchors.topMargin: mainRect.height * 0.069
        }

        Rectangle{
            id: chartRect
            visible: flightDataVisible
            width: mainRect.width
            height: mainRect.height * 0.4
            anchors.top: seperator.bottom
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()

            ChartView {
                id: altChartView
                width: parent.width * 0.45
                height:  parent.height * 0.95
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.02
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
                    running: false
                    repeat: false
                    interval: 10
                    onTriggered: FlightLogsAnalysis.emitAltSignal()
                }
            }
            Label{
                id: altUnit
                text: LocalStrings.getLocalTextValue("altUnit") + "(" + avgAltUnit + ")"
                anchors.top: altChartView.top
                anchors.topMargin: parent.width * 0.13
                anchors.horizontalCenter: altChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }

            GCSSeperator {
                id: chartViewSeperator1
                width: parent.width * 0.003
                height: parent.height
                anchors.left: parent.left
                anchors.leftMargin: parent.width/(2.01)
            }

            ChartView {
                id: speedChartView
                width: parent.width * 0.45
                height:  parent.height * 0.95
                anchors.top: parent.top
                anchors.left: altChartView.right
                anchors.leftMargin: parent.width * 0.045
                antialiasing: true
                legend.font.pointSize: 11
                legend.labelColor:StyleGlobalConsts.whiteColor()
                backgroundColor: StyleGlobalConsts.getBackgroundPrimaryColor()

                ValueAxis {
                    id: speedAxisY
                    min: speedmin_y
                    max: speedmax_y
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: true
                    color: StyleGlobalConsts.getTransparentColor()
                }

                ValueAxis {
                    id: speedAxisX
                    min: 0
                    max: count
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: false
                    color: StyleGlobalConsts.whiteColor()
                }

                LineSeries {
                    id: speedLineSeries
                    name: LocalStrings.getLocalTextValue("speed")
                    axisX: speedAxisX
                    axisY: speedAxisY
                    width: 3
                    color: "#81FF03"
                }
                Timer{
                    id: speedChartUpdater
                    running: true
                    repeat: true
                    interval: 10
                }
            }
            Label{
                id: speedUnit
                text: LocalStrings.getLocalTextValue("speed") + "(" + speedUnits + ")"
                anchors.top: speedChartView.top
                anchors.topMargin: parent.width * 0.13
                anchors.horizontalCenter: speedChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }

        }

        GCSSeperator {
            id: seperator2
            visible: false//flightDataVisible
            width: mainRect.width
            height: mainRect.height * 0.005
            anchors.top: chartRect.bottom
        }

        Rectangle{
            id: batteryChartRect
            visible: flightDataVisible
            width: mainRect.width * 0.4975
            height: mainRect.height * 0.4
            anchors.top: seperator2.bottom
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
            ChartView {
                id: batteryChartView
                width: chartRect.width * 0.45
                height:  chartRect.height * 0.95
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: chartRect.width * 0.02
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
                    max: count
                    labelsFont: Qt.font({pointSize:7})
                    labelsColor: StyleGlobalConsts.whiteColor()
                    gridVisible: false
                    color: StyleGlobalConsts.whiteColor()
                }

                LineSeries {
                    id: batteryLineSeries
                    name: LocalStrings.getLocalTextValue("bat")
                    axisX: batteryAxisX
                    axisY: batteryAxisY
                    width: 3
                    color: "#FAFF00"
                }
                Timer{
                    id: batteryChartUpdater
                    running: true
                    repeat: true
                    interval: 10
                }
            }
            Label{
                id: batteryUnit
                text: LocalStrings.getLocalTextValue("batteryUnit")
                anchors.top: batteryChartView.top
                anchors.topMargin: parent.width * 0.25
                anchors.horizontalCenter: batteryChartView.horizontalCenter
                font.bold: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                color: StyleGlobalConsts.whiteColor()
            }


        }

        Rectangle{
            id: logsRect
            visible: flightDataVisible
            width: mainRect.width * 0.499
            height: mainRect.height * 0.385
            anchors.top: seperator2.bottom
            anchors.right: parent.right
            color:  StyleGlobalConsts.getBackgroundPrimaryColor()

            Component{
                id: logsDelegate

                Rectangle{
                    id: viewListRect
                    width: logsRect.width
                    height: logsRect.height * 0.14
                    anchors.horizontalCenter: parent.horizontalCenter
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                    GCSSeperator {
                        id: seperator1
                        width: logsRect.width
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Rectangle{
                        id: timeValueRect
                        width: viewListRect.width * 0.27
                        height: viewListRect * height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: viewListRect.left
                        color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                        Label{
                            id: timeValueLabel
                            width: parent.width
                            height: parent.height
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.1
                            text:  model.modelData.split(',')[0]
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }

                    Rectangle{
                        id: typeValueRect
                        width: viewListRect.width * 0.2
                        height: viewListRect * height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: timeValueRect.right
                        color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                        Label{
                            id: typeValueLabel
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

                    Rectangle{
                        id: detailsValueRect
                        width: viewListRect.width * 0.4
                        height: viewListRect * height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: typeValueRect.right
                        color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                        Label{
                            id: detailsValueLabel
                            width: parent.width
                            height: parent.height
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            text:  model.modelData.split(',')[2]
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
                height: parent.height * 0.14
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logsRect.top
                color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                Rectangle{
                    id : timeLabelRect
                    width: logsHeaderRect.width * 0.27
                    height: logsHeaderRect.height
                    anchors.top: logsHeaderRect.top
                    anchors.left: parent.left
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                    Label{
                        id: timeNameLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width * 0.1
                        text: LocalStrings.getLocalTextValue("time")
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.bold: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                Rectangle{
                    id : typeLabelRect
                    width: logsHeaderRect.width * 0.2
                    height: logsHeaderRect.height
                    anchors.top: logsHeaderRect.top
                    anchors.left: timeLabelRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                    Label{
                        id: typeNameLabel
                        height: parent.height
                        width: parent.width
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: LocalStrings.getLocalTextValue("type")
                        font.bold: true
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                Rectangle{
                    id : detailsLabelRect
                    width: logsHeaderRect.width * 0.4
                    height: logsHeaderRect.height
                    anchors.top: logsHeaderRect.top
                    anchors.left: typeLabelRect.right
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()

                    Label{
                        id: detailsNameLabel
                        height: parent.height
                        width: parent.width
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: LocalStrings.getLocalTextValue("details")
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.bold: true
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
    }
}
    Connections{
        target: FlightLogsAnalysis
        onAltDataUpdate:{
            if(altIndex < count){
                altlineSeries.append(altIndex,FlightLogsAnalysis.getAltChartData(altIndex))
                speedLineSeries.append(altIndex,FlightLogsAnalysis.getSpeedChartData(altIndex))
                batteryLineSeries.append(altIndex,FlightLogsAnalysis.getBatteryChartData(altIndex))
                altIndex++
            }
            else
                altChartUpdater.stop()
        }
    }
}
}
