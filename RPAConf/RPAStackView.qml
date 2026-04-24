import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import "../GenericComp"
import "../"
import GCSLogsLib 1.0

Rectangle {
    id: settingsWindow
    objectName: LocalStrings.getLocalTextValue("rPAStackView")
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundSecondaryColor()
    property string t: objectName
    property real buttonHW : Qt.platform.os == "android" ? height * 0.038 : height * 0.025
    property real startViewOptionCount: 24

    property bool hardwareSetupFlag: true
    property bool calibrationSelectFlag: true
    property bool droneOperSelectFlag: true
    property bool informationSupportFlag: true
    signal sendPushMyserial()

    onFocusChanged: {
        if(focus)
        {
            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarRPAConfTitle"))

            hardWareSetupRepeater.selectedIndex = -1
            calibrationRepeater.selectedIndex = 0
            droneOperationRepeater.selectedIndex = -1
            informSupportRepeater.selectedIndex = -1

            if(!MySerialPort.isSerialPortOpen())
            {
                sendPushMyserial()
            }
            stack.clear()
            if(stack.depth)
            {
                stack.pop(null)
            }
            stack.push (Qt.resolvedUrl(Qt.resolvedUrl("Calibration/SensorCalibration.qml")))
        }
    }

    Rectangle{
        id: settingsMainWindow
        anchors.fill: parent
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        z:1

        Rectangle{
            id: navBar
            width: mainWindowWithStackView.navBar.width
            height: mainWindowWithStackView.navBar.height
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
        }

        Rectangle{
            id: safetyComponentWindow
            width: mainWindowWithStackView.width*0.169
            height: parent.height
            anchors.top: navBar.bottom
            anchors.topMargin: Qt.platform.os == "android" ? parent.height * 0.15 : parent.height * 0.045
            anchors.left: parent.left
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            StackView {
                id: stack
                initialItem: {
                    stack.pop(StackView.Immediate)
                }
            }

            ScrollView {
                id: frame
                clip: true
                anchors.fill: parent
                ScrollBar.vertical.policy:  Qt.platform.os == "android" ? ScrollBar.AlwaysOff : ScrollBar.AlwaysOff
                Flickable {
                    width: parent.width
                    anchors.left: parent.left
                    anchors.topMargin: height*0.05

                    ListModel{
                        id : hardwareSetupModel
                        Component.onCompleted: {
                            append({name :LocalStrings.getLocalTextValue("camCaps"), qmlUri : "Camera/CameraGimbalTabbar.qml",imgSrc:"/assets/HellaGCSTheme/cameras.png", handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                            append({name :LocalStrings.getLocalTextValue("joystickSettings"), qmlUri : "qrc:/Joystick/herelinkSettings.qml", imgSrc:"/assets/HellaGCSTheme/joystick.png", handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                            append({name :"Objectdrop Settings", qmlUri : "Camera/ObjectDroping.qml",imgSrc:"qrc:/assets/objectDrop.png", handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})

                        }
                    }

                    ListModel{
                        id : calibrationModel
                        Component.onCompleted: {
                            append({name :LocalStrings.getLocalTextValue("sensors"), qmlUri : "Calibration/SensorCalibration.qml",imgSrc:"/assets/HellaGCSTheme/sensors.png", handlr: false, isVisible : true, isActive : true,color:StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                            append({name :LocalStrings.getLocalTextValue("rcCalLabel"), qmlUri : "Calibration/Rc/RcCalibrationSetup.qml",imgSrc:"/assets/HellaGCSTheme/rcCalibration.png",handlr: false, isVisible : true, isActive : true,color:StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                            append({name :LocalStrings.getLocalTextValue("flightMode"), qmlUri : "Flightmodes/FlightModesSettings.qml",imgSrc:"/assets/HellaGCSTheme/flightModes.png",handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                        }
                    }

                    ListModel{
                        id : droneOperationModel
                        Component.onCompleted: {
                            append({name :LocalStrings.getLocalTextValue("safety"), qmlUri : "Safety/SafetySetup.qml",imgSrc:"/assets/HellaGCSTheme/safety.png",handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})

                        }

                    }
                    ListModel{
                        id : informSupportModel
                        Component.onCompleted: {
                            append({name :LocalStrings.getLocalTextValue("help"), qmlUri : "HelpSession/HelpTabbar.qml",imgSrc:"/assets/HellaGCSTheme/help.png",handlr: false, isVisible : true, isActive : true,color: StyleGlobalConsts.getTextSecondaryColor(),rectColor:StyleGlobalConsts.getBackgroundPrimaryColor(),hightlightColor:StyleGlobalConsts.whiteColor()})
                        }
                    }
                    Rectangle {
                        id: bottomRectangle
                        width: parent.width
                        height: parent.height
                        anchors.left: parent.left
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    }

                    Column {
                        id: optonsCol
                        anchors.fill: parent
                        anchors.top: parent.top
                        anchors.topMargin: parent.width * 0.09

                        Rectangle {
                            id: hardwareSetupHeading
                            width: StyleGlobalConsts.windowWidth() * 0.169
                            height: parent.height * 0.036
                            anchors.left: parent.left
                            color:StyleGlobalConsts.getBackgroundPrimaryColor()
                            Rectangle {
                                id: hardwareModelRect
                                width: parent.width * 0.2
                                height: parent.height * 0.45
                                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                                anchors.right: parent.right
                                anchors.rightMargin: parent.width * 0.48
                                anchors.verticalCenter: parent.verticalCenter
                                Image {
                                    id : hardwareSetupImage
                                    width: hardwareSetupHeading.width*0.038
                                    anchors.right: parent.right
                                    anchors.rightMargin: parent.width * 0.12
                                    anchors.top: parent.top
                                    anchors.topMargin:parent.height * 0.4
                                    fillMode: Image.PreserveAspectFit
                                    rotation: 180
                                    mipmap: true
                                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "rpaDropDown.png"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        if(hardwareSetupFlag === false){
                                            hardwareSetupFlag = true
                                            hardwareSetupModel.set(0, {
                                                                       isVisible:true
                                                                   })
                                            hardwareSetupModel.set(1, {
                                                                       isVisible:true
                                                                   })
                                            hardwareSetupModel.set(2, {
                                                                       isVisible:true
                                                                   })
                                            hardwareSetupImage.rotation = 180
                                        }
                                        else if(hardwareSetupFlag === true){
                                            hardwareSetupFlag = false
                                            hardwareSetupModel.set(0, {
                                                                       isVisible:false
                                                                   })
                                            hardwareSetupModel.set(1, {
                                                                       isVisible:false
                                                                   })
                                            hardwareSetupModel.set(2, {
                                                                       isVisible:false
                                                                   })
                                            hardwareSetupImage.rotation = 360
                                        }
                                    }
                                }
                            }

                            Label {
                                id: hardWareSetupHeadingLabel
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: parent.height * 0.49
                                text: LocalStrings.getLocalTextValue("hardwareSetup")
                                font.weight: "Bold"
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Repeater {
                            id: hardWareSetupRepeater
                            anchors.fill: parent
                            model: hardwareSetupModel
                            anchors.top:hardwareSetupHeading.bottom
                            anchors.topMargin: parent.height * 0.8
                            property real selectedIndex: 0
                            delegate: Rectangle {
                                id:hardwareSetupRect
                                width: parent.width
                                height: parent.height/startViewOptionCount
                                radius: parent.width*0.03
                                color: (index === hardWareSetupRepeater.selectedIndex)?StyleGlobalConsts.getBackgroundSecondaryColor():rectColor
                                visible: isVisible
                                Image {
                                    width: buttonHW
                                    height: width
                                    source: model.imgSrc
                                    anchors.left: parent.left
                                    anchors.leftMargin: safetyComponentWindow.width*0.07
                                    anchors.verticalCenter: parent.verticalCenter
                                    fillMode: Image.PreserveAspectFit

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            hardWareSetupRepeater.selectedIndex = index
                                            calibrationRepeater.selectedIndex = -1
                                            droneOperationRepeater.selectedIndex = -1
                                            informSupportRepeater.selectedIndex = -1
                                            if (handlr === false) {
                                                stack.pop(StackView.Immediate)
                                                stack.push(Qt.resolvedUrl(qmlUri))
                                            } else {
                                                handleAction(name)
                                            }
                                        }
                                    }

                                    Label {
                                        width: safetyComponentWindow.width * 0.56
                                        height: parent.height
                                        anchors.left: parent.right
                                        anchors.leftMargin: settingsWindow.width * 0.01
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: name
                                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                            font.weight: "Bold"
                                            color: (index === hardWareSetupRepeater.selectedIndex)? model.hightlightColor: model.color
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                hardWareSetupRepeater.selectedIndex = index
                                                calibrationRepeater.selectedIndex = -1
                                                droneOperationRepeater.selectedIndex = -1
                                                informSupportRepeater.selectedIndex = -1
                                                if (handlr === false) {
                                                    stack.pop(StackView.Immediate)
                                                    stack.push(Qt.resolvedUrl(qmlUri))
                                                } else {
                                                    handleAction(name)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: calibrationHeading
                            width: StyleGlobalConsts.windowWidth() * 0.169
                            height: parent.height * 0.036
                            anchors.left: parent.left
                            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                            Rectangle {
                                id: calibrationModelRect
                                width: parent.width * 0.2
                                height: parent.height * 0.45
                                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                                anchors.right: parent.right
                                anchors.rightMargin: parent.width * 0.58
                                anchors.verticalCenter: parent.verticalCenter

                                Image {
                                    id : calibrationImage
                                    width: calibrationHeading.width*0.038
                                    anchors.right: parent.right
                                    anchors.rightMargin: parent.width * 0.12
                                    anchors.top: parent.top
                                    anchors.topMargin:parent.height * 0.4
                                    fillMode: Image.PreserveAspectFit
                                    rotation: 180
                                    mipmap: true
                                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "rpaDropDown.png"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        if(calibrationSelectFlag === false){
                                            calibrationSelectFlag = true
                                            calibrationModel.set(0, {
                                                                     isVisible:true
                                                                 })
                                            calibrationModel.set(1, {
                                                                     isVisible:true
                                                                 })
                                            calibrationModel.set(2, {
                                                                     isVisible:true
                                                                 })
                                            calibrationImage.rotation = 180
                                        }
                                        else if(calibrationSelectFlag === true){
                                            calibrationSelectFlag = false
                                            calibrationModel.set(0, {
                                                                     isVisible:false
                                                                 })
                                            calibrationModel.set(1, {
                                                                     isVisible:false
                                                                 })
                                            calibrationModel.set(2, {
                                                                     isVisible:false
                                                                 })
                                            calibrationImage.rotation = 360
                                        }
                                    }
                                }
                            }

                            Label {
                                id: calibrationHeadingLabel
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: parent.height * 0.49
                                text: LocalStrings.getLocalTextValue("calibration")
                                font.weight: "Bold"
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Repeater {
                            id: calibrationRepeater
                            anchors.fill: parent
                            model: calibrationModel
                            anchors.top:calibrationHeading.bottom
                            anchors.topMargin: parent.height * 0.8
                            property real selectedIndex: 0
                            delegate: Rectangle {
                                id:calibrationRect
                                width: parent.width
                                height: parent.height/startViewOptionCount
                                radius: parent.width*0.03
                                color: (index === calibrationRepeater.selectedIndex)?StyleGlobalConsts.getBackgroundSecondaryColor():rectColor
                                visible: isVisible
                                Image {
                                    width: buttonHW
                                    height: width
                                    source: model.imgSrc
                                    anchors.left: parent.left
                                    anchors.leftMargin: safetyComponentWindow.width*0.07
                                    anchors.verticalCenter: parent.verticalCenter
                                    fillMode: Image.PreserveAspectFit

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            calibrationRepeater.selectedIndex = index
                                            hardWareSetupRepeater.selectedIndex = -1
                                            droneOperationRepeater.selectedIndex = -1
                                            informSupportRepeater.selectedIndex = -1
                                            if (handlr === false) {
                                                stack.pop(StackView.Immediate)
                                                stack.push(Qt.resolvedUrl(qmlUri))
                                            }
                                        }
                                    }

                                    Label {
                                        width: safetyComponentWindow.width * 0.56
                                        height: parent.height
                                        anchors.left: parent.right
                                        anchors.leftMargin: settingsWindow.width * 0.01
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: name
                                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                            font.weight: "Bold"
                                            color: (index === calibrationRepeater.selectedIndex)? model.hightlightColor: model.color
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                calibrationRepeater.selectedIndex = index
                                                hardWareSetupRepeater.selectedIndex = -1
                                                droneOperationRepeater.selectedIndex = -1
                                                informSupportRepeater.selectedIndex = -1
                                                if (handlr === false) {
                                                    stack.pop(StackView.Immediate)
                                                    stack.push(Qt.resolvedUrl(qmlUri))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: droneOperationHeading
                            width: StyleGlobalConsts.windowWidth() * 0.169
                            height: parent.height * 0.036
                            anchors.left: parent.left
                            color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                            Rectangle {
                                id: droneOperationModelRect
                                width: parent.width * 0.2
                                height: parent.height * 0.45
                                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                                anchors.right: parent.right
                                anchors.rightMargin: parent.width * 0.54
                                anchors.verticalCenter: parent.verticalCenter

                                Image {
                                    id : droneOperationImage
                                    width: droneOperationHeading.width*0.038
                                    anchors.right: parent.right
                                    anchors.rightMargin: parent.width * 0.12
                                    anchors.top: parent.top
                                    anchors.topMargin:parent.height * 0.4
                                    fillMode: Image.PreserveAspectFit
                                    rotation: 180
                                    mipmap: true
                                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "rpaDropDown.png"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        if(droneOperSelectFlag === false){
                                            droneOperSelectFlag = true
                                            droneOperationModel.set(0, {
                                                                        isVisible:true
                                                                    })
                                            droneOperationImage.rotation = 180
                                        }
                                        else if(droneOperSelectFlag === true){
                                            droneOperSelectFlag = false
                                            droneOperationModel.set(0, {
                                                                        isVisible:false
                                                                    })
                                            droneOperationImage.rotation = 360
                                        }
                                    }
                                }
                            }

                            Label {
                                id: droneOperationLabel
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: parent.height * 0.49
                                text: LocalStrings.getLocalTextValue("droneSafety")
                                font.weight: "Bold"
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Repeater {
                            id: droneOperationRepeater
                            anchors.fill: parent
                            model: droneOperationModel
                            property real selectedIndex: 0

                            delegate: Rectangle {
                                width: parent.width
                                height: parent.height/startViewOptionCount
                                color: (index === droneOperationRepeater.selectedIndex)?StyleGlobalConsts.getBackgroundSecondaryColor():rectColor
                                radius: parent.width*0.03
                                visible: isVisible
                                Image {
                                    width: buttonHW
                                    height: width
                                    source: model.imgSrc
                                    anchors.left: parent.left
                                    anchors.leftMargin: safetyComponentWindow.width*0.07
                                    anchors.verticalCenter: parent.verticalCenter
                                    fillMode: Image.PreserveAspectFit

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            droneOperationRepeater.selectedIndex = index
                                            hardWareSetupRepeater.selectedIndex = -1
                                            calibrationRepeater.selectedIndex = -1
                                            informSupportRepeater.selectedIndex = -1
                                            if (handlr === false) {
                                                stack.pop(StackView.Immediate)
                                                stack.push(Qt.resolvedUrl(qmlUri))
                                            }
                                        }
                                    }

                                    Label {
                                        width: safetyComponentWindow.width * 0.56
                                        height: parent.height
                                        anchors.left: parent.right
                                        anchors.leftMargin: settingsWindow.width * 0.01
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: name
                                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                            font.weight: "Bold"
                                            color:(index === droneOperationRepeater.selectedIndex)?model.hightlightColor: model.color
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                droneOperationRepeater.selectedIndex = index
                                                hardWareSetupRepeater.selectedIndex = -1
                                                calibrationRepeater.selectedIndex = -1
                                                informSupportRepeater.selectedIndex = -1
                                                if (handlr === false) {
                                                    stack.pop(StackView.Immediate)
                                                    stack.push(Qt.resolvedUrl(qmlUri))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: informSupportHeading
                            width:StyleGlobalConsts.windowWidth() * 0.171
                            height: parent.height * 0.035
                            anchors.left: parent.left
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            Rectangle {
                                id:informSupportModelRect
                                width: parent.width * 0.2
                                height: parent.height*0.5
                                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                                anchors.right: parent.right
                                anchors.rightMargin: parent.width * 0.32
                                anchors.verticalCenter: parent.verticalCenter

                                Image {
                                    id : informSupportImage
                                    width: informSupportHeading.width*0.038
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.topMargin:parent.height * 0.35
                                    anchors.rightMargin: parent.width * 0.12
                                    fillMode: Image.PreserveAspectFit
                                    rotation: 180
                                    mipmap: true
                                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "rpaDropDown.png"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        if(informationSupportFlag === false){
                                            informationSupportFlag = true
                                            informSupportModel.set(0, {
                                                                       isVisible:true
                                                                   })
                                            informSupportImage.rotation = 180
                                        }
                                        else if(informationSupportFlag === true){
                                            informationSupportFlag = false
                                            informSupportModel.set(0, {
                                                                       isVisible:false
                                                                   })
                                            informSupportImage.rotation = 360
                                        }
                                    }

                                }
                            }

                            Label {
                                id: informSupportLabel
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: parent.height * 0.49
                                text: LocalStrings.getLocalTextValue("infoSupport")
                                font.weight: "Bold"
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getConnectedLabelPixelSize()
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Repeater {
                            id: informSupportRepeater
                            anchors.fill: parent
                            model: informSupportModel
                            property real selectedIndex: 0

                            delegate: Rectangle {
                                width: parent.width
                                height: parent.height/startViewOptionCount
                                color: (index === informSupportRepeater.selectedIndex)?StyleGlobalConsts.getBackgroundSecondaryColor():rectColor
                                visible: isVisible
                                radius: parent.width*0.03

                                Image {
                                    width: buttonHW
                                    height: width
                                    source: model.imgSrc
                                    anchors.left: parent.left
                                    anchors.leftMargin: safetyComponentWindow.width*0.07
                                    anchors.verticalCenter: parent.verticalCenter
                                    fillMode: Image.PreserveAspectFit
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            informSupportRepeater.selectedIndex = index
                                            hardWareSetupRepeater.selectedIndex = -1
                                            calibrationRepeater.selectedIndex = -1
                                            droneOperationRepeater.selectedIndex = -1
                                            if (handlr === false) {
                                                stack.pop(StackView.Immediate)
                                                stack.push(Qt.resolvedUrl(qmlUri))
                                            }
                                        }
                                    }


                                    Label {
                                        width: safetyComponentWindow.width * 0.56
                                        height: parent.height
                                        anchors.left: parent.right
                                        anchors.leftMargin: settingsWindow.width * 0.01
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: name
                                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                            font.weight: "Bold"
                                            color: (index === informSupportRepeater.selectedIndex)?model.hightlightColor:model.color
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                informSupportRepeater.selectedIndex = index
                                                hardWareSetupRepeater.selectedIndex = -1
                                                calibrationRepeater.selectedIndex = -1
                                                droneOperationRepeater.selectedIndex = -1
                                                if (handlr === false) {
                                                    stack.pop(StackView.Immediate)
                                                    stack.push(Qt.resolvedUrl(qmlUri))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
