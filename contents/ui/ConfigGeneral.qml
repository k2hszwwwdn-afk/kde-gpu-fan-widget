import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import QtQuick.Dialogs as QtDialogs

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

    QQC2.Button {
        id: colorButton
        Kirigami.FormData.label: i18n("Text color:")
        text: cfg_textColor || "#ffffff"
        background: Rectangle {
            color: cfg_textColor || "#ffffff"
            radius: 3
            border.color: "#888888"
        }
        onClicked: colorDialog.open()

        QtDialogs.ColorDialog {
            id: colorDialog
            title: i18n("Choose text color")
            selectedColor: cfg_textColor || "#ffffff"
            onAccepted: cfg_textColor = hexOf(selectedColor)
        }
    }
}
