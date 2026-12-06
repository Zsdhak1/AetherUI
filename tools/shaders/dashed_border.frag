#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uStrokeColor;      // straight RGBA
    vec2 uSize;             // (width, height) logical px
    float uRadius;
    float uLineWidth;
    float uDashLen;
    float uGapLen;
};

const float kPi = 3.14159265358979323846;

void main() {
    if (uSize.x < 4.0 || uSize.y < 4.0 || uStrokeColor.a <= 0.001) {
        fragColor = vec4(0.0);
        return;
    }

    const float inset = 1.0;
    float W = uSize.x - inset * 2.0;
    float H = uSize.y - inset * 2.0;
    vec2 halfSize = vec2(W, H) * 0.5;
    float r = clamp(uRadius, 0.0, min(halfSize.x, halfSize.y));

    vec2 p = qt_TexCoord0 * uSize;
    vec2 q = p - uSize * 0.5;

    vec2 d = abs(q) - halfSize + vec2(r);
    float sdBox = min(max(d.x, d.y), 0.0) + length(max(d, vec2(0.0))) - r;
    float strokeDist = abs(sdBox) - uLineWidth * 0.5;

    float sx = max(0.0, halfSize.x - r);
    float sy = max(0.0, halfSize.y - r);
    float qarc = 0.5 * kPi * r;
    float perim = 4.0 * (sx + sy) + 4.0 * qarc;

    float s = 0.0;
    if (q.x > sx && q.y < -sy) {
        float ang = atan(q.x - sx, -(q.y + sy));
        s = 2.0 * sx + r * ang;
    } else if (q.x > sx && q.y > sy) {
        float ang = atan(q.y - sy, q.x - sx);
        s = 2.0 * sx + qarc + 2.0 * sy + r * ang;
    } else if (q.x < -sx && q.y > sy) {
        float ang = atan(-(q.x + sx), q.y - sy);
        s = 4.0 * sx + 2.0 * qarc + 2.0 * sy + r * ang;
    } else if (q.x < -sx && q.y < -sy) {
        float ang = atan(-(q.y + sy), -(q.x + sx));
        s = 4.0 * sx + 3.0 * qarc + 4.0 * sy + r * ang;
    } else if (q.y < -sy) {
        s = sx + q.x;
    } else if (q.x > sx) {
        s = 2.0 * sx + qarc + (sy + q.y);
    } else if (q.y > sy) {
        s = 2.0 * sx + 2.0 * qarc + 2.0 * sy + (sx - q.x);
    } else {
        s = 4.0 * sx + 3.0 * qarc + 2.0 * sy + (sy - q.y);
    }

    float rawCycle = max(2.0, uDashLen + uGapLen);
    float periodCount = max(4.0, floor(perim / rawCycle + 0.5));
    float effCycle = perim / periodCount;
    float effDash = effCycle * (uDashLen / rawCycle);

    float pos = mod(s, effCycle);
    float sdDash = (pos <= effDash)
        ? -min(pos, effDash - pos)
        : min(pos - effDash, effCycle - pos);

    float aaStroke = max(fwidth(strokeDist), 0.65);
    float aaDash = max(fwidth(pos), 0.65);
    float covStroke = 1.0 - smoothstep(-aaStroke, aaStroke, strokeDist);
    float covDash = 1.0 - smoothstep(-aaDash, aaDash, sdDash);

    float a = covStroke * covDash * uStrokeColor.a;
    fragColor = vec4(uStrokeColor.rgb * a, a) * qt_Opacity;
}
