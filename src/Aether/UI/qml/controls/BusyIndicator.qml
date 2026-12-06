pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.BusyIndicator {
    id: control

    property int tone: AU.Tone.Primary
    property real indicatorSize: 18
    property color indicatorColor: control._resolvedToneColor

    property bool indeterminate: true
    property real from: 0.0
    property real to: 1.0
    property real value: 0.0
    readonly property real visualPosition: control.to > control.from
        ? Math.max(0.0, Math.min(1.0, (control.value - control.from) / (control.to - control.from)))
        : 0.0
    property real strokeWidth: 0
    property bool showTrack: !control.indeterminate
    property real trackGap: 4
    property bool wavy: false
    property real waveAmplitude: 2.0
    property real waveLength: 16.0
    property bool morphing: false
    property bool contained: false
    property bool semanticTrack: true
    property color trackColor: control._resolvedTrackColor

    readonly property color _resolvedToneColor: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.info
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.success
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warning
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.danger
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.onSurface
        : AU.ThemeScope.colors.primary))))

    readonly property color _resolvedTrackColor: !control.enabled
        ? Qt.rgba(AU.ThemeScope.colors.onSurface.r, AU.ThemeScope.colors.onSurface.g, AU.ThemeScope.colors.onSurface.b, 0.12)
        : (control.semanticTrack
            ? (control.tone === AU.Tone.Info ? AU.ThemeScope.colors.infoContainer
            : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.successContainer
            : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warningContainer
            : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.dangerContainer
            : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.surfaceContainerHighest
            : AU.ThemeScope.colors.secondaryContainer)))))
            : AU.ThemeScope.colors.surfaceContainerHighest)

    readonly property real _effectiveSize: Math.max(control.indicatorSize, 12)
    readonly property real _effectiveStroke: control.strokeWidth > 0
        ? control.strokeWidth
        : Math.max(2.0, Math.min(4.5, Math.round(control._effectiveSize * 0.115 * 2.0) * 0.5))
    readonly property bool _shouldShow: control.indeterminate || control.morphing ? control.running : true

    property bool _initialized: false
    property real _lastVisualPos: 0.0
    property real _waveAmpFactor: control.wavy && control.enabled ? 1.0 : 0.0
    property real _indeterminatePhase: 0.12
    property real _wavePhase: 0.0
    property real _morphPhase: 0.0
    property real _completionPulse: 0.0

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
        duration: 5332
        loops: Animation.Infinite
        running: control.running && control.indeterminate && !control.morphing && control.visible && !AU.Theme.reduceMotion && control.AU.ViewportActivity.active
    }

    NumberAnimation {
        target: control
        property: "_wavePhase"
        from: 0.0
        to: 1.0
        duration: 1350
        loops: Animation.Infinite
        running: control.wavy && !control.morphing && control.enabled && control.visible && !AU.Theme.reduceMotion && control.AU.ViewportActivity.active
                 && (control.indeterminate ? control.running : (progressSpring.value > 0.005 && progressSpring.value < 0.995))
    }

    NumberAnimation {
        target: control
        property: "_morphPhase"
        from: 0.0
        to: 1.0
        duration: 3250
        loops: Animation.Infinite
        running: control.running && control.morphing && control.visible && !AU.Theme.reduceMotion && control.AU.ViewportActivity.active
    }

    SequentialAnimation {
        id: pulseAnim
        NumberAnimation {
            target: control
            property: "_completionPulse"
            from: 0.0
            to: 1.0
            duration: 480
            easing.type: Easing.OutCubic
        }
        PropertyAction {
            target: control
            property: "_completionPulse"
            value: 0.0
        }
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion) {
                progressSpring.snapTo(control.visualPosition)
                control._indeterminatePhase = 0.12
            }
        }
    }

    onVisualPositionChanged: {
        if (control._initialized && !control.indeterminate && !control.morphing && !AU.Theme.reduceMotion
            && control._lastVisualPos < 0.995 && control.visualPosition >= 0.995) {
            pulseAnim.restart()
        }
        control._lastVisualPos = control.visualPosition
    }

    Component.onCompleted: {
        control._lastVisualPos = control.visualPosition
        control._initialized = true
    }

    implicitWidth: control._effectiveSize
    implicitHeight: control._effectiveSize
    padding: 0

    contentItem: Item {
        id: contentRoot
        implicitWidth: control._effectiveSize
        implicitHeight: control._effectiveSize
        opacity: control._shouldShow ? 1.0 : 0.0
        scale: control._shouldShow ? 1.0 : 0.84
        visible: contentRoot.opacity > 0.001

        Behavior on opacity {
            enabled: !AU.Theme.reduceMotion
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            enabled: !AU.Theme.reduceMotion
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        Loader {
            id: rhiLoader
            anchors.fill: contentRoot
            active: AU.Theme.rhiAccelerated
            sourceComponent: Component {
                ShaderEffect {
                    readonly property vector4d uActiveColor: Qt.vector4d(control.indicatorColor.r, control.indicatorColor.g, control.indicatorColor.b, control.indicatorColor.a)
                    readonly property vector4d uTrackColor: Qt.vector4d(control.trackColor.r, control.trackColor.g, control.trackColor.b, control.trackColor.a)
                    readonly property size uSize: Qt.size(width, height)
                    readonly property real uProgress: AU.Theme.reduceMotion ? control.visualPosition : progressSpring.value
                    readonly property real uIndeterminate: control.indeterminate ? 1.0 : 0.0
                    readonly property real uIndeterminatePhase: AU.Theme.reduceMotion ? 0.12 : control._indeterminatePhase
                    readonly property real uWavy: control.wavy ? 1.0 : 0.0
                    readonly property real uWaveAmplitude: control.waveAmplitude
                    readonly property real uWaveAmplitudeFactor: control._waveAmpFactor
                    readonly property real uWaveLength: control.waveLength
                    readonly property real uWavePhase: control._wavePhase
                    readonly property real uMorphing: control.morphing ? 1.0 : 0.0
                    readonly property real uContained: control.contained ? 1.0 : 0.0
                    readonly property real uMorphPhase: AU.Theme.reduceMotion ? 0.0 : control._morphPhase
                    readonly property real uStrokeWidth: control._effectiveStroke
                    readonly property real uTrackGap: control.trackGap
                    readonly property real uShowTrack: control.showTrack ? 1.0 : 0.0
                    readonly property real uCompletionPulse: control._completionPulse

                    fragmentShader: "qrc:/qt/qml/Aether/UI/assets/circular_progress.frag.qsb"
                }
            }
        }

        Loader {
            id: fallbackLoader
            anchors.fill: contentRoot
            active: !AU.Theme.rhiAccelerated
            sourceComponent: Component {
                AU.CircularProgressPainter {
                    progress: AU.Theme.reduceMotion ? control.visualPosition : progressSpring.value
                    indeterminate: control.indeterminate
                    indeterminatePhase: AU.Theme.reduceMotion ? 0.12 : control._indeterminatePhase
                    wavy: control.wavy
                    waveAmplitude: control.waveAmplitude
                    waveAmplitudeFactor: control._waveAmpFactor
                    waveLength: control.waveLength
                    wavePhase: control._wavePhase
                    morphing: control.morphing
                    contained: control.contained
                    morphPhase: AU.Theme.reduceMotion ? 0.0 : control._morphPhase
                    strokeWidth: control._effectiveStroke
                    trackGap: control.trackGap
                    showTrack: control.showTrack
                    activeColor: control.indicatorColor
                    trackColor: control.trackColor
                    completionPulse: control._completionPulse
                }
            }
        }
    }
}
