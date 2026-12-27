#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uRadius;
    float uTopRadius;
    float uStrength;
    vec4 uTint;
};

float sdRoundedBox(vec2 p, vec2 b, vec4 r) {
    vec2 rr = (p.x > 0.0) ? r.xy : r.zw;
    float rad = (p.y > 0.0) ? rr.y : rr.x;
    vec2 q = abs(p) - b + rad;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - rad;
}

void main() {
    vec2 halfSize = uSize * 0.5;
    vec2 p = (qt_TexCoord0 - 0.5) * uSize;

    float maxR = min(halfSize.x, halfSize.y);
    float tr = clamp(uTopRadius, 0.0, maxR);
    float br = clamp(uRadius, 0.0, maxR);

    // (top-right, bottom-right, top-left, bottom-left)
    vec4 radii = vec4(tr, br, tr, br);
    float d = sdRoundedBox(p, halfSize, radii);

    // Crisp anti-aliased interior mask
    float inside = 1.0 - smoothstep(-0.75, 0.75, d);
    if (inside <= 0.001) {
        fragColor = vec4(0.0);
        return;
    }

    // Approximate inward surface normal along the rounded silhouette
    vec2 eps = vec2(1.0, 0.0);
    vec2 grad = vec2(
        sdRoundedBox(p + eps.xy, halfSize, radii) - sdRoundedBox(p - eps.xy, halfSize, radii),
        sdRoundedBox(p + eps.yx, halfSize, radii) - sdRoundedBox(p - eps.yx, halfSize, radii)
    );
    vec2 n = normalize(grad + vec2(1e-5));

    // Directional Fresnel rim: soft top-left specular bevel + subtle bottom caustic
    float outerLip = smoothstep(-1.75, -0.25, d) * inside;
    float innerHalo = smoothstep(-7.5, -0.8, d) * inside;

    float topCatch = pow(clamp(dot(n, normalize(vec2(-0.28, -0.96))), 0.0, 1.0), 1.6);
    float botCaustic = pow(clamp(dot(n, normalize(vec2(0.18, 0.98))), 0.0, 1.0), 2.2);

    float rimAlpha = outerLip * (0.075 + 0.19 * topCatch + 0.065 * botCaustic);
    float haloAlpha = innerHalo * (0.02 + 0.045 * topCatch);
    float topSheen = exp(-max(0.0, qt_TexCoord0.y) * 5.5) * 0.045 * inside;

    float alpha = clamp((rimAlpha + haloAlpha + topSheen) * uStrength, 0.0, 0.42);
    vec3 col = mix(vec3(1.0), uTint.rgb, 0.18);

    fragColor = vec4(col * alpha, alpha) * qt_Opacity;
}
