import QtQuick 2.0
import QtQuick 2.9
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.3
import QtQuick.Controls.Private 1.0

import StyleGlobalConstsLib 1.0
import SettingsHandlerLib 1.0
import LocalStringsLib 1.0

RoundButton{
    id: genericButton
    width:paddings+genericButtonText.contentWidth+paddings
    height:StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.477
    radius: StyleGlobalConsts.defaultButtonRadius()
    property string textBtn:" "
    property bool isActive: true
    property int paddings: genericButton.height *0.6
    property int paddings2: genericButton.height *0.3

    property string btnBorderColor: genericButtonRect.border.color
    property alias btnColor: genericButtonRect.color
    property alias btnTextColor: genericButtonText.color
    property double btnTextSize: StyleGlobalConsts.getSmallLabelPixelSize()
    property string btnFontWeight: "DemiBold"

    background: Rectangle{
        id: genericButtonRect
        height: parent.height
        width : parent.width
        radius: genericButton.radius
        color: StyleGlobalConsts.getThemeColor()
        border.color: StyleGlobalConsts.getThemeColor()
        border.width: 1
    }

    Text{
        id: genericButtonText
        z:1
        anchors.centerIn: parent
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text:textBtn
        font.weight: btnFontWeight
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize:btnTextSize
        color: StyleGlobalConsts.getButtonTextColor()
        font.letterSpacing: 0.5
    }

    onPressed: {
        genericButton.opacity = 0.6
    }
    onReleased: {
        genericButton.opacity = 1.0
    }
    onPressedChanged: {
        genericButton.opacity = 1.0
    }

    onHoveredChanged: {
          if (hovered) {
              if (isActive) {
                  genericButtonRect.color =StyleGlobalConsts.getButtonHoverColor()
                  genericButtonRect.border.color = StyleGlobalConsts.getButtonHoverColor()
                  genericButtonText.color = StyleGlobalConsts.getButtonTextColor()
                  dropShadow2.visible=true
              } else {
                  genericButtonRect.color = StyleGlobalConsts.getTransparentColor()// Change color when deactivated and hovered
                  genericButtonRect.border.color =StyleGlobalConsts.getThemeColor()// Change border color when deactivated and hovered
                  genericButtonText.color =StyleGlobalConsts.getSolidButtonTextColor() // Change text color when deactivated and hovered
                  dropShadow2.visible=true
              }
          } else {
              if (isActive) {
                  genericButtonRect.color = StyleGlobalConsts.getThemeColor();
                  genericButtonRect.border.color = StyleGlobalConsts.getThemeColor();
                  genericButtonText.color =StyleGlobalConsts.getButtonTextColor()
                  dropShadow2.visible=false
              } else {
                  genericButtonRect.color =StyleGlobalConsts.getTransparentColor()
                  genericButtonRect.border.color =StyleGlobalConsts.getThemeColor()
                  genericButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                  dropShadow2.visible=false
              }
          }
      }



    states: [
        State {
            name: "active"
            PropertyChanges { target: genericButtonRect; color:StyleGlobalConsts.getThemeColor() }
            PropertyChanges { target: genericButtonRect.border; color:StyleGlobalConsts.getThemeColor() }
            PropertyChanges { target: genericButtonText; color: StyleGlobalConsts.getButtonTextColor() }
        },
        State {
            name: "deactive"
            PropertyChanges { target: genericButtonRect; color:StyleGlobalConsts.getTransparentColor()}
            PropertyChanges { target: genericButtonRect.border; color:StyleGlobalConsts.getThemeColor() }
            PropertyChanges { target: genericButtonText; color: StyleGlobalConsts.getSolidButtonTextColor()}
        }
    ]


    function setActive(val){
        if(val)
            genericButton.state = "active"
        else
            genericButton.state = "deactive"
        genericButton.isActive = val
    }

    DropShadow {
        id: dropShadow2
        anchors.fill: genericButtonRect
        visible: false
        verticalOffset:0
        horizontalOffset:0
        radius:5
        samples:StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getThemeColor()
        source: genericButtonRect
    }
}

