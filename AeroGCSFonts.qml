import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.5

import LocalStringsLib 1.0

Item {
    property string defaultFontLoader: defaultGCSFont.name

    FontLoader {
        id:defaultGCSFont
        source: LocalStrings.getLocalTextValue("aeroGCSFont")
    }
}
