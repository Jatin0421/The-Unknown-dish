package com.unknowndish.util;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Locale;
import java.util.Optional;
import java.util.concurrent.TimeUnit;

/**
 * Optional Tesseract OCR when installed on the server PATH.
 */
public final class OcrUtil {

    private OcrUtil() {
    }

    public static Optional<String> tryTesseract(File imageFile) {
        if (imageFile == null || !imageFile.isFile()) {
            return Optional.empty();
        }
        String lower = imageFile.getName().toLowerCase(Locale.ROOT);
        if (lower.endsWith(".txt")) {
            try (InputStream in = Files.newInputStream(imageFile.toPath())) {
                return Optional.of(new String(readAll(in), StandardCharsets.UTF_8));
            } catch (Exception e) {
                return Optional.empty();
            }
        }
        File outBase = new File(imageFile.getParentFile(), "ocr_" + System.currentTimeMillis());
        File outTxt = new File(outBase.getAbsolutePath() + ".txt");
        ProcessBuilder pb = new ProcessBuilder(
                "tesseract",
                imageFile.getAbsolutePath(),
                outBase.getAbsolutePath(),
                "-l",
                "eng");
        pb.redirectErrorStream(true);
        try {
            Process p = pb.start();
            StringBuilder log = new StringBuilder();
            try (BufferedReader r = new BufferedReader(
                    new InputStreamReader(p.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = r.readLine()) != null) {
                    log.append(line).append('\n');
                }
            }
            if (!p.waitFor(25, TimeUnit.SECONDS)) {
                p.destroyForcibly();
                return Optional.empty();
            }
            if (p.exitValue() != 0) {
                return Optional.empty();
            }
            if (outTxt.isFile()) {
                String text;
                try (InputStream in = Files.newInputStream(outTxt.toPath())) {
                    text = new String(readAll(in), StandardCharsets.UTF_8).trim();
                }
                try {
                    Files.deleteIfExists(outTxt.toPath());
                } catch (Exception ignored) {
                    // ignore
                }
                if (!text.isEmpty()) {
                    return Optional.of(text);
                }
            }
        } catch (Exception e) {
            return Optional.empty();
        }
        return Optional.empty();
    }

    private static byte[] readAll(InputStream in) throws java.io.IOException {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        byte[] buf = new byte[4096];
        int n;
        while ((n = in.read(buf)) != -1) {
            b.write(buf, 0, n);
        }
        return b.toByteArray();
    }
}
