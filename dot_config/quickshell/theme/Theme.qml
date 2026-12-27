pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../config"

// Design tokens. COLORS come live from ~/.config/quickshell/colors.json, which wallust
// rewrites on every theme switch (curated `cs`, dynamic `run`, or builtin `theme`).
// Read through FileView, so value changes hot-reload and the shell restyles WITHOUT a
// restart. Falls back to the Ariadne palette when the file's missing. The non-color
// tokens (spacing / typography / motion) live down here.
Singleton {
    id: root

    FileView {
        path: `${Quickshell.env("HOME")}/.config/quickshell/colors.json`
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: pal
            property string background: "#040e0d"
            property string foreground: "#f5e2c5"
            property string cursor: "#f5e2c5"
            property string color0: "#040e0d"
            property string color1: "#ff6048"
            property string color2: "#7ad9a8"
            property string color3: "#f5cd5b"
            property string color4: "#5fc8d4"
            property string color5: "#e89aa8"
            property string color6: "#3dd1b0"
            property string color7: "#c4b09a"
            property string color8: "#3a1a35"
            property string color9: "#ff6048"
            property string color10: "#7ad9a8"
            property string color11: "#f5cd5b"
            property string color12: "#5fc8d4"
            property string color13: "#e89aa8"
            property string color14: "#3dd1b0"
            property string color15: "#f5e2c5"
        }
    }

    // color helpers
    // Blend two colors (t=0 → a, t=1 → b). We derive the surface shades from the
    // palette this way so they adapt to any scheme, curated or dynamic.
    function mix(a, b, t) {
        return Qt.rgba(a.r * (1 - t) + b.r * t, a.g * (1 - t) + b.g * t, a.b * (1 - t) + b.b * t, 1);
    }
    // Same color at a given alpha (ink/glass derived from fg, so it adapts to light themes).
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    // Perceived luminance 0..1, used to pick readable ink on the accent.
    function lum(c) { return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; }

    // palette (straight from colors.json)
    readonly property color background: pal.background
    readonly property color foreground: pal.foreground
    readonly property color fg: foreground
    readonly property color accent: pal.color6

    readonly property color red: pal.color1
    readonly property color green: pal.color2
    readonly property color yellow: pal.color3
    readonly property color orange: pal.color3
    readonly property color blue: pal.color4
    readonly property color purple: pal.color5
    readonly property color aqua: pal.color6
    readonly property color grey0: pal.color8
    readonly property color grey2: pal.color7

    // DESIGN.md "Obsidian" token system. Build new UI from these; the legacy
    // tokens below stick around for back-compat 'til every surface is migrated.

    // color roles
    readonly property color accentDeep: Qt.darker(accent, 1.18)          // for pressed/active
    readonly property color onAccent: lum(accent) > 0.55 ? "#0b0b0b" : "#f6f6f6" // readable ink on accent

    // The shell (island + all its surfaces) is solid BLACK, so elevation is built from
    // relatives of black, NOT the wallpaper-tinted `background`: near-black greys that carry
    // a whisper of the fg hue so they still fit the scheme. `background` stays palette-derived
    // for the true desktop base (wallpaper fallback / scrim). Accents are untouched.
    readonly property color base: "#000000"

    // surface fills (base / panel / modal): opaque near-black elevation steps. The step size
    // is user-tunable (settings → Appearance → "Surface lift"); each level is roughly double
    // the one below so the three stay distinguishable at any setting.
    readonly property real surfaceStep: Config.surfaceTint / 100
    readonly property color surfaceBase: mix(base, foreground, surfaceStep)
    readonly property color surfacePanel: mix(base, foreground, surfaceStep * 2)
    readonly property color surfaceOverlay: mix(base, foreground, surfaceStep * 3.3)


    // ink (text/icon), derived from fg so it adapts to light schemes
    readonly property color inkPrimary: foreground
    readonly property color inkDim: alpha(foreground, Config.inkDimAlpha / 100)
    readonly property color inkFaint: alpha(foreground, Config.inkFaintAlpha / 100)

    // flat fill tints (solid-looking, NOT glass, nothing blurs behind them) +
    // hairline (borders/dividers). Derived from fg so they adapt to light schemes.
    readonly property color fillLow: alpha(foreground, Config.fillLowAlpha / 100)
    readonly property color fillHigh: alpha(foreground, Config.fillHighAlpha / 100)
    readonly property color hairline: alpha(foreground, Config.hairlineAlpha / 100)
    // legacy aliases (pre-flat name); move call sites over to fill* over time
    readonly property color glassLow: fillLow
    readonly property color glassHigh: fillHigh
    // flat translucent black dim behind modals (intentionally not palette-tinted; no blur)
    readonly property color scrim: Qt.rgba(0, 0, 0, Config.scrimOpacity / 100)

    // semantic (used rarely: battery low / errors / destructive confirms)
    readonly property color good: pal.color2
    readonly property color warn: pal.color3
    readonly property color bad: pal.color1

    // layering. Stacked surfaces are told apart by the fill step
    // (surfaceBase → surfacePanel → surfaceOverlay) + a hairline, plus the scrim
    // for modals, never by stacked shadows. The ONE depth cue is a single subtle
    // drop shadow on FLOATING surfaces (the island + popout panels) so they lift
    // off the wallpaper. Tokenized here, used identically everywhere. (No blur, ever.)
    readonly property color shadow: Qt.rgba(0, 0, 0, Config.shadowOpacity / 100) // floating-surface drop shadow
    readonly property real  shadowBlur: Config.shadowBlur / 100  // MultiEffect blur (0..1)
    readonly property int   shadowY: Config.shadowOffsetY        // vertical offset (px)
    readonly property int   shadowBlurMax: Config.shadowSpread   // MultiEffect blurMax (px)

    // radii (all user-tunable from settings → Appearance)
    readonly property int rSm: Config.radiusSmall     // inner controls
    readonly property int rMd: Config.radiusMedium    // cards / inner
    readonly property int rLg: Config.radiusLarge     // surfaces / panels
    readonly property int rXl: Config.radiusLarge + 6 // Material-You tiles / thick sliders
    readonly property int rPill: 999
    // the floating island's our signature surface, so it gets its own bigger corners
    readonly property int rIsland: Config.islandRadius          // collapsed pill
    readonly property int rIslandOpen: Config.islandRadiusOpen  // expanded card

    // spacing (base unit 4)
    readonly property int s1: Config.spacingUnit
    readonly property int s2: Config.spacingUnit * 2
    readonly property int s3: Config.spacingUnit * 3
    readonly property int s4: Config.spacingUnit * 4
    readonly property int s5: Config.spacingUnit * 6
    readonly property int s6: Config.spacingUnit * 8

    // typography
    readonly property string fontDisplay: Config.fontDisplay  // numerals / data labels
    readonly property string fontBody: Config.fontBody         // everything else
    readonly property string fontGlyph: "JetBrainsMono Nerd Font Propo" // nerd-font icons
    readonly property int fontSize: Config.fontSize                 // user-tunable (settings)
    // type scale (relative to fontSize so the settings slider scales it all)
    readonly property int fsDisplay: Math.round(fontSize * 2.4)
    readonly property int fsTitle: Math.round(fontSize * 1.35)
    readonly property int fsHeader: Math.round(fontSize * 1.2)   // menu/section headers, a touch under title
    readonly property real headerTracking: -0.4                  // tightened letter-spacing for headers
    readonly property int fsBody: fontSize
    readonly property int fsLabel: Math.round(fontSize * 0.9)
    readonly property int fsCaption: Math.round(fontSize * 0.78)
    // notch clock, scales with fontSize so the settings slider drives it too
    readonly property int fsClock: fontSize + 2       // collapsed time
    readonly property int fsClockBig: fontSize + 9    // expanded "hero" time
    // weights (400/500 only)
    readonly property int wRegular: 400
    readonly property int wMedium: 500
    readonly property int wSemiBold: 600

    // iconography
    readonly property int iconSize: Config.iconSize
    readonly property real iconStroke: Config.iconStroke / 10

    // MOTION. Every curve here is a real SPRING: the step response of a damped harmonic
    // oscillator, sampled and handed to Qt as a cubic bezier spline. That's what gives motion
    // the iOS feel — it starts from rest, accelerates, then SETTLES, overshooting a touch and
    // easing back when it's underdamped. A plain ease-out bezier can't do that: it creeps up
    // on the target from one side and stops dead.
    //
    // springCurve(zeta) builds one. zeta is the DAMPING RATIO:
    //   1.0 = critically damped, no overshoot  ·  < 1 = overshoots, then settles back
    //   0.85 subtle · 0.72 iOS-ish · 0.55 pronounced bounce
    // The decay is picked so the response has settled to ~0.1% by the END of the animation's
    // duration, so the curve finishes flat instead of being cut off mid-oscillation.
    // NOTE ON SEGMENT COUNT: Qt's bezier-spline solver CRASHES on an overshooting spline once
    // the segments get too short in x (12+ segments took the whole shell down; 10 was the last
    // that survived). 8 is the safe ceiling and still tracks the true spring to within ~1% of
    // its travel, which is invisible. Do NOT raise it.
    function springCurve(zeta, segments) {
        var n = segments || 8;
        var z = Math.max(0.4, Math.min(1.0, zeta));           // clamp: a hand-edited config must
        var w = 6.5 / z;                                      // never divide by zero into a NaN curve
        var under = z < 0.999;
        var wd = under ? w * Math.sqrt(1 - z * z) : 0;        // damped frequency
        var k = under ? (z * w / wd) : 0;
        function val(t) {
            return under ? 1 - Math.exp(-z * w * t) * (Math.cos(wd * t) + k * Math.sin(wd * t))
                         : 1 - (1 + w * t) * Math.exp(-w * t);
        }
        function slope(t) {
            return under ? (w * w / wd) * Math.exp(-z * w * t) * Math.sin(wd * t)
                         : w * w * t * Math.exp(-w * t);
        }
        // Sample it, then turn each span (value + tangent at both ends) into a cubic bezier
        // segment, control points a third of the step along the tangent. Qt walks the spline
        // as the easing curve, so the whole damped response survives, overshoot and all.
        var pts = [], h = 1 / n;
        for (var i = 0; i < n; i++) {
            var last = i === n - 1;
            var t0 = i * h, t1 = last ? 1 : (i + 1) * h;
            var y0 = val(t0), y1 = last ? 1 : val(t1);        // force the end to land exactly on 1
            var s0 = slope(t0), s1 = last ? 0 : slope(t1);
            pts.push(t0 + h / 3, y0 + s0 * h / 3,
                     t1 - h / 3, y1 - s1 * h / 3,
                     t1, y1);
        }
        return pts;
    }

    // spatial (position / size / scale: notch, panels, reflow) — the bouncy one. Bounce is
    // user-tunable (settings → Motion); 0% is dead flat, 100% is springy as it gets.
    // The three base durations are user-tunable too; the derived ones scale with the spring
    // so speeding the shell up moves everything together.
    readonly property real springDamping: 1.0 - (Config.motionBounce / 100) * 0.5
    readonly property var springBezier: springCurve(springDamping, 8)
    readonly property int dSpring: Config.motionSpring
    // effects (opacity / colour: fades, borders) — critically damped ON PURPOSE. A fade that
    // overshoots just clamps at 0/1 and lands early, which reads as an abrupt cut, not a bounce.
    readonly property var effectsBezier: springCurve(1.0, 8)
    readonly property int dEffects: Config.motionEffects
    readonly property int easeOut: Easing.OutCubic       // standard
    readonly property int easeInOut: Easing.InOutCubic
    readonly property int dFast: Config.motionFast       // micro / hover
    readonly property int dBase: Math.round(dSpring * 0.7)
    readonly property int dExpand: Math.round(dSpring * 1.2)
    readonly property int dEnter: Math.round(dSpring * 1.5)
    readonly property int stagger: Math.round(dSpring * 0.225)
    readonly property bool reducedMotion: Config.reducedMotion
    // Game Mode strips the shell's effects the same way it strips Hyprland's: every duration
    // collapses to 0 and the drop shadows (an FBO + a big blur per surface, every frame while
    // anything moves) switch off. Set from shell.qml so theme/ needn't import services/.
    property bool gameMode: false
    readonly property bool shadows: !gameMode
    // collapse durations when reduced motion is on
    function dur(d) { return (reducedMotion || gameMode) ? 0 : d; }

    // Legacy tokens (pre-Obsidian), still read by un-migrated components.
    // Migrate each surface to the tokens above, then prune these.
    readonly property color bg0: background
    readonly property color surface: surfaceBase
    readonly property color surfaceRaised: surfacePanel
    readonly property color subtext: inkDim
    readonly property int spacing: s2
    readonly property int radius: rSm
    readonly property string fontFamily: fontBody
    readonly property int animDuration: dFast

    // ── Official Material 3 Expressive (M3X) Live Token Pipeline ─────────────
    // Synced directly from ~/.local/state/quickshell/user/generated/m3x-tokens.json
    property bool m3IsDark: true
    property color m3Surface: "#131313"
    property color m3SurfaceDim: "#131313"
    property color m3SurfaceBright: "#393939"
    property color m3SurfaceContainerLowest: "#0e0e0e"
    property color m3SurfaceContainerLow: "#1b1b1b"
    property color m3SurfaceContainer: "#1f1f1f"
    property color m3SurfaceContainerHigh: "#2a2a2a"
    property color m3SurfaceContainerHighest: "#353535"
    property color m3SurfaceVariant: "#474747"
    property color m3OnSurface: "#e2e2e2"
    property color m3OnSurfaceVariant: "#c6c6c6"
    property color m3Outline: "#919191"
    property color m3OutlineVariant: "#474747"

    property color m3Primary: "#ffffff"
    property color m3OnPrimary: "#1b1b1b"
    property color m3PrimaryContainer: "#d4d4d4"
    property color m3OnPrimaryContainer: "#000000"
    property color m3PrimaryFixed: "#e2e2e2"
    property color m3PrimaryFixedDim: "#c6c6c6"

    // Follows matugen's primary token directly (crisp #ffffff white on monochrome wallpapers).
    readonly property color m3PrimaryTone: m3Primary
    readonly property color m3OnPrimaryTone: m3OnPrimary

    property color m3Secondary: "#c6c6c6"
    property color m3OnSecondary: "#1b1b1b"
    property color m3SecondaryContainer: "#474747"
    property color m3OnSecondaryContainer: "#e2e2e2"

    property color m3Tertiary: "#e2e2e2"
    property color m3OnTertiary: "#1b1b1b"
    property color m3TertiaryContainer: "#919191"
    property color m3OnTertiaryContainer: "#000000"

    property color m3Error: "#ffb4ab"
    property color m3OnError: "#690005"
    property color m3ErrorContainer: "#93000a"
    property color m3OnErrorContainer: "#ffdad6"

    property color m3InverseSurface: "#e2e2e2"
    property color m3InverseOnSurface: "#303030"
    property color m3InversePrimary: "#5e5e5e"
    property color m3Scrim: "#000000"

    // Official M3 Expressive Shape Scale (dp/px)
    property int m3CornerExtraSmall: 4
    property int m3CornerSmall: 8
    property int m3CornerMedium: 12
    property int m3CornerLarge: 16
    property int m3CornerLargeIncreased: 20
    property int m3CornerExtraLarge: 28
    property int m3CornerExtraLargeIncreased: 32
    property int m3CornerFull: 9999

    // Official M3 State Layer Opacities
    property real m3StateHover: 0.08
    property real m3StateFocus: 0.10
    property real m3StatePressed: 0.10

    // Official M3 Expressive Typography & Variable Icon Font
    property string m3FontSans: "Google Sans Flex"
    property string m3FontIcon: "Material Symbols Rounded"
    readonly property int m3OpticalGrad: m3IsDark ? -25 : 0

    // Official M3 Expressive Physics Springs (Analytical Damped Oscillator Splines)
    property real m3FastSpatialDamping: 0.6
    property real m3FastSpatialStiffness: 800
    property real m3DefaultSpatialDamping: 0.8
    property real m3DefaultSpatialStiffness: 380
    property real m3SlowSpatialDamping: 0.8
    property real m3SlowSpatialStiffness: 200
    property real m3FastEffectsDamping: 1.0
    property real m3FastEffectsStiffness: 3800
    property real m3DefaultEffectsDamping: 1.0
    property real m3DefaultEffectsStiffness: 1600

    function _m3SpringMs(zeta, stiffness) {
        const z = Math.max(0.4, Math.min(1.0, zeta));
        const w0 = Math.sqrt(Math.max(1.0, stiffness));
        return Math.round((6.907755 / (z * w0)) * 1000);
    }

    function _m3SpringSpline(zeta, stiffness) {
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
            pts.push(u0 + h / 3, y0 + s0 * h / 3, u1 - h / 3, y1 - s1 * h / 3, u1, y1);
        }
        return pts;
    }

    readonly property var m3FastSpatialBezier: _m3SpringSpline(m3FastSpatialDamping, m3FastSpatialStiffness)
    readonly property int m3FastSpatialMs: _m3SpringMs(m3FastSpatialDamping, m3FastSpatialStiffness)
    readonly property var m3DefaultSpatialBezier: _m3SpringSpline(m3DefaultSpatialDamping, m3DefaultSpatialStiffness)
    readonly property int m3DefaultSpatialMs: _m3SpringMs(m3DefaultSpatialDamping, m3DefaultSpatialStiffness)
    readonly property var m3SlowSpatialBezier: _m3SpringSpline(m3SlowSpatialDamping, m3SlowSpatialStiffness)
    readonly property int m3SlowSpatialMs: _m3SpringMs(m3SlowSpatialDamping, m3SlowSpatialStiffness)
    readonly property var m3FastEffectsBezier: _m3SpringSpline(m3FastEffectsDamping, m3FastEffectsStiffness)
    readonly property int m3FastEffectsMs: _m3SpringMs(m3FastEffectsDamping, m3FastEffectsStiffness)
    readonly property var m3DefaultEffectsBezier: _m3SpringSpline(m3DefaultEffectsDamping, m3DefaultEffectsStiffness)
    readonly property int m3DefaultEffectsMs: _m3SpringMs(m3DefaultEffectsDamping, m3DefaultEffectsStiffness)

    // Expressive underdamped spring with unmistakable physical overshoot (workspace morph, OSD, notification pop)
    readonly property var m3OvershootBezier: _m3SpringSpline(0.52, 740)
    readonly property int m3OvershootMs: _m3SpringMs(0.52, 740)

    // Borderless M3X Ambient Elevation Shadows
    readonly property color m3ShadowColor: Qt.rgba(0, 0, 0, 0.48)
    readonly property color m3ShadowPillColor: Qt.rgba(0, 0, 0, 0.40)
    readonly property real m3ShadowBlur: 1.0
    readonly property int m3ShadowPillY: 4
    readonly property int m3ShadowPillMax: 26
    readonly property int m3ShadowSheetY: 10
    readonly property int m3ShadowSheetMax: 44

    // Official M3 Expressive Cookie / Scallop SVG Shape Generator (`r(theta) = R * (1 + amp * cos(lobes * theta))`)
    // Pure analytical Hermite-to-Bezier spline (4 segments per lobe), zero new QML types required.
    function m3ScallopPath(size, lobes, amp) {
        const s = Math.max(8, size || 40);
        const k = Math.max(4, lobes || 8);
        const a = (amp !== undefined) ? amp : 0.10;
        const cx = s / 2;
        const cy = s / 2;
        const R = (s / 2) / (1 + a);
        const segs = k * 4;
        const dth = (Math.PI * 2) / segs;

        function pt(th) {
            const r = R * (1 + a * Math.cos(k * th));
            const dr = -R * a * k * Math.sin(k * th);
            const c = Math.cos(th);
            const sn = Math.sin(th);
            return {
                x: cx + r * c,
                y: cy + r * sn,
                tx: dr * c - r * sn,
                ty: dr * sn + r * c
            };
        }

        const p0 = pt(0);
        let d = `M ${p0.x.toFixed(2)},${p0.y.toFixed(2)}`;
        let prev = p0;
        const scale = dth / 3;
        for (let i = 1; i <= segs; i++) {
            const cur = (i === segs) ? p0 : pt(i * dth);
            const c1x = prev.x + prev.tx * scale;
            const c1y = prev.y + prev.ty * scale;
            const c2x = cur.x - cur.tx * scale;
            const c2y = cur.y - cur.ty * scale;
            d += ` C ${c1x.toFixed(2)},${c1y.toFixed(2)} ${c2x.toFixed(2)},${c2y.toFixed(2)} ${cur.x.toFixed(2)},${cur.y.toFixed(2)}`;
            prev = cur;
        }
        return d + " Z";
    }

    function _applyM3Tokens(raw) {
        if (!raw) return;
        let d = null;
        try { d = JSON.parse(raw); } catch (e) { return; }
        if (!d) return;
        if (d.meta && d.meta.is_dark_mode !== undefined) root.m3IsDark = Boolean(d.meta.is_dark_mode);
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
            if (c.on_surface) root.m3OnSurface = c.on_surface;
            if (c.on_surface_variant) root.m3OnSurfaceVariant = c.on_surface_variant;
            if (c.outline) root.m3Outline = c.outline;
            if (c.outline_variant) root.m3OutlineVariant = c.outline_variant;
            if (c.primary) root.m3Primary = c.primary;
            if (c.on_primary) root.m3OnPrimary = c.on_primary;
            if (c.primary_container) root.m3PrimaryContainer = c.primary_container;
            if (c.on_primary_container) root.m3OnPrimaryContainer = c.on_primary_container;
            if (c.primary_fixed) root.m3PrimaryFixed = c.primary_fixed;
            if (c.primary_fixed_dim) root.m3PrimaryFixedDim = c.primary_fixed_dim;
            if (c.secondary) root.m3Secondary = c.secondary;
            if (c.on_secondary) root.m3OnSecondary = c.on_secondary;
            if (c.secondary_container) root.m3SecondaryContainer = c.secondary_container;
            if (c.on_secondary_container) root.m3OnSecondaryContainer = c.on_secondary_container;
            if (c.tertiary) root.m3Tertiary = c.tertiary;
            if (c.on_tertiary) root.m3OnTertiary = c.on_tertiary;
            if (c.tertiary_container) root.m3TertiaryContainer = c.tertiary_container;
            if (c.on_tertiary_container) root.m3OnTertiaryContainer = c.on_tertiary_container;
            if (c.error) root.m3Error = c.error;
            if (c.on_error) root.m3OnError = c.on_error;
            if (c.error_container) root.m3ErrorContainer = c.error_container;
            if (c.on_error_container) root.m3OnErrorContainer = c.on_error_container;
            if (c.inverse_surface) root.m3InverseSurface = c.inverse_surface;
            if (c.inverse_on_surface) root.m3InverseOnSurface = c.inverse_on_surface;
            if (c.inverse_primary) root.m3InversePrimary = c.inverse_primary;
            if (c.scrim) root.m3Scrim = c.scrim;
        }
        const sh = d.shape;
        if (sh) {
            if (sh.corner_extra_small !== undefined) root.m3CornerExtraSmall = sh.corner_extra_small;
            if (sh.corner_small !== undefined) root.m3CornerSmall = sh.corner_small;
            if (sh.corner_medium !== undefined) root.m3CornerMedium = sh.corner_medium;
            if (sh.corner_large !== undefined) root.m3CornerLarge = sh.corner_large;
            if (sh.corner_large_increased !== undefined) root.m3CornerLargeIncreased = sh.corner_large_increased;
            if (sh.corner_extra_large !== undefined) root.m3CornerExtraLarge = sh.corner_extra_large;
            if (sh.corner_extra_large_increased !== undefined) root.m3CornerExtraLargeIncreased = sh.corner_extra_large_increased;
            if (sh.corner_full !== undefined) root.m3CornerFull = sh.corner_full;
        }
        const ty = d.typography;
        if (ty) {
            if (ty.plain_family) root.m3FontSans = ty.plain_family;
            if (ty.icon_family) root.m3FontIcon = ty.icon_family;
        }
        const mo = d.motion && d.motion.expressive;
        if (mo) {
            if (mo.fast_spatial) { root.m3FastSpatialDamping = mo.fast_spatial.damping; root.m3FastSpatialStiffness = mo.fast_spatial.stiffness; }
            if (mo.default_spatial) { root.m3DefaultSpatialDamping = mo.default_spatial.damping; root.m3DefaultSpatialStiffness = mo.default_spatial.stiffness; }
            if (mo.slow_spatial) { root.m3SlowSpatialDamping = mo.slow_spatial.damping; root.m3SlowSpatialStiffness = mo.slow_spatial.stiffness; }
            if (mo.fast_effects) { root.m3FastEffectsDamping = mo.fast_effects.damping; root.m3FastEffectsStiffness = mo.fast_effects.stiffness; }
            if (mo.default_effects) { root.m3DefaultEffectsDamping = mo.default_effects.damping; root.m3DefaultEffectsStiffness = mo.default_effects.stiffness; }
        }
        const st = d.state;
        if (st) {
            if (st.hover !== undefined) root.m3StateHover = st.hover;
            if (st.focus !== undefined) root.m3StateFocus = st.focus;
            if (st.pressed !== undefined) root.m3StatePressed = st.pressed;
        }
    }

    FileView {
        id: m3TokenFile
        path: `${Quickshell.env("HOME")}/.local/state/quickshell/user/generated/m3x-tokens.json`
        blockLoading: true
        watchChanges: true
        onLoaded: root._applyM3Tokens(m3TokenFile.text())
        onFileChanged: {
            m3TokenFile.reload();
            root._applyM3Tokens(m3TokenFile.text());
        }
    }

    Component.onCompleted: _applyM3Tokens(m3TokenFile.text())
}
