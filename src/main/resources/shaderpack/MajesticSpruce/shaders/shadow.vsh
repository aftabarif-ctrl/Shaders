#version 120
#include "/lib/settings.glsl"
attribute vec4 mc_Entity;
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
varying vec2 texcoord;
varying vec4 glcolor;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    glcolor = gl_Color;
    vec4 pos = shadowModelViewInverse * (gl_ModelViewMatrix * gl_Vertex);
    if (mc_Entity.x == 10001.0) {
        vec3 w = pos.xyz + cameraPosition;
        float t = frameTimeCounter;
        pos.x += (sin(t * 1.3 + w.x * 0.45 + w.y * 0.3) + sin(t * 0.7 + w.z * 0.6)) * 0.035 * WIND_STRENGTH;
        pos.z += (cos(t * 1.1 + w.z * 0.5 + w.y * 0.3) + sin(t * 0.9 + w.x * 0.4)) * 0.035 * WIND_STRENGTH;
        pos.y += sin(t * 1.7 + w.x * 0.8 + w.z * 0.8) * 0.012 * WIND_STRENGTH;
    }
    vec4 clip = gl_ProjectionMatrix * (shadowModelView * pos);
    float distort = length(clip.xy) * 0.85 + 0.15;
    clip.xy /= distort;
    gl_Position = clip;
}
