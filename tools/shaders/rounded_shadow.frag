#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uBlur;           // key shadow blur in logical px
    float uSpread;         // key spread in logical px
    float uPad;            // quad padding around caster box in logical px
    vec4 uRadii;           // (topRight, bottomRight, topLeft, bottomLeft) logical px
    vec4 uColor;           // key shadow RGBA
    vec4 uAmbientColor;    // ambient shadow RGBA (alpha <= 0 disables ambient)
    vec2 uBoxSize;         // caster (width, height) logical px
    vec2 uOffset;          // key shadow (x, y) logical px
    float uAmbientBlur;    // ambient blur in logical px
    float uAmbientOffsetY; // ambient Y offset in logical px
};

// Abramowitz & Stegun 7.1.25 analytic erf approximation (smooth, banding-free).
float erfApprox(float x) {
    float s = sign(x);
    float a = abs(x);
    float t = 1.0 + (0.278393 + (0.230389 + 0.078108 * (a * a)) * a) * a;
    t *= t;
    return s - s / (t * t);
}

// Exact per-corner rounded-box signed distance in Y-down logical pixels.
// radii = (topRight, bottomRight, topLeft, bottomLeft)
float sdRoundedBox(vec2 p, vec2 halfSize, vec4 radii) {
    vec2 sideRadii = (p.x > 0.0) ? radii.xy : radii.zw;
    float r = (p.y > 0.0) ? sideRadii.y : sideRadii.x;
    r = clamp(r, 0.0, min(halfSize.x, halfSize.y));
    vec2 q = abs(p) - halfSize + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

// Single-pass analytic Gaussian integral over a rounded box.
// Uses exact per-corner SDF to prevent boxy corners at large blur and finite-extent
// slab + orthogonal normalization to stay accurate for small/narrow casters.
float shadowLayer(vec2 p, vec2 halfSize, vec4 radii, float blur) {
    if (halfSize.x <= 0.0 || halfSize.y <= 0.0) {
        return 0.0;
    }
    float sigma = max(blur * 0.5, 0.35);
    float invSqrt2Sigma = 0.70710678118 / sigma;
    float sd = sdRoundedBox(p, halfSize, radii);
    float minHalf = min(halfSize.x, halfSize.y);
    float maxHalf = max(halfSize.x, halfSize.y);
    float slab = 0.5 * (erfApprox((sd + 2.0 * minHalf) * invSqrt2Sigma) - erfApprox(sd * invSqrt2Sigma));
    float orthoScale = erfApprox(maxHalf * invSqrt2Sigma);
    return clamp(slab * orthoScale, 0.0, 1.0);
}

void main() {
    vec2 halfBox = uBoxSize * 0.5;
    vec2 totalSize = uBoxSize + vec2(2.0 * uPad);
    vec2 fragRel = (qt_TexCoord0 - vec2(0.5)) * totalSize;

    // Key shadow layer
    vec2 pKey = fragRel - uOffset;
    vec2 halfKey = halfBox + vec2(uSpread);
    vec4 radiiKey = max(vec4(0.0), uRadii + vec4(uSpread));
    float alphaKey = uColor.a * shadowLayer(pKey, halfKey, radiiKey, uBlur);
    vec4 keyPremul = vec4(uColor.rgb * alphaKey, alphaKey);

    // Ambient shadow layer
    vec4 ambPremul = vec4(0.0);
    if (uAmbientColor.a > 0.0001 && uAmbientBlur > 0.001) {
        vec2 pAmb = fragRel - vec2(0.0, uAmbientOffsetY);
        float alphaAmb = uAmbientColor.a * shadowLayer(pAmb, halfBox, uRadii, uAmbientBlur);
        ambPremul = vec4(uAmbientColor.rgb * alphaAmb, alphaAmb);
    }

    // Porter-Duff "key over ambient" in premultiplied alpha
    vec4 combined = keyPremul + ambPremul * (1.0 - keyPremul.a);

    // Guarantee smooth falloff to 0 before reaching the uPad quad boundary
    float padMask = 1.0;
    if (uPad > 0.0) {
        vec2 halfQuad = halfBox + vec2(uPad);
        float minEdge = min(halfQuad.x - abs(fragRel.x), halfQuad.y - abs(fragRel.y));
        float feather = clamp(uPad * 0.25, 1.0, 6.0);
        padMask = smoothstep(0.0, feather, minEdge);
    }

    fragColor = combined * (padMask * qt_Opacity);
}
