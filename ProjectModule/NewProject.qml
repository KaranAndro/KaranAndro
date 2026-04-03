import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import ProjectStructureLib 1.0
import SelectPlanBackendLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import MissionStatisticsLib 1.0
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Dialogs 1.1
import SettingsHandlerLib 1.0
import "../GenericComp"
import "../"
import GCSLogsLib 1.0

Dialog{
    id: newProjectWindowComp
    objectName: LocalStrings.getLocalTextValue("newProject")
    visible: false
    modal: true
    focus: true
    anchors.centerIn: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() *0.4)
    width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.34)
    background: Rectangle
    {
        id:bckRect
        color : StyleGlobalConsts.getTransparentColor()
        radius: 10
    }
    property string t: LocalStrings.getLocalTextValue("newProject")
    function loadNewProjWindow(){
        newProjectWindowComp.visible = true
        planNameTextEdit.text = ""
        if(SelectPlanBackend.getPlanStatus())
        {
            planNameTextEdit.text =  Qt.platform.os == "android" ? ProjectStructure.getProjectName().replace(MySerialPort.getAndroidFolderPath() + "/AeroGCSWorkspace/","")
                                                                 : ProjectStructure.getProjectName().replace("AeroGCSWorkspace/","")
        }
    }
    MessageBox{
        id: newProjectExistMessage
        messageDescription: LocalStrings.getLocalTextValue("projectInfoMessage")
        onOkButtonClickSignal: {
            setProjectFlag =true
            newProjectExistMessage.hide()
             loadNewProjWindow()
        }

    }
    Rectangle{
        id: projectDetailsRect
        height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() *0.33)
        width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.3932)
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.centerIn: parent
        radius: projectDetailsRect.height * 0.042
        GCSSeperator {
            width: projectDetailsRect.width
            height: projectDetailsRect.height * 0.005
            anchors.top: projectDetailsRect.top
            anchors.topMargin: projectDetailsRect.height * 0.14
            color: StyleGlobalConsts.getThemeColor()
        }

        Label{
            id: projectDetailsLabel
            height: contentHeight
            width: contentWidth
            anchors.left: projectDetailsRect.left
            anchors.leftMargin: projectDetailsRect.height * 0.08
            anchors.top: parent.top
            anchors.topMargin: projectDetailsRect.height * 0.03
            text:LocalStrings.getLocalTextValue("savePlan")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
            font.weight:  "DemiBold"
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.77
        }

        Rectangle{
            id: planNameRect
            width: projectDetailsRect.width * 0.73
            height: projectDetailsRect.width * 0.06
            anchors.top: projectDetailsRect.top
            anchors.topMargin: projectDetailsRect.height * 0.35
            anchors.horizontalCenter: parent.horizontalCenter
            border.color: StyleGlobalConsts.getTextSecondaryColor()
            border.width: 1
            radius: 4
            color: StyleGlobalConsts.getTransparentColor()
            TextInput{
                id: planNameTextEdit
                width: planNameRect.width
                height: planNameRect.height
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: planNameRect.horizontalCenter
                anchors.verticalCenter: planNameRect.verticalCenter
                anchors.left: planNameRect.left
                anchors.leftMargin: 20
                maximumLength: 30
                clip: true
                color: StyleGlobalConsts.getTextSecondaryColor()
                validator: RegExpValidator { regExp: /[0-9A-Za-z' ']+/ }
                onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("enterPlan")
                Text {
                    id  : planName
                    width: planNameTextEdit.width
                    height: planNameTextEdit.height
                    text: planNameTextEdit.placeholderText
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.73
                    visible: !planNameTextEdit.text && !planNameTextEdit.activeFocus
                    anchors.left: planNameTextEdit.left
                    anchors.top: planNameTextEdit.top
                    opacity: 0.6
                }
                Shortcut {
                    sequence: StandardKey.Copy
                    onActivated: {
                        planName.selectAll()
                        planName.copy()
                    }
                }
            }
        }


        Label {
            id: planNameLabel
            anchors.bottom: planNameRect.top
            anchors.bottomMargin: (planNameRect.height * 0.4)
            anchors.left: planNameRect.left
            width: contentWidth + 10
            height: planNameRect.height * 0.3
            text: LocalStrings.getLocalTextValue("planName")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.7
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
            }
        }

        GenericRoundButton{
            id: cancelButton
            anchors.top: planNameRect.bottom
            anchors.left: planNameRect.left
            anchors.topMargin: planNameRect.width * 0.18
            textBtn: LocalStrings.getLocalTextValue("cancel")

            onClicked: {
                isPlanSaved = false
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("plnCncl") + " " +LocalStrings.getLocalLogsTextValue("btnClkd"))
                SelectPlanBackend.setPlanStatus(0)
                SelectPlanBackend.setnewProjectFlag(0)
                setProjectFlag = true
                newProjectWindowComp.visible = false
            }
        }
        GenericRoundButton{
            id: saveButton
            anchors.top: planNameRect.bottom
            anchors.right: planNameRect.right
            anchors.topMargin: planNameRect.width * 0.18
            textBtn: LocalStrings.getLocalTextValue("save")
            onClicked: {
                isPlanSaved = true
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("plnSv") + " " +LocalStrings.getLocalLogsTextValue("btnClkd"))
                GCSLogs.i(t, LocalStrings.getLocalTextValue("planName") + " " +planNameTextEdit.text)
                if(planNameTextEdit.text){
                    if(SelectPlanBackend.getPlanStatus())
                    {
                        SelectPlanBackend.setPlanStatus(0);
                        SelectPlanBackend.setnewProjectFlag(1)
                        if(ProjectStructure.createPlan1(SelectPlanBackend.getProjectName(),planNameTextEdit.text) === 1)
                        {
                            setNewSpeedToWaypoints()
                        }
                        else
                        {
                            SelectPlanBackend.setPlanStatus(1);
                            GCSLogs.i(t, LocalStrings.getLocalTextValue("projectPlanInfoMessage"))
                            newProjectExistMessage.messageDescription=LocalStrings.getLocalTextValue("projectPlanInfoMessage")
                            newProjectExistMessage.show()
                        }
                    }
                    else{
                        ProjectStructure.createWorkspaceDirectory();
                        if(ProjectStructure.createProjectDirectoryPlan(planNameTextEdit.text)){
                            setNewSpeedToWaypoints()
                            newProjectWindowComp.visible = false
                        }
                        else
                        {
                            GCSLogs.i(t, LocalStrings.getLocalTextValue("projectPlanInfoMessage"))
                            newProjectExistMessage.messageDescription=LocalStrings.getLocalTextValue("projectPlanInfoMessage")
                            newProjectExistMessage.show()
                        }
                    }
                }
                else
                {
                    newProjectExistMessage.messageDescription= LocalStrings.getLocalTextValue("invalidInput")
                    GCSLogs.i(t, LocalStrings.getLocalTextValue("invalidInput"))
                    newProjectExistMessage.show()
                }
                newProjectWindowComp.visible = false
            }
        }
    }
}
