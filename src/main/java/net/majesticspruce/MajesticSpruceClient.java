package net.majesticspruce;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.loader.api.FabricLoader;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.*;
import java.util.Properties;
import java.util.stream.Stream;

/**
 * Copies the bundled shader pack into .minecraft/shaderpacks and, on the very first launch only,
 * selects it in Iris. No Minecraft classes are touched, so it is not sensitive to API changes.
 */
public class MajesticSpruceClient implements ClientModInitializer {
    private static final String ID = "majestic-spruce";
    private static final String PACK = "MajesticSpruce";

    @Override
    public void onInitializeClient() {
        FabricLoader loader = FabricLoader.getInstance();
        try {
            Path gameDir = loader.getGameDir();
            Path packsDir = gameDir.resolve("shaderpacks");
            Path target = packsDir.resolve(PACK);
            Files.createDirectories(packsDir);

            Path src = loader.getModContainer(ID).orElseThrow()
                    .findPath("shaderpack/" + PACK).orElseThrow();
            // always refresh so mod updates ship new shader code
            try (Stream<Path> walk = Files.walk(src)) {
                for (Path p : (Iterable<Path>) walk::iterator) {
                    Path dest = target.resolve(src.relativize(p).toString());
                    if (Files.isDirectory(p)) { Files.createDirectories(dest); continue; }
                    Files.createDirectories(dest.getParent());
                    try (InputStream in = Files.newInputStream(p);
                         OutputStream out = Files.newOutputStream(dest)) { in.transferTo(out); }
                }
            }

            Path marker = loader.getConfigDir().resolve(ID + ".firstrun");
            if (!Files.exists(marker)) {
                Path irisCfg = loader.getConfigDir().resolve("iris.properties");
                Properties props = new Properties();
                if (Files.exists(irisCfg)) try (InputStream in = Files.newInputStream(irisCfg)) { props.load(in); }
                props.setProperty("shaderPack", PACK);
                props.setProperty("enableShaders", "true");
                try (OutputStream out = Files.newOutputStream(irisCfg)) { props.store(out, "Updated by Majestic Spruce"); }
                Files.writeString(marker, "Delete this file to re-enable auto-selection on next launch.\n");
            }
        } catch (IOException | RuntimeException e) {
            System.err.println("[Majestic Spruce] Could not install shader pack: " + e);
        }
    }
}
