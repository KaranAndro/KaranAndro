import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.2
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Dialogs 1.2

import StyleGlobalConstsLib 1.0

Text {
    id: genericText
    property alias textContent: genericText.text
    property alias fontFamily: genericText.font.family
    property alias pixelSize: genericText.font.pixelSize
    property alias color: genericText.color
    property alias letterSpacing: genericText.font.letterSpacing
    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
    font.weight: "DemiBold"
    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()
    color: StyleGlobalConsts.getThemeColor()
}
