package com.unknowndish.servlet;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.unknowndish.dao.FoodDao;
import com.unknowndish.db.Database;
import com.unknowndish.model.Food;
import com.unknowndish.util.OcrUtil;

public class UploadFoodServlet extends HttpServlet {

    private final FoodDao foods = new FoodDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        req.setCharacterEncoding("UTF-8");

        Long userId = currentUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String foodName = partString(req, "foodName");
        String ingredients = partString(req, "ingredients");
        double calories = parseDouble(partString(req, "calories"), 0);
        double sugar = parseDouble(partString(req, "sugar"), 0);
        double fat = parseDouble(partString(req, "fat"), 0);
        double sodium = parseDouble(partString(req, "sodium"), 0);

        if (foodName == null || foodName.trim().isEmpty()) {
            req.setAttribute("error", "Food name is required.");
            req.getRequestDispatcher("/upload.jsp").forward(req, resp);
            return;
        }

        String analysisNote = null;
        String labelPath = null;

        Part imagePart = req.getPart("labelImage");
        if (imagePart != null && imagePart.getSize() > 0) {
            String submitted = imagePart.getSubmittedFileName();
            String ext = extension(submitted);
            File uploads = uploadDir();
            if (uploads != null) {
                String unique = UUID.randomUUID().toString().replace("-", "") + ext;
                File dest = new File(uploads, unique);
                try (InputStream in = imagePart.getInputStream()) {
                    Files.copy(in, dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
                labelPath = "/uploads/" + unique;

                boolean needText = ingredients == null || ingredients.trim().isEmpty();
                if (needText) {
                    if (".txt".equalsIgnoreCase(ext)) {
                        try {
                            ingredients = new String(readAllBytes(dest), java.nio.charset.StandardCharsets.UTF_8);
                        } catch (Exception e) {
                            analysisNote = "Could not read uploaded text file.";
                        }
                    } else {
                        Optional<String> ocr = OcrUtil.tryTesseract(dest);
                        if (ocr.isPresent()) {
                            ingredients = ocr.get();
                            analysisNote = "Ingredient text was filled from OCR (Tesseract).";
                        } else {
                            analysisNote = "No ingredient text provided and OCR was unavailable or produced no text.";
                        }
                    }
                }
            }
        }

        Food food = new Food();
        food.setUserId(userId);
        food.setName(foodName.trim());
        food.setIngredients(ingredients == null ? "" : ingredients.trim());
        food.setCalories(calories);
        food.setSugar(sugar);
        food.setFat(fat);
        food.setSodium(sodium);
        food.setLabelImagePath(labelPath);

        long foodId;
        try {
            foodId = foods.insert(food);
        } catch (SQLException e) {
            req.setAttribute("error", "Could not save this food entry.");
            req.getRequestDispatcher("/upload.jsp").forward(req, resp);
            return;
        }

        req.setAttribute("foodId", foodId);
        if (analysisNote != null) {
            req.setAttribute("analysisNote", analysisNote);
        }
        req.getRequestDispatcher("/result").forward(req, resp);
    }

    private File uploadDir() {
        String real = getServletContext().getRealPath("/uploads");
        if (real == null) {
            return null;
        }
        File dir = new File(real);
        if (!dir.isDirectory() && !dir.mkdirs()) {
            return null;
        }
        return dir;
    }

    private static String partString(HttpServletRequest req, String name) throws IOException, ServletException {
        Part p = req.getPart(name);
        if (p == null) {
            return null;
        }
        try (InputStream in = p.getInputStream()) {
            byte[] buf = readAllStream(in);
            if (buf.length == 0) {
                return null;
            }
            return new String(buf, java.nio.charset.StandardCharsets.UTF_8).trim();
        }
    }

    private static byte[] readAllBytes(File f) throws IOException {
        try (InputStream in = Files.newInputStream(f.toPath())) {
            return readAllStream(in);
        }
    }

    private static byte[] readAllStream(InputStream in) throws IOException {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        byte[] buf = new byte[4096];
        int n;
        while ((n = in.read(buf)) != -1) {
            b.write(buf, 0, n);
        }
        return b.toByteArray();
    }

    private static double parseDouble(String s, double def) {
        if (s == null || s.trim().isEmpty()) {
            return def;
        }
        try {
            return Double.parseDouble(s.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    private static String extension(String filename) {
        if (filename == null || filename.isEmpty()) {
            return "";
        }
        int dot = filename.lastIndexOf('.');
        if (dot < 0 || dot == filename.length() - 1) {
            return "";
        }
        return filename.substring(dot).toLowerCase(Locale.ROOT);
    }

    private static Long currentUserId(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return null;
        }
        Object o = session.getAttribute("userId");
        if (o instanceof Long) {
            return (Long) o;
        }
        if (o instanceof Integer) {
            return ((Integer) o).longValue();
        }
        return null;
    }
}
