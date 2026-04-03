import QtQuick 2.2
import QtQuick.Controls 1.1
import QtQuick.Dialogs 1.1
import LogControllerLib 1.0

ApplicationWindow {
    id:npntLogConsole
    width: 640
    height: 480
    title: "*.txt"
    property bool changed : false
    property string currentFile
    property variant logFileName;

    Connections {
               target: npntLogs
               onSendMessage:  {
                    if(fileId == 1)
                    {
                        title = "npntLog.txt"
                      logFileName = "npntLog.txt"
                    }
                    if(fileId == 2)
                    {
                        title = "abc1.txt"
                       logFileName = "abc1.txt"
                    }
               }
           }

        LogController{
            id: logger
            textConsoleNpntLogs:  textConsoleNpntLogs
            textConsole: textConsole
        }

    visible: logger.showNPNTLogs(logFileName)

    statusBar : StatusBar {

        Text {
            anchors.centerIn: parent
        }

    }

    TextArea {
        id:textConsoleNpntLogs
        anchors.fill: parent
        onTextChanged: {
            changed = true
        }
}

}
