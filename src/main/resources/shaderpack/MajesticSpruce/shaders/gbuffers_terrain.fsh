#version 120
#include "/lib/settings.glsl"
#include "/lib/sky.glsl"
uniform sampler2D texture;
uniform sampler2D shadowtex0;
uniform float rainStrength;
uniform float far;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 worldNormal;
varying vec3 sunDirW;
varying vec3 lightDirW;
varying vec3 shadowPos;
varying vec3 viewDirW;
varying float isLeaf;

float shadowAt(vec3 sp, float bias) {
    float texel = 1.0 / 2048.0 * SHADOW_SOFTNESS * 1.5;
    float lit = 0.0;
    // 5-tap rotated kernel
    vec2 k[5];
    k[0] = vec2( 0.0,  0.0);
    k[1] = vec2( 1.0,  0.6) * texel;
    k[2] = vec2(-0.6,  1.0) * texel;
    k[3] = vec2(-1.0, -0.6) * texel;
    k[4] = vec2( 0.6, -1.0) * texel;
    for (int i = 0; i < 5; i++)
        lit += step(sp.z - bias, texture2D(shadowtex0, sp.xy + k[i]).r);
    return lit * 0.2;
}

void main() {
    vec4 albedo = texture2D(texture, texcoord);
    if (albedo.a < 0.1) discard;
    albedo *= glcolor;
    albedo.rgb = pow(albedo.rgb, vec3(2.2));

    float sunH = sunDirW.y;
    vec3 L = normalize(lightDirW);
    vec3 N = normalize(worldNormal);
    float ndl = dot(N, L);
    // leaves are thin: let light wrap around them so canopies glow instead of going black
    float wrap = isLeaf > 0.5 ? 0.45 : 0.0;
    float diffuse = clamp((ndl + wrap) / (1.0 + wrap), 0.0, 1.0);

    float sky = clamp((lmcoord.y - 0.03) * 1.07, 0.0, 1.0);
    float blk = clamp((lmcoord.x - 0.03) * 1.07, 0.0, 1.0);

    float inShadowMap = float(all(greaterThan(shadowPos.xy, vec2(0.0))) && all(lessThan(shadowPos.xy, vec2(1.0))));
    float sh = inShadowMap > 0.5 ? shadowAt(shadowPos, 0.0006) : 1.0;
    sh = mix(sh, 1.0, step(0.99, 1.0 - sky) * 0.0);   // indoors handled by skylight term below
    sh *= smoothstep(0.2, 0.9, sky);                    // no direct light in caves
    sh *= 1.0 - rainStrength * 0.85;

    float night = 1.0 - smoothstep(-0.12, 0.10, sunH);
    vec3 direct = (night > 0.5 ? vec3(0.10, 0.14, 0.26) : sunLightColor(sunH)) * 1.9;
    direct = mix(sunLightColor(sunH) * 1.9, vec3(0.10, 0.14, 0.26), night);

    vec3 ambTop = skyColor(vec3(0.0, 1.0, 0.0), sunDirW, rainStrength);
    vec3 ambHor = skyColor(normalize(vec3(N.x, 0.15, N.z)), sunDirW, rainStrength);
    vec3 ambient = mix(ambHor, ambTop, N.y * 0.5 + 0.5) * 0.55 * sky;
    ambient += vec3(0.02);

    vec3 blockLight = vec3(1.0, 0.62, 0.30) * pow(blk, 3.0) * 1.4;

    vec3 light = direct * diffuse * sh + ambient + blockLight;
    vec3 col = albedo.rgb * light;

    // aerial perspective / evening haze toward the sky colour
    float dist = length(viewDirW);
    float fog = 1.0 - exp(-pow(dist / (far * 0.9), 2.2) * 3.0);
    vec3 fogCol = pow(skyColor(normalize(vec3(viewDirW.x, 0.02, viewDirW.z)), sunDirW, rainStrength), vec3(2.2));
    col = mix(col, fogCol, clamp(fog, 0.0, 1.0));

    col = pow(col, vec3(1.0 / 2.2));
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = vec4(col, albedo.a);
}
