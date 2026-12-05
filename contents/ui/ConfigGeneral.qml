import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_transparentBackground: transparentCheck.checked
    property bool cfg_transparentBackgroundDefault
    property string title

    QQC2.CheckBox {
        id: transparentCheck
        Kirigami.FormData.label: i18n("Appearance:")
        text: i18n("Transparent background")
    }
}
