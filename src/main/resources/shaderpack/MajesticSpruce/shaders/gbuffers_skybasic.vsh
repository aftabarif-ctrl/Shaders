#version 120
uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
varying vec4 starData;
varying vec3 sunDirW;
void main() {
    gl_Position = ftransform();
    starData = vec4(gl_Color.rgb, float(gl_Color.r == gl_Color.g && gl_Color.g == gl_Color.b && gl_Color.r > 0.0));
    sunDirW = normalize(mat3(gbufferModelViewInverse) * sunPosition);
}
