import QtQuick 2.0
import QtQuick.Controls 2.4
import LogControllerLib 1.0

Item {
    id: npntLogs
    property variant win;
    property variant fileName;
    signal sendMessage(variant fileName, int fileId)


    LogController{
            id: logger
            textConsoleNpntLogs:  textConsoleNpntLogs
            textConsole: textConsole

        }

    TextArea {
        id: textConsoleNpntLogs
        x: 300
        y: 65
        width: 1030
        height: 630
        color: "Black"
        background: Rectangle{
                    color: "LightGray"
        }
    }

    Button {
        id: initButton
        x: 170
        y: 62
        width: 100
        height: 30
        text: qsTr("INIT")
        font.pointSize: 9
        topPadding: 4
        focusPolicy: Qt.NoFocus
//        onClicked: {
//            var component = Qt.createComponent("npntLogConsoleWindow.qml");
//            win = component.createObject(npntLogs)
//            win.show();

//            //logger.showNPNTLogs()
//        }
    }

    ListModel {
        id: fruitModel

        ListElement{
            file: "npntLog.txt"
        }
        ListElement{
            file: "npntLog1.txt"
        }



//        ListElement {
//            name: "Apple"
//            cost: 2.45
//            attributes: [
//                ListElement { description: "Core" },
//                ListElement { description: "Deciduous" }
//            ]
//        }
//        ListElement {
//            name: "Orange"
//            cost: 3.25
//            attributes: [
//                ListElement { description: "Citrus" }
//            ]
//        }
//        ListElement {
//            name: "Banana"
//            cost: 1.95
//            attributes: [
//                ListElement { description: "Tropical" },
//                ListElement { description: "Seedless" }
//            ]
//        }
    }

    Component {
        id: fruitDelegate
        Item {
            width: 200; height: 50
            Text { id: nameField; text: name }
            Text { text: "file :" +file; anchors.left: nameField.right }
        }
    }

    ListView {
        boundsBehavior: Flickable.StopAtBounds
        anchors.fill: textConsoleNpntLogs
//        model: fruitModel
//        delegate: fruitDelegate

            Button {
                id: npntLogFileButton
                x: 0
                y: 26
                width: textConsole.width
                height: 20
                text: qsTr("npntLog.txt")
                font.weight: Font.Normal
                onClicked: {
                    if(win)
                    {
                        win.hide();
                    }

                    var component = Qt.createComponent("npntLogConsoleWindow.qml");
                    win = component.createObject(npntLogs)
                    win.show();

                    //fileName = "npntLog.txt";
                    sendMessage("npntLog.txt", 1)
                    //npntLogs.logFileNameSignal("npntLog.txt")
                    //logger.showNPNTLogs("file:npntLog.txt")
                }
            }

            Button{
            id: npntLog1FileButton
            x: 0
            y: 47
            width: textConsole.width
            height: 20
            text: qsTr("abc1.txt")
            onClicked: {
                if(win)
                {
                    win.hide();
                }

                var component = Qt.createComponent("npntLogConsoleWindow.qml");
                win = component.createObject(npntLogs)
                win.show();
                //logger.showNPNTLogs("file:abc.txt")
                fileName = "abc1.txt";
                sendMessage("abc1.txt", 2)
            }
            }

            delegate: Rectangle {
                height: 525
                width: 400
                color: "red"
                Text { text: "abc" }
            }




    }




}







/*##^## Designer {
    D{i:0;autoSize:true;height:480;width:640}
}
 ##^##*/
