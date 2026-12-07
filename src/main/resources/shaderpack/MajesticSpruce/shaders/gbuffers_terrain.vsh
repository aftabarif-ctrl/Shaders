#version 120
#include "/lib/settings.glsl"
attribute vec4 mc_Entity;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform float frameTimeCounter;
uniform float rainStrength;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 worldNormal;
varying vec3 sunDirW;
varying vec3 lightDirW;
varying vec3 shadowPos;
varying vec3 viewDirW;
varying float isLeaf;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).st;
    glcolor  = gl_Color;
    isLeaf = mc_Entity.x == 10001.0 ? 1.0 : 0.0;

    vec4 pos = gbufferModelViewInverse * (gl_ModelViewMatrix * gl_Vertex);
    if (isLeaf > 0.5) {
        vec3 w = pos.xyz + cameraPosition;
        float t = frameTimeCounter;
        float gust = 1.0 + rainStrength * 1.5;
        pos.x += (sin(t * 1.3 + w.x * 0.45 + w.y * 0.3) + sin(t * 0.7 + w.z * 0.6)) * 0.035 * WIND_STRENGTH * gust;
        pos.z += (cos(t * 1.1 + w.z * 0.5 + w.y * 0.3) + sin(t * 0.9 + w.x * 0.4)) * 0.035 * WIND_STRENGTH * gust;
        pos.y += sin(t * 1.7 + w.x * 0.8 + w.z * 0.8) * 0.012 * WIND_STRENGTH * gust;
    }

    mat3 toWorld = mat3(gbufferModelViewInverse);
    worldNormal = normalize(toWorld * (gl_NormalMatrix * gl_Normal));
    sunDirW   = normalize(toWorld * sunPosition);
    lightDirW = normalize(toWorld * shadowLightPosition);
    viewDirW  = pos.xyz;

    // shadow coordinates (normal-offset to reduce acne)
    vec4 sp = shadowProjection * (shadowModelView * vec4(pos.xyz + worldNormal * 0.08, 1.0));
    float distort = length(sp.xy) * 0.85 + 0.15;
    sp.xy /= distort;
    shadowPos = sp.xyz * 0.5 + 0.5;

    gl_Position = gl_ProjectionMatrix * (gbufferModelView * pos);
}
