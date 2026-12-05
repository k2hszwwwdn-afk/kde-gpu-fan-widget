import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    // Session-only history: { t: ms timestamp, rpm: RPM, percent: fan % }
    property var history: []
    readonly property int maxPoints: 120
    readonly property int tickStep: 200
    readonly property bool transparent: plasmoid.configuration.transparentBackground
    property var graphItem: null
    property int currentRpm: 0
    property int currentPercent: 0

    Plasmoid.backgroundHints: transparent
        ? PlasmaCore.Types.NoBackground
        : PlasmaCore.Types.DefaultBackground

    function repaintGraph() {
        if (graphItem)
            graphItem.requestPaint();
    }

    function timeLabel(ms) {
        const d = new Date(ms);
        const p = n => (n < 10 ? "0" : "") + n;
        return p(d.getHours()) + ":" + p(d.getMinutes()) + ":" + p(d.getSeconds());
    }

    preferredRepresentation: fullRepresentation

    Plasma5Support.DataSource {
        id: fan
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            // Output: "<fan RPM>, <fan percent>"
            const parts = String(data["stdout"]).trim().split(",");
            if (parts.length >= 2) {
                const rpm = parseInt(parts[0]);
                const percent = parseInt(parts[1]);
                if (!isNaN(rpm) && !isNaN(percent)) {
                    root.currentRpm = rpm;
                    root.currentPercent = percent;
                    const h = root.history.slice();
                    h.push({ t: Date.now(), rpm: rpm, percent: percent });
                    if (h.length > root.maxPoints)
                        h.shift();
                    root.history = h;
                    root.repaintGraph();
                }
            }
            disconnectSource(source);
        }
        function poll() {
            connectSource("python3 $HOME/.local/share/plasma/plasmoids/com.neomatrix.gpufan/contents/code/fanrpm.py");
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fan.poll()
    }

    fullRepresentation: Item {
        implicitWidth: 420
        implicitHeight: 260

        // Dark backing like the app; only drawn when transparency is off
        Rectangle {
            anchors.fill: parent
            visible: !root.transparent
            color: "#1c1c1e"
            radius: 6
        }

        Column {
            id: legend
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 12
            spacing: 2

            PlasmaComponents.Label {
                text: i18n("<font color='#4f5bff'>■</font> Fan RPM: %1 RPM", root.currentRpm)
                textFormat: Text.RichText
                color: root.transparent ? "#ffffff" : "#dddddd"
                style: root.transparent ? Text.Outline : Text.Normal
                styleColor: "#000000"
            }
            PlasmaComponents.Label {
                text: i18n("<font color='#4caf50'>■</font> Fan: %1%", root.currentPercent)
                textFormat: Text.RichText
                color: root.transparent ? "#ffffff" : "#dddddd"
                style: root.transparent ? Text.Outline : Text.Normal
                styleColor: "#000000"
            }
        }

        Canvas {
            id: graph
            readonly property real leftPad: 84
            readonly property real topPad: 10
            readonly property real bottomPad: 24
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: legend.bottom
            anchors.bottom: parent.bottom
            anchors.topMargin: 6
            anchors.rightMargin: 14
            anchors.bottomMargin: 4
            Component.onCompleted: root.graphItem = graph

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.font = "11px sans-serif";
                ctx.textBaseline = "middle";
                ctx.fillStyle = root.transparent ? "#ffffff" : "#dddddd";
                if (root.transparent) {
                    ctx.shadowColor = "rgba(0,0,0,0.9)";
                    ctx.shadowBlur = 3;
                }

                const plotW = width - leftPad;
                const plotH = height - topPad - bottomPad;
                const data = root.history;

                let maxVal = root.tickStep * 5;
                for (let i = 0; i < data.length; i++)
                    maxVal = Math.max(maxVal, data[i].rpm);
                const top = Math.ceil(maxVal / root.tickStep) * root.tickStep;
                const yAt = v => topPad + plotH - (v / top) * plotH;

                // Horizontal RPM labels; gridlines only when not transparent
                ctx.textAlign = "left";
                for (let v = 0; v <= top; v += root.tickStep) {
                    const y = yAt(v);
                    if (!root.transparent) {
                        ctx.strokeStyle = "rgba(255,255,255,0.15)";
                        ctx.lineWidth = 1;
                        ctx.beginPath();
                        ctx.moveTo(leftPad, y);
                        ctx.lineTo(width, y);
                        ctx.stroke();
                    }
                    ctx.fillText(String(v), 12, y);
                }

                if (data.length < 2)
                    return;

                const xAt = i => leftPad + plotW * i / (root.maxPoints - 1);

                function drawLine(key, color) {
                    ctx.strokeStyle = color;
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    for (let i = 0; i < data.length; i++) {
                        const y = yAt(data[i][key]);
                        if (i === 0)
                            ctx.moveTo(xAt(i), y);
                        else
                            ctx.lineTo(xAt(i), y);
                    }
                    ctx.stroke();
                }

                drawLine("percent", "#4caf50");
                drawLine("rpm", "#4f5bff");

                // Time labels along the bottom: start, middle (when there's room), latest
                ctx.fillStyle = root.transparent ? "#ffffff" : "#dddddd";
                ctx.textBaseline = "top";
                const last = data.length - 1;
                const mid = Math.floor(last / 2);
                ctx.textAlign = "left";
                ctx.fillText(root.timeLabel(data[0].t), 12, plotH + topPad + 6);
                ctx.textAlign = "center";
                if (xAt(mid) - leftPad > 80)
                    ctx.fillText(root.timeLabel(data[mid].t), xAt(mid), plotH + topPad + 6);
                ctx.textAlign = "center";
                ctx.fillText(root.timeLabel(data[last].t), Math.min(xAt(last), width - 30), plotH + topPad + 6);
            }
        }
    }
}
