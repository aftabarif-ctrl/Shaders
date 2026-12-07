# Majestic Spruce (Fabric, Minecraft 26.3)
Fuller spruce canopies + swaying wind + real sunlight with soft shadows + warm evening glow sky.

## Build
1. JDK 25, then in this folder: `gradle wrapper --gradle-version 9.4.1` (once), then `./gradlew build`
2. Open gradle.properties and set `fabric_version` to the Fabric API version listed for 26.3 at https://fabricmc.net/develop
3. Jar appears in build/libs/. Put it in mods/ with Fabric API, Iris and Sodium.

## What it does
- Spruce leaves get a denser 2-shell model (resource override in assets/minecraft/models/block/spruce_leaves.json).
- On first launch it copies the shader to shaderpacks/MajesticSpruce and turns it on in Iris.
- Options: Video Settings > Shader Packs > Shader Pack Settings (wind, evening glow, sun intensity, shadow softness, saturation).
- Re-enable auto-selection by deleting config/majestic-spruce.firstrun.
