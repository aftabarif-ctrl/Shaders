#version 120
#include "/lib/settings.glsl"
#include "/lib/sky.glsl"
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;
uniform float viewWidth;
uniform float viewHeight;
uniform float rainStrength;
uniform float frameTimeCounter;
varying vec4 starData;
varying vec3 sunDirW;
void main() {
    vec4 ndc = vec4(gl_FragCoord.xy / vec2(viewWidth, viewHeight) * 2.0 - 1.0, 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    vec3 dir = normalize(mat3(gbufferModelViewInverse) * (v.xyz / v.w));

    vec3 col;
    if (starData.a > 0.5) {
        float tw = 0.85 + 0.15 * sin(frameTimeCounter * 3.0 + dot(dir, vec3(91.7, 37.3, 61.1)));
        col = vec3(1.0, 0.97, 0.92) * 1.6 * tw * (1.0 - rainStrength);
    } else {
        col = skyColor(dir, sunDirW, rainStrength);
    }
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = vec4(col, 1.0);
}
