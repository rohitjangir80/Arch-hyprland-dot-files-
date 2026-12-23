import QtQuick

Item {
    id: chart
    required property string title
    required property var samples
    property color tint: "#30497e"
    width: 94
    height: 60
    Text {
        color: "white"
        text: chart.title
        font.pixelSize: 12
    }
    Text {
        color: "white"
        anchors.right: parent.right
        text: chart.samples.length ? Math.round(chart.samples[chart.samples.length - 1] * 100) + "%" : "–"
        font.pixelSize: 12
    }
    onSamplesChanged: graph.requestPaint()
    Canvas {
        id: graph
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            const n = chart.samples.length;
            c.beginPath();
            for (let i = 0; i < n; ++i) {
                const x = i * width / Math.max(1, n - 1);
                const y = height - 3 - 38 * chart.samples[i];
                if (i)
                    c.lineTo(x, y);
                else
                    c.moveTo(x, y);
            }
            c.strokeStyle = chart.tint;
            c.lineWidth = 2;
            c.stroke();
        }
    }
}
