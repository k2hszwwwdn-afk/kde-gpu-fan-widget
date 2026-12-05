import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    property alias cfg_transparentBackground: transparentCheck.checked
    property bool cfg_transparentBackgroundDefault
    property string cfg_textColor
    property string cfg_textColorDefault
    property string title

    function hexOf(c) {
        const h = v => ("0" + Math.round(v * 255).toString(16)).slice(-2);
        return "#" + h(c.r) + h(c.g) + h(c.b);
    }

    QQC2.CheckBox {
        id: transparentCheck
        Kirigami.FormData.label: i18n("Appearance:")
        text: i18n("Transparent background")
    }

    KQuickControls.ColorButton {
        Kirigami.FormData.label: i18n("Text color:")
        showAlphaChannel: false
        color: cfg_textColor || "#ffffff"
        onColorChanged: cfg_textColor = hexOf(color)
    }
}
