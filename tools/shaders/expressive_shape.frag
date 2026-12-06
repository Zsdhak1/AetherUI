#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uFillColor;            // straight RGBA
    vec4 uStrokeColor;          // straight RGBA
    vec4 uGlowColor;            // straight RGBA
    vec4 uOverlayColor;         // straight RGBA
    vec2 uSize;                 // total quad (width, height) in logical px
    float uContentInset;
    float uFromShape;
    float uShape;
    float uMorphProgress;
    float uShapeRotation;
    float uAmplitudeScale;
    float uStrokeWidth;
    float uGlowEnabled;
    float uGlowRadius;
    float uGlowOpacity;
    float uOverlayOpacity;
    float uTopSpecularEnabled;
    float uTopSpecularOpacity;
};

const float kPi = 3.14159265358979323846;

float shapeBaseRadius(int shapeType, float theta) {
    if (shapeType == 0) return 0.94;
    if (shapeType == 1) {
        float c = abs(cos(theta));
        float s = abs(sin(theta));
        float norm = pow(pow(c, 4.2) + pow(s, 4.2), 1.0 / 4.2);
        return (norm > 1e-5) ? (0.92 / norm) : 0.92;
    }
    if (shapeType == 2) return 0.87 + 0.11 * cos(4.0 * (theta - kPi * 0.25));
    if (shapeType == 3) return 0.91 + 0.085 * cos(7.0 * theta);
    if (shapeType == 4) return 0.915 + 0.075 * cos(9.0 * theta);
    if (shapeType == 5) return 0.93 + 0.060 * cos(12.0 * theta);
    if (shapeType == 6) return 0.80 + 0.19 * cos(4.0 * (theta - kPi * 0.25));
    if (shapeType == 7) return 0.86 + 0.13 * cos(8.0 * theta);
    return 0.94;
}

float evalNormalizedField(vec2 p, vec2 invRad, float rotRad, int s0, int s1) {
    vec2 q = p * invRad;
    float lenQ = length(q);
    float theta = atan(q.y, q.x) - rotRad;
    float r0 = shapeBaseRadius(s0, theta);
    float r1 = shapeBaseRadius(s1, theta);
    float blended = mix(r0, r1, uMorphProgress);
    float rNorm = max(0.15, 0.90 + (blended - 0.90) * uAmplitudeScale);
    return lenQ - rNorm;
}

float sdShapePx(vec2 p, vec2 rad, float rotRad, int s0, int s1) {
    float minR = min(rad.x, rad.y);
    if (length(p) < 0.35) {
        return -0.20 * minR;
    }
    vec2 invRad = 1.0 / rad;
    float f = evalNormalizedField(p, invRad, rotRad, s0, s1);
    const float eps = 0.25;
    float fx = evalNormalizedField(p + vec2(eps, 0.0), invRad, rotRad, s0, s1)
             - evalNormalizedField(p - vec2(eps, 0.0), invRad, rotRad, s0, s1);
    float fy = evalNormalizedField(p + vec2(0.0, eps), invRad, rotRad, s0, s1)
             - evalNormalizedField(p - vec2(0.0, eps), invRad, rotRad, s0, s1);
    float gradLen = length(vec2(fx, fy)) / (2.0 * eps);
    return f / max(gradLen, 1e-4);
}

float covFromSdf(float sd) {
    float aa = max(fwidth(sd), 0.65);
    return 1.0 - smoothstep(-aa, aa, sd);
}

vec4 blendOver(vec4 srcPremul, vec4 dstPremul) {
    return srcPremul + dstPremul * (1.0 - srcPremul.a);
}

void main() {
    float w = uSize.x;
    float h = uSize.y;
    if (w <= 1.0 || h <= 1.0) {
        fragColor = vec4(0.0);
        return;
    }

    float strokeInset = (uStrokeWidth > 0.0 && uStrokeColor.a > 0.0) ? (uStrokeWidth * 0.5) : 0.0;
    float rx = (w - 2.0 * uContentInset) * 0.5 - strokeInset;
    float ry = (h - 2.0 * uContentInset) * 0.5 - strokeInset;
    if (rx <= 0.5 || ry <= 0.5) {
        fragColor = vec4(0.0);
        return;
    }

    vec2 p = qt_TexCoord0 * uSize - uSize * 0.5;
    float rotRad = uShapeRotation * (kPi / 180.0);
    int s0 = int(floor(uFromShape + 0.5));
    int s1 = int(floor(uShape + 0.5));

    float sd = sdShapePx(p, vec2(rx, ry), rotRad, s0, s1);
    vec4 outPremul = vec4(0.0);

    if (uGlowEnabled > 0.5 && uGlowOpacity > 0.005 && uGlowRadius > 0.5 && uGlowColor.a > 0.0) {
        float maxGlow = min(uGlowRadius, max(0.0, uContentInset - 1.0));
        if (maxGlow > 0.5) {
            for (int layer = 10; layer >= 1; --layer) {
                float t = float(layer) / 10.0;
                float expandPx = maxGlow * t;
                float falloff = exp(-3.0 * t * t);
                float alpha = clamp(uGlowOpacity * 0.22 * falloff, 0.0, 1.0) * uGlowColor.a;
                if (alpha <= 0.002) continue;
                float covG = covFromSdf(sd - expandPx) * alpha;
                outPremul = blendOver(vec4(uGlowColor.rgb * covG, covG), outPremul);
            }
        }
    }

    float fillCov = covFromSdf(sd);
    if (uFillColor.a > 0.0) {
        float alphaF = fillCov * uFillColor.a;
        outPremul = blendOver(vec4(uFillColor.rgb * alphaF, alphaF), outPremul);
    }

    if (uOverlayOpacity > 0.004 && uOverlayColor.a > 0.0) {
        float alphaO = fillCov * clamp(uOverlayColor.a * uOverlayOpacity, 0.0, 1.0);
        outPremul = blendOver(vec4(uOverlayColor.rgb * alphaO, alphaO), outPremul);
    }

    if (uTopSpecularEnabled > 0.5 && uTopSpecularOpacity > 0.004) {
        float topY = -ry * 0.96;
        float specSpan = max(1.0, (2.0 * ry * 0.96) * 0.42);
        float fracY = clamp((p.y - topY) / specSpan, 0.0, 1.0);
        float specAlpha = fillCov * (1.0 - fracY) * clamp(0.30 * uTopSpecularOpacity, 0.0, 1.0);
        outPremul = blendOver(vec4(vec3(specAlpha), specAlpha), outPremul);
    }

    if (uStrokeWidth > 0.0 && uStrokeColor.a > 0.0) {
        float strokeSdf = abs(sd) - uStrokeWidth * 0.5;
        float alphaS = covFromSdf(strokeSdf) * uStrokeColor.a;
        outPremul = blendOver(vec4(uStrokeColor.rgb * alphaS, alphaS), outPremul);
    }

    fragColor = outPremul * qt_Opacity;
}
