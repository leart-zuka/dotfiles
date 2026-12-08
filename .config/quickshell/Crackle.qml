import QtQuick

// Jinx-style electric arc: a pink bolt with a cyan ghost and stray sparks,
// strung between two little electrodes. Calm when nothing plays, wild when
// something does, and it jolts on track changes.
Canvas {
    id: root
    property real energy: 0.15                  // 0..1
    property real kick: 0                       // short extra jolt
    readonly property real level: Math.min(1.6, energy + kick)
    Behavior on energy { NumberAnimation { duration: 500 } }

    implicitWidth: 58
    implicitHeight: Theme.pillHeight - 10

    function clampY(y) { return Math.max(1.5, Math.min(height - 1.5, y)) }

    // zigzag from a to b; displacement tapers to zero at both ends
    function bolt(x0, y0, x1, y1, amp, segs) {
        const pts = [[x0, y0]];
        const dx = (x1 - x0) / segs;
        for (let i = 1; i < segs; i++) {
            const t = i / segs;
            const env = Math.sin(Math.PI * t);
            pts.push([x0 + dx * i + (Math.random() - 0.5) * dx * 0.7,
                      clampY(y0 + (y1 - y0) * t + (Math.random() - 0.5) * 2 * amp * env)]);
        }
        pts.push([x1, y1]);
        return pts;
    }

    function trace(ctx, pts, color, width) {
        ctx.strokeStyle = color;
        ctx.lineWidth = width;
        ctx.beginPath();
        ctx.moveTo(pts[0][0], pts[0][1]);
        for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]);
        ctx.stroke();
    }

    // glow = a few wide translucent passes (canvas shadowBlur is slow and boxy)
    function glowTrace(ctx, pts, rgb, width) {
        trace(ctx, pts, `rgba(${rgb},0.10)`, width + 5);
        trace(ctx, pts, `rgba(${rgb},0.22)`, width + 2.5);
        trace(ctx, pts, `rgba(${rgb},0.95)`, width);
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const w = width, h = height, cy = h / 2;
        const amp = h * (0.05 + 0.4 * level);
        ctx.lineCap = "round";
        ctx.lineJoin = "miter";

        // cyan ghost arc
        trace(ctx, bolt(3, cy, w - 3, cy, amp * 0.75, 9), "rgba(51,225,237,0.18)", 3);
        trace(ctx, bolt(3, cy, w - 3, cy, amp * 0.75, 9), "rgba(51,225,237,0.6)", 0.9);

        // main pink arc + white-hot core
        const main = bolt(3, cy, w - 3, cy, amp, 12);
        glowTrace(ctx, main, "255,61,154", 1.5);
        trace(ctx, main, "rgba(255,235,246,0.9)", 0.6);

        // stray sparks jumping off the arc
        if (Math.random() < 0.15 + 0.55 * level) {
            const n = 1 + Math.floor(Math.random() * 2 * level);
            for (let i = 0; i < n; i++) {
                const p = main[2 + Math.floor(Math.random() * (main.length - 4))];
                const tx = p[0] + (Math.random() - 0.5) * 12;
                const ty = clampY(p[1] + (Math.random() < 0.5 ? -1 : 1) * (3 + Math.random() * h * 0.4));
                const pink = Math.random() < 0.5;
                trace(ctx, bolt(p[0], p[1], tx, ty, 2.5, 3),
                      pink ? "rgba(255,61,154,0.9)" : "rgba(51,225,237,0.9)", 0.9);
            }
        }

        // electrodes
        ctx.fillStyle = "rgba(255,61,154,0.25)";
        ctx.beginPath(); ctx.arc(3, cy, 3.2, 0, 2 * Math.PI); ctx.fill();
        ctx.fillStyle = "#ff3d9a";
        ctx.beginPath(); ctx.arc(3, cy, 1.8, 0, 2 * Math.PI); ctx.fill();
        ctx.fillStyle = "rgba(51,225,237,0.25)";
        ctx.beginPath(); ctx.arc(w - 3, cy, 3.2, 0, 2 * Math.PI); ctx.fill();
        ctx.fillStyle = "#33e1ed";
        ctx.beginPath(); ctx.arc(w - 3, cy, 1.8, 0, 2 * Math.PI); ctx.fill();
    }

    // choppy frame rate on purpose: electricity looks better stuttery
    Timer {
        interval: root.level > 0.5 ? 55 : 140
        running: root.visible
        repeat: true
        onTriggered: root.requestPaint()
    }

    NumberAnimation {
        id: jolt
        target: root; property: "kick"
        from: 0.9; to: 0
        duration: 800
        easing.type: Easing.OutQuad
    }

    Connections {
        target: MediaState
        function onTitleChanged() { if (MediaState.title !== "") jolt.restart() }
    }
}
