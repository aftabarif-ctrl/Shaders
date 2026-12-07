#version 120
#include "/lib/settings.glsl"
uniform sampler2D colortex0;
varying vec2 texcoord;
void main() {
    vec3 c = texture2D(colortex0, texcoord).rgb;
    c = c * (1.0 + 0.04) - 0.02;                       // gentle contrast
    float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
    c = mix(vec3(l), c, SATURATION);
    gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
