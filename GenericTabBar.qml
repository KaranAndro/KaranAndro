import QtQuick 2.9
import QtQuick.Controls 2.6
import QtQuick.Controls 1.4
import QtGraphicalEffects 1.12
import QtQuick.Window 2.12

import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import SettingsHandlerLib 1.0
import "GenericComp"

Rectangle{
    id: genericTabbrMainRect
    width: StyleGlobalConsts.windowWidth() * 1.4
    height: StyleGlobalConsts.windowHeight()
    color:StyleGlobalConsts.getBackgroundSecondaryColor()
    property double tabRecHeight: StyleGlobalConsts.getRectHeight() *0.65
    property double tabRecWeight: StyleGlobalConsts.getRectWidth() * 1.4
    property double tabRecRadius: 8
    property double tabRecTopMargin: StyleGlobalConsts.windowHeight() * 0.059
    property double tabRecLeftMargin: StyleGlobalConsts.windowHeight() * 0.44
    property double tabTextLeftMargin: StyleGlobalConsts.windowHeight() * 0.087
    property double tabWidth: Math.max(100, tabbarRow.width / 5)
    property double rowSpacing: 0
    property var modelData: []
    property int selectedIndex: 0
    signal valChanged()
    property string  view: ""


    function initialTabView(view){
        var currentPage= stack.push (Qt.resolvedUrl(view))
        currentPage.refresh()
    }

    Rectangle{
        id:genericTabbrRec
        height: tabRecHeight
        width: tabRecWeight
        radius:tabRecRadius
        anchors.left:parent.left
        anchors.leftMargin: tabRecLeftMargin
        anchors.top: parent.top
        anchors.topMargin: tabRecTopMargin
        visible: true
        color:StyleGlobalConsts.getBackgroundPrimaryColor()
        Rectangle{
            id: tabbarRect
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: StyleGlobalConsts.windowHeight() * 0.0445
            radius: tabRecRadius
            color:StyleGlobalConsts.getBackgroundNavbarColor()
            Row{
                id:tabbarRow
                spacing: rowSpacing
                anchors.fill:parent
                Repeater{
                    id:repeatActions
                    model: modelData
                    anchors.verticalCenter: parent.verticalCenter
                    delegate:Rectangle{
                        id:tabButn
                        width:tabWidth
                        height: tabbarRow.height
                        radius:tabRecRadius
                        color:StyleGlobalConsts.getBackgroundNavbarColor()
                        Text {
                            id: name1
                            anchors.centerIn: parent
                            text: modelData.name
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                            color: index === selectedIndex ? StyleGlobalConsts.getTabbarSelectedTxtColor() : StyleGlobalConsts.getTextSecondaryColor()
                        }
                        GCSSeperator{
                            id:tabSep
                            anchors.bottom: parent.bottom
                            width: tabButn.width
                            height: 4
                            color: index === selectedIndex ? StyleGlobalConsts.getTabbarSelectionColor() : StyleGlobalConsts.getTransparentColor()
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if(repeatActions.count > 1){
                                    genericTabbrMainRect.selectedIndex = index
                                    stack.pop(StackView.Immediate)
                                    var currentPage= stack.push (Qt.resolvedUrl(modelData.qmlUri))
                                    currentPage.refresh()
                                    valChanged()
                                }
                            }
                        }
                    }
                }
            }
        }
        Rectangle{
            id: stackViewRect
            anchors.top: tabbarRect.bottom
            width: genericTabbrRec.width
            height: genericTabbrRec.height*0.88
            color: StyleGlobalConsts.getTransparentColor()
            StackView {
                id: stack
                initialItem: view
                Component {
                    id: view
                    MouseArea {
                        onClicked: stack.push(view)
                    }
                }
            }
        }
    }
}
