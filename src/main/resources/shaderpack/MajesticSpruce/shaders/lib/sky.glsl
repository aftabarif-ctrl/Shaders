// Shared sky/sun maths. sunH = world-space sun height (-1..1), rain = 0..1
float sunsetAmount(float sunH) {
    // peaks when the sun is near the horizon, either side
    return exp(-pow(sunH * 3.2, 2.0)) * SUNSET_STRENGTH;
}

vec3 sunLightColor(float sunH) {
    vec3 noon   = vec3(1.00, 0.95, 0.85);
    vec3 golden = vec3(1.00, 0.52, 0.20);
    vec3 col = mix(noon, golden, clamp(sunsetAmount(sunH), 0.0, 1.0));
    float day = smoothstep(-0.12, 0.10, sunH);
    return col * day * SUN_INTENSITY;
}

vec3 skyColor(vec3 dir, vec3 sunDir, float rain) {
    float sunH = sunDir.y;
    float h = clamp(dir.y, 0.0, 1.0);
    float day = smoothstep(-0.15, 0.15, sunH);
    float ss = clamp(sunsetAmount(sunH), 0.0, 1.0);

    vec3 zenithDay  = vec3(0.14, 0.34, 0.80);
    vec3 horizonDay = vec3(0.62, 0.80, 0.96);
    vec3 zenithNight  = vec3(0.012, 0.018, 0.05);
    vec3 horizonNight = vec3(0.04, 0.05, 0.10);

    float g = pow(1.0 - h, 3.0);
    vec3 dayCol   = mix(zenithDay, horizonDay, g);
    vec3 nightCol = mix(zenithNight, horizonNight, g);
    vec3 col = mix(nightCol, dayCol, day);

    // evening glow: orange at horizon with a faint golden-green transition, strongest toward the sun
    float toSun = max(dot(normalize(vec3(dir.x, 0.0, dir.z) + 1e-5), normalize(vec3(sunDir.x, 0.0, sunDir.z) + 1e-5)), 0.0);
    float band = pow(1.0 - h, 4.0);
    vec3 orange = vec3(1.00, 0.45, 0.16);
    vec3 gold   = vec3(1.00, 0.72, 0.30);
    vec3 glow = mix(gold, orange, smoothstep(0.0, 0.5, band * (0.4 + 0.6 * toSun)));
    col = mix(col, glow, ss * band * (0.45 + 0.55 * pow(toSun, 2.0)));
    col += vec3(1.0, 0.55, 0.25) * ss * pow(max(dot(dir, sunDir), 0.0), 6.0) * 0.35;   // soft halo
    col += vec3(1.0, 0.85, 0.6) * day * pow(max(dot(dir, sunDir), 0.0), 64.0) * 0.4;   // daytime sun bloom

    float lum = dot(col, vec3(0.333));
    return mix(col, vec3(lum) * vec3(0.8, 0.85, 0.9), rain * 0.65);
}
