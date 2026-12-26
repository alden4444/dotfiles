pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../config"

// Live Material 3 Expressive design system singleton.
// Grounded strictly in Phase 1's ~/.local/state/quickshell/user/generated/m3x-tokens.json.
Singleton {
    id: root

    property bool gameMode: false
    property bool isDark: true
    property string mode: "dark"
    property string sourceColor: "#888888"

    // ── 1. Official M3 HCT Tonal Surface & Container Hierarchy (Pure Opaque M3X) ──
    property color m3Surface: "#131313"
    property color m3SurfaceDim: "#131313"
    property color m3SurfaceBright: "#393939"
    property color m3SurfaceContainerLowest: "#0e0e0e"
    property color m3SurfaceContainerLow: "#1b1b1b"
    property color m3SurfaceContainer: "#1f1f1f"
    property color m3SurfaceContainerHigh: "#2a2a2a"
    property color m3SurfaceContainerHighest: "#353535"
    property color m3SurfaceVariant: "#474747"
    property color m3SurfaceTint: "#ffffff"
    property color m3OnSurface: "#e2e2e2"
    property color m3OnSurfaceVariant: "#c6c6c6"
    property color m3Background: "#131313"
    property color m3OnBackground: "#e2e2e2"
    property color m3Outline: "#919191"
    property color m3OutlineVariant: "#474747"

    property color m3Primary: "#b8cacd"
    property color m3OnPrimary: "#233336"
    property color m3PrimaryContainer: "#39494c"
    property color m3OnPrimaryContainer: "#d4e6e9"
    property color m3PrimaryFixed: "#d4e6e9"
    property color m3PrimaryFixedDim: "#b8cacd"
    property color m3OnPrimaryFixed: "#1b1b1b"
    property color m3OnPrimaryFixedVariant: "#474747"

    function lum(col) {
        return 0.2126 * col.r + 0.7152 * col.g + 0.0722 * col.b;
    }

    readonly property color m3PrimaryTone: lum(m3Primary) > 0.85 ? blend(m3Surface, m3Primary, 0.82) : m3Primary
    readonly property color m3OnPrimaryTone: lum(m3PrimaryTone) > 0.48 ? m3OnPrimary : "#f4f6f6"

    property color m3Secondary: "#c6c6c6"
    property color m3OnSecondary: "#303030"
    property color m3SecondaryContainer: "#474747"
    property color m3OnSecondaryContainer: "#e2e2e2"
    property color m3SecondaryFixed: "#e2e2e2"
    property color m3SecondaryFixedDim: "#c6c6c6"
    property color m3OnSecondaryFixed: "#1b1b1b"
    property color m3OnSecondaryFixedVariant: "#474747"

    property color m3Tertiary: "#e2e2e2"
    property color m3OnTertiary: "#303030"
    property color m3TertiaryContainer: "#919191"
    property color m3OnTertiaryContainer: "#000000"
    property color m3TertiaryFixed: "#ffffff"
    property color m3TertiaryFixedDim: "#e2e2e2"
    property color m3OnTertiaryFixed: "#1b1b1b"
    property color m3OnTertiaryFixedVariant: "#474747"

    property color m3Error: "#ffb4ab"
    property color m3OnError: "#690005"
    property color m3ErrorContainer: "#93000a"
    property color m3OnErrorContainer: "#ffdad6"

    property color m3InverseSurface: "#e2e2e2"
    property color m3InverseOnSurface: "#303030"
    property color m3InversePrimary: "#5e5e5e"
    property color m3Scrim: "#000000"
    property color m3Shadow: "#000000"

    property color m3Success: "#8ad6a0"
    property color m3OnSuccess: "#003919"
    property color m3SuccessContainer: "#005227"
    property color m3OnSuccessContainer: "#a5f2ba"
    property color m3Warning: "#f0c975"
    property color m3OnWarning: "#412d00"
    property color m3WarningContainer: "#5d4200"
    property color m3OnWarningContainer: "#ffdf9e"

    // ── 2. Official M3 State Layer Opacities ─────────────────────────────────
    property real stateHover: 0.08
    property real stateFocus: 0.10
    property real statePressed: 0.10
    property real stateDragged: 0.16
    property real stateDisabledContainer: 0.12
    property real stateDisabledContent: 0.38

    function withAlpha(col, a) {
        return Qt.rgba(col.r, col.g, col.b, a);
    }

    function blend(baseCol, overlayCol, t) {
        return Qt.rgba(
            baseCol.r * (1 - t) + overlayCol.r * t,
            baseCol.g * (1 - t) + overlayCol.g * t,
            baseCol.b * (1 - t) + overlayCol.b * t,
            1.0
        );
    }

    // Subtle 1px tonal edge stroke for floating M3 surfaces over arbitrary wallpapers
    readonly property color floatingEdge: withAlpha(m3OutlineVariant, isDark ? 0.34 : 0.48)
    readonly property color ambientShadow: withAlpha(m3Shadow, isDark ? 0.38 : 0.18)
    readonly property bool shadowsEnabled: !gameMode && !ShellConfig.reducedMotion

    // ── 3. Official M3 Expressive 10-Step Shape Corner Scale (dp/px) ─────────
    property int cornerNone: 0
    property int cornerExtraSmall: 4
    property int cornerSmall: 8
    property int cornerMedium: 12
    property int cornerLarge: 16
    property int cornerLargeIncreased: 20
    property int cornerExtraLarge: 28
    property int cornerExtraLargeIncreased: 32
    property int cornerExtraExtraLarge: 48
    property int cornerFull: 9999

    // ── 4. Official M3 4dp Spacing Grid ──────────────────────────────────────
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 20
    readonly property int s6: 24
    readonly property int s7: 28
    readonly property int s8: 32
    readonly property int s12: 48

    // ── 5. Official M3 Expressive Typography (Google Sans Flex) ──────────────
    property string fontSans: "Google Sans Flex"
    property string fontDisplay: "Google Sans Display"
    property string fontIcon: "Material Symbols Rounded"
    property string fontMono: "Google Sans Code"

    readonly property int weightRegular: 400
    readonly property int weightMedium: 500
    readonly property int weightEmphasized: 600
    readonly property int weightBold: 700
    // Dark-mode optical grade compensation prevents white-on-dark haloing without reflow
    readonly property int opticalGrad: isDark ? -25 : 0

    // ── 6. Official M3 Expressive Physics Springs (Mass = 1.0) ───────────────
    property real fastSpatialDamping: 0.6
    property real fastSpatialStiffness: 800
    property real defaultSpatialDamping: 0.8
    property real defaultSpatialStiffness: 380
    property real slowSpatialDamping: 0.8
    property real slowSpatialStiffness: 200

    property real fastEffectsDamping: 1.0
    property real fastEffectsStiffness: 3800
    property real defaultEffectsDamping: 1.0
    property real defaultEffectsStiffness: 1600
    property real slowEffectsDamping: 1.0
    property real slowEffectsStiffness: 800

    function _springDurationMs(zeta, stiffness) {
        const z = Math.max(0.4, Math.min(1.0, zeta));
        const w0 = Math.sqrt(Math.max(1.0, stiffness));
        return Math.round((6.907755 / (z * w0)) * 1000);
    }

    // Analytical damped harmonic oscillator step response converted into an 8-segment
    // cubic Hermite-to-Bezier spline (safe for Qt 6.12's spline solver).
    function _springSpline(zeta, stiffness) {
        const n = 8;
        const z = Math.max(0.4, Math.min(1.0, zeta));
        const w0 = Math.sqrt(Math.max(1.0, stiffness));
        const T = 6.907755 / (z * w0);
        const w = w0 * T;
        const under = z < 0.999;
        const wd = under ? w * Math.sqrt(1 - z * z) : 0;
        const k = under ? (z * w / wd) : 0;

        function val(u) {
            return under
                ? 1 - Math.exp(-z * w * u) * (Math.cos(wd * u) + k * Math.sin(wd * u))
                : 1 - (1 + w * u) * Math.exp(-w * u);
        }
        function slope(u) {
            return under
                ? (w * w / wd) * Math.exp(-z * w * u) * Math.sin(wd * u)
                : w * w * u * Math.exp(-w * u);
        }

        const pts = [];
        const h = 1 / n;
        for (let i = 0; i < n; i++) {
            const last = (i === n - 1);
            const u0 = i * h;
            const u1 = last ? 1 : (i + 1) * h;
            const y0 = val(u0);
            const y1 = last ? 1 : val(u1);
            const s0 = slope(u0);
            const s1 = last ? 0 : slope(u1);
            pts.push(
                u0 + h / 3, y0 + s0 * h / 3,
                u1 - h / 3, y1 - s1 * h / 3,
                u1, y1
            );
        }
        return pts;
    }

    readonly property var fastSpatialBezier: _springSpline(fastSpatialDamping, fastSpatialStiffness)
    readonly property int fastSpatialMs: _springDurationMs(fastSpatialDamping, fastSpatialStiffness)

    readonly property var defaultSpatialBezier: _springSpline(defaultSpatialDamping, defaultSpatialStiffness)
    readonly property int defaultSpatialMs: _springDurationMs(defaultSpatialDamping, defaultSpatialStiffness)

    readonly property var slowSpatialBezier: _springSpline(slowSpatialDamping, slowSpatialStiffness)
    readonly property int slowSpatialMs: _springDurationMs(slowSpatialDamping, slowSpatialStiffness)

    readonly property var fastEffectsBezier: _springSpline(fastEffectsDamping, fastEffectsStiffness)
    readonly property int fastEffectsMs: _springDurationMs(fastEffectsDamping, fastEffectsStiffness)

    readonly property var defaultEffectsBezier: _springSpline(defaultEffectsDamping, defaultEffectsStiffness)
    readonly property int defaultEffectsMs: _springDurationMs(defaultEffectsDamping, defaultEffectsStiffness)

    readonly property var slowEffectsBezier: _springSpline(slowEffectsDamping, slowEffectsStiffness)
    readonly property int slowEffectsMs: _springDurationMs(slowEffectsDamping, slowEffectsStiffness)

    function dur(ms) {
        return (ShellConfig.reducedMotion || gameMode) ? 0 : ms;
    }

    function _applyTokens(raw) {
        if (!raw) return;
        let d = null;
        try {
            d = JSON.parse(raw);
        } catch (e) {
            return;
        }
        if (!d) return;

        if (d.meta) {
            if (d.meta.is_dark_mode !== undefined) root.isDark = Boolean(d.meta.is_dark_mode);
            if (d.meta.mode) root.mode = String(d.meta.mode);
            if (d.meta.source_color) root.sourceColor = String(d.meta.source_color);
        }
        const c = d.colors;
        if (c) {
            if (c.surface) root.m3Surface = c.surface;
            if (c.surface_dim) root.m3SurfaceDim = c.surface_dim;
            if (c.surface_bright) root.m3SurfaceBright = c.surface_bright;
            if (c.surface_container_lowest) root.m3SurfaceContainerLowest = c.surface_container_lowest;
            if (c.surface_container_low) root.m3SurfaceContainerLow = c.surface_container_low;
            if (c.surface_container) root.m3SurfaceContainer = c.surface_container;
            if (c.surface_container_high) root.m3SurfaceContainerHigh = c.surface_container_high;
            if (c.surface_container_highest) root.m3SurfaceContainerHighest = c.surface_container_highest;
            if (c.surface_variant) root.m3SurfaceVariant = c.surface_variant;
            if (c.surface_tint) root.m3SurfaceTint = c.surface_tint;
            if (c.on_surface) root.m3OnSurface = c.on_surface;
            if (c.on_surface_variant) root.m3OnSurfaceVariant = c.on_surface_variant;
            if (c.background) root.m3Background = c.background;
            if (c.on_background) root.m3OnBackground = c.on_background;
            if (c.outline) root.m3Outline = c.outline;
            if (c.outline_variant) root.m3OutlineVariant = c.outline_variant;

            if (c.primary) root.m3Primary = c.primary;
            if (c.on_primary) root.m3OnPrimary = c.on_primary;
            if (c.primary_container) root.m3PrimaryContainer = c.primary_container;
            if (c.on_primary_container) root.m3OnPrimaryContainer = c.on_primary_container;
            if (c.primary_fixed) root.m3PrimaryFixed = c.primary_fixed;
            if (c.primary_fixed_dim) root.m3PrimaryFixedDim = c.primary_fixed_dim;
            if (c.on_primary_fixed) root.m3OnPrimaryFixed = c.on_primary_fixed;
            if (c.on_primary_fixed_variant) root.m3OnPrimaryFixedVariant = c.on_primary_fixed_variant;

            if (c.secondary) root.m3Secondary = c.secondary;
            if (c.on_secondary) root.m3OnSecondary = c.on_secondary;
            if (c.secondary_container) root.m3SecondaryContainer = c.secondary_container;
            if (c.on_secondary_container) root.m3OnSecondaryContainer = c.on_secondary_container;
            if (c.secondary_fixed) root.m3SecondaryFixed = c.secondary_fixed;
            if (c.secondary_fixed_dim) root.m3SecondaryFixedDim = c.secondary_fixed_dim;
            if (c.on_secondary_fixed) root.m3OnSecondaryFixed = c.on_secondary_fixed;
            if (c.on_secondary_fixed_variant) root.m3OnSecondaryFixedVariant = c.on_secondary_fixed_variant;

            if (c.tertiary) root.m3Tertiary = c.tertiary;
            if (c.on_tertiary) root.m3OnTertiary = c.on_tertiary;
            if (c.tertiary_container) root.m3TertiaryContainer = c.tertiary_container;
            if (c.on_tertiary_container) root.m3OnTertiaryContainer = c.on_tertiary_container;
            if (c.tertiary_fixed) root.m3TertiaryFixed = c.tertiary_fixed;
            if (c.tertiary_fixed_dim) root.m3TertiaryFixedDim = c.tertiary_fixed_dim;
            if (c.on_tertiary_fixed) root.m3OnTertiaryFixed = c.on_tertiary_fixed;
            if (c.on_tertiary_fixed_variant) root.m3OnTertiaryFixedVariant = c.on_tertiary_fixed_variant;

            if (c.error) root.m3Error = c.error;
            if (c.on_error) root.m3OnError = c.on_error;
            if (c.error_container) root.m3ErrorContainer = c.error_container;
            if (c.on_error_container) root.m3OnErrorContainer = c.on_error_container;

            if (c.inverse_surface) root.m3InverseSurface = c.inverse_surface;
            if (c.inverse_on_surface) root.m3InverseOnSurface = c.inverse_on_surface;
            if (c.inverse_primary) root.m3InversePrimary = c.inverse_primary;
            if (c.scrim) root.m3Scrim = c.scrim;
            if (c.shadow) root.m3Shadow = c.shadow;
        }
        const sem = d.semantic;
        if (sem) {
            if (sem.success) root.m3Success = sem.success;
            if (sem.on_success) root.m3OnSuccess = sem.on_success;
            if (sem.success_container) root.m3SuccessContainer = sem.success_container;
            if (sem.on_success_container) root.m3OnSuccessContainer = sem.on_success_container;
            if (sem.warning) root.m3Warning = sem.warning;
            if (sem.on_warning) root.m3OnWarning = sem.on_warning;
            if (sem.warning_container) root.m3WarningContainer = sem.warning_container;
            if (sem.on_warning_container) root.m3OnWarningContainer = sem.on_warning_container;
        }
        const sh = d.shape;
        if (sh) {
            if (sh.corner_none !== undefined) root.cornerNone = sh.corner_none;
            if (sh.corner_extra_small !== undefined) root.cornerExtraSmall = sh.corner_extra_small;
            if (sh.corner_small !== undefined) root.cornerSmall = sh.corner_small;
            if (sh.corner_medium !== undefined) root.cornerMedium = sh.corner_medium;
            if (sh.corner_large !== undefined) root.cornerLarge = sh.corner_large;
            if (sh.corner_large_increased !== undefined) root.cornerLargeIncreased = sh.corner_large_increased;
            if (sh.corner_extra_large !== undefined) root.cornerExtraLarge = sh.corner_extra_large;
            if (sh.corner_extra_large_increased !== undefined) root.cornerExtraLargeIncreased = sh.corner_extra_large_increased;
            if (sh.corner_extra_extra_large !== undefined) root.cornerExtraExtraLarge = sh.corner_extra_extra_large;
            if (sh.corner_full !== undefined) root.cornerFull = sh.corner_full;
        }
        const ty = d.typography;
        if (ty) {
            if (ty.plain_family) root.fontSans = ty.plain_family;
            if (ty.display_family) root.fontDisplay = ty.display_family;
            if (ty.icon_family) root.fontIcon = ty.icon_family;
            if (ty.mono_family) root.fontMono = ty.mono_family;
        }
        const mo = d.motion && d.motion.expressive;
        if (mo) {
            if (mo.fast_spatial) {
                root.fastSpatialDamping = mo.fast_spatial.damping;
                root.fastSpatialStiffness = mo.fast_spatial.stiffness;
            }
            if (mo.default_spatial) {
                root.defaultSpatialDamping = mo.default_spatial.damping;
                root.defaultSpatialStiffness = mo.default_spatial.stiffness;
            }
            if (mo.slow_spatial) {
                root.slowSpatialDamping = mo.slow_spatial.damping;
                root.slowSpatialStiffness = mo.slow_spatial.stiffness;
            }
            if (mo.fast_effects) {
                root.fastEffectsDamping = mo.fast_effects.damping;
                root.fastEffectsStiffness = mo.fast_effects.stiffness;
            }
            if (mo.default_effects) {
                root.defaultEffectsDamping = mo.default_effects.damping;
                root.defaultEffectsStiffness = mo.default_effects.stiffness;
            }
            if (mo.slow_effects) {
                root.slowEffectsDamping = mo.slow_effects.damping;
                root.slowEffectsStiffness = mo.slow_effects.stiffness;
            }
        }
        const st = d.state;
        if (st) {
            if (st.hover !== undefined) root.stateHover = st.hover;
            if (st.focus !== undefined) root.stateFocus = st.focus;
            if (st.pressed !== undefined) root.statePressed = st.pressed;
            if (st.dragged !== undefined) root.stateDragged = st.dragged;
            if (st.disabled_container !== undefined) root.stateDisabledContainer = st.disabled_container;
            if (st.disabled_content !== undefined) root.stateDisabledContent = st.disabled_content;
        }
    }

    FileView {
        id: tokenFile
        path: `${Quickshell.env("HOME")}/.local/state/quickshell/user/generated/m3x-tokens.json`
        blockLoading: true
        watchChanges: true
        onLoaded: root._applyTokens(tokenFile.text())
        onFileChanged: {
            tokenFile.reload();
            root._applyTokens(tokenFile.text());
        }
    }

    Component.onCompleted: _applyTokens(tokenFile.text())
}
