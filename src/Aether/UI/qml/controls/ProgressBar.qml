pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.ProgressBar {
    id: control

    property int tone: AU.Tone.Primary
    property real trackHeight: 4
    property bool wavy: false
    property bool showStopIndicator: true
    property real trackGap: 4
    property real waveAmplitude: 3
    property real waveLength: 32
    property bool semanticTrack: true

    readonly property color _toneColor: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.info
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.success
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warning
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.danger
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.onSurface
        : AU.ThemeScope.colors.primary))))

    readonly property color _fillColor: control.enabled
        ? control._toneColor
        : AU.Theme.withAlpha(AU.ThemeScope.colors.onSurface, 0.38)

    readonly property color _semanticTrackColor: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.infoContainer
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.successContainer
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warningContainer
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.dangerContainer
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.surfaceContainerHighest
        : AU.ThemeScope.colors.secondaryContainer))))

    readonly property color _trackColor: !control.enabled
        ? AU.Theme.withAlpha(AU.ThemeScope.colors.onSurface, 0.12)
        : (control.semanticTrack ? control._semanticTrackColor : AU.ThemeScope.colors.surfaceContainerHighest)

    readonly property real _effHeight: Math.max(control.trackHeight, 4)
    readonly property real _wavyExtra: control.wavy ? Math.max(0, control.waveAmplitude) * 2 + 2 : 0

    property bool _initialized: false
    property real _lastVisualPos: 0.0
    property real _waveAmpFactor: control.wavy && control.enabled ? 1.0 : 0.0
    property real _indeterminatePhase: 0.26
    property real _wavePhase: 0.0
    property real _completionSheen: -1.0

    Behavior on _waveAmpFactor {
        enabled: control.visible && !AU.Theme.reduceMotion
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    AU.SpringBehavior {
        id: progressSpring
        preset: "custom"
        stiffness: 420
        dampingRatio: 0.94
        targetValue: control.visualPosition
    }

    NumberAnimation {
        target: control
        property: "_indeterminatePhase"
        from: 0.0
        to: 1.0
        duration: 1800
        loops: Animation.Infinite
        running: control.indeterminate && control.visible && !AU.Theme.reduceMotion && control.AU.ViewportActivity.active
    }

    NumberAnimation {
        target: control
        property: "_wavePhase"
        from: 0.0
        to: 1.0
        duration: 1150
        loops: Animation.Infinite
        running: control.wavy && control.enabled && control.visible && !AU.Theme.reduceMotion && control.AU.ViewportActivity.active
                 && (control.indeterminate || (progressSpring.value > 0.005 && progressSpring.value < 0.995))
    }

    SequentialAnimation {
        id: sheenAnim
        NumberAnimation {
            target: control
            property: "_completionSheen"
            from: -0.25
            to: 1.25
            duration: 520
            easing.type: Easing.OutCubic
        }
        PropertyAction {
            target: control
            property: "_completionSheen"
            value: -1.0
        }
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion) {
                progressSpring.snapTo(control.visualPosition)
                control._indeterminatePhase = 0.26
            }
        }
    }

    onVisualPositionChanged: {
        if (control._initialized && !control.indeterminate && !AU.Theme.reduceMotion
            && control._lastVisualPos < 0.995 && control.visualPosition >= 0.995) {
            sheenAnim.restart()
        }
        control._lastVisualPos = control.visualPosition
    }

    onIndeterminateChanged: {
        if (control.indeterminate && AU.Theme.reduceMotion)
            control._indeterminatePhase = 0.26
    }

    Component.onCompleted: {
        control._lastVisualPos = control.visualPosition
        control._initialized = true
    }

    implicitWidth: 200
    implicitHeight: control._effHeight + control._wavyExtra
    padding: 0

    background: Item {
        implicitWidth: 200
        implicitHeight: control._effHeight + control._wavyExtra
    }

    contentItem: Item {
        id: progressContent
        implicitWidth: 200
        implicitHeight: control._effHeight + control._wavyExtra

        readonly property real _progressVal: AU.Theme.reduceMotion ? control.visualPosition : progressSpring.value
        readonly property real _indetPhaseVal: AU.Theme.reduceMotion ? 0.26 : control._indeterminatePhase

        Loader {
            id: rhiLoader
            anchors.fill: progressContent
            active: AU.Theme.rhiAccelerated
            sourceComponent: Component {
                ShaderEffect {
                    readonly property vector4d uActiveColor: Qt.vector4d(control._fillColor.r, control._fillColor.g, control._fillColor.b, control._fillColor.a)
                    readonly property vector4d uTrackColor: Qt.vector4d(control._trackColor.r, control._trackColor.g, control._trackColor.b, control._trackColor.a)
                    readonly property size uSize: Qt.size(width, height)
                    readonly property real uProgress: progressContent._progressVal
                    readonly property real uIndeterminate: control.indeterminate ? 1.0 : 0.0
                    readonly property real uIndeterminatePhase: progressContent._indetPhaseVal
                    readonly property real uWavy: control.wavy ? 1.0 : 0.0
                    readonly property real uWaveAmplitude: control.waveAmplitude
                    readonly property real uWaveAmplitudeFactor: control._waveAmpFactor
                    readonly property real uWaveLength: control.waveLength
                    readonly property real uWavePhase: control._wavePhase
                    readonly property real uTrackHeight: control._effHeight
                    readonly property real uTrackGap: control.trackGap
                    readonly property real uShowStopIndicator: control.showStopIndicator ? 1.0 : 0.0
                    readonly property real uCompletionSheen: control._completionSheen

                    fragmentShader: "qrc:/qt/qml/Aether/UI/assets/linear_progress.frag.qsb"
                }
            }
        }

        Loader {
            id: fallbackLoader
            anchors.fill: progressContent
            active: !AU.Theme.rhiAccelerated
            sourceComponent: Component {
                AU.LinearProgressPainter {
                    progress: progressContent._progressVal
                    indeterminate: control.indeterminate
                    indeterminatePhase: progressContent._indetPhaseVal
                    wavy: control.wavy
                    waveAmplitude: control.waveAmplitude
                    waveAmplitudeFactor: control._waveAmpFactor
                    waveLength: control.waveLength
                    wavePhase: control._wavePhase
                    trackHeight: control._effHeight
                    trackGap: control.trackGap
                    showStopIndicator: control.showStopIndicator
                    activeColor: control._fillColor
                    trackColor: control._trackColor
                    completionSheen: control._completionSheen
                }
            }
        }
    }
}
