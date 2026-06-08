package com.unknowndish.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.unknowndish.db.Database;

public final class AdminDao {

    public int getTotalUsers() throws SQLException {
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM users")) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public int getTotalScans() throws SQLException {
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM foods")) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public double getAverageRating() throws SQLException {
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery("SELECT AVG(rating) FROM feedback")) {
            if (rs.next()) return rs.getDouble(1);
        }
        return 0.0;
    }

    public List<Map<String, Object>> getAllUsers() throws SQLException {
        List<Map<String, Object>> users = new ArrayList<>();
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery("SELECT id, email, first_name, last_name, gender, age FROM users ORDER BY id DESC")) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getLong("id"));
                map.put("email", rs.getString("email"));
                map.put("name", rs.getString("first_name") + " " + rs.getString("last_name"));
                map.put("gender", rs.getString("gender"));
                int ageVal = rs.getInt("age");
                map.put("age", rs.wasNull() ? "-" : ageVal);
                users.add(map);
            }
        }
        return users;
    }

    public List<Map<String, Object>> getAllFoods() throws SQLException {
        List<Map<String, Object>> foods = new ArrayList<>();
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(
                 "SELECT f.id, f.name, f.calories, f.sugar, u.email " +
                 "FROM foods f JOIN users u ON f.user_id = u.id ORDER BY f.id DESC LIMIT 100")) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getLong("id"));
                map.put("name", rs.getString("name"));
                map.put("calories", rs.getDouble("calories"));
                map.put("sugar", rs.getDouble("sugar"));
                map.put("email", rs.getString("email"));
                foods.add(map);
            }
        }
        return foods;
    }

    public List<Map<String, Object>> getAllFeedback() throws SQLException {
        List<Map<String, Object>> feedback = new ArrayList<>();
        try (Connection c = Database.getConnection();
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(
                 "SELECT fb.id, fb.rating, fb.comment, u.email, f.name " +
                 "FROM feedback fb " +
                 "JOIN users u ON fb.user_id = u.id " +
                 "JOIN foods f ON fb.food_id = f.id " +
                 "ORDER BY fb.id DESC LIMIT 100")) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getLong("id"));
                map.put("rating", rs.getInt("rating"));
                map.put("comment", rs.getString("comment"));
                map.put("email", rs.getString("email"));
                map.put("foodName", rs.getString("name"));
                feedback.add(map);
            }
        }
        return feedback;
    }

    // ── Weekly scan data: last 7 days ────────────────────────────────────────
    public Map<String, Object> getWeeklyScanData() throws SQLException {
        List<String>  labels = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();

        String sql = "SELECT date(created_at) AS day, COUNT(*) AS cnt " +
                     "FROM foods " +
                     "WHERE created_at >= date('now', '-6 days') " +
                     "GROUP BY day ORDER BY day";

        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                labels.add(rs.getString("day"));
                counts.add(rs.getInt("cnt"));
            }
        }
        Map<String, Object> result = new HashMap<>();
        result.put("labels", labels);
        result.put("counts", counts);
        return result;
    }

    // ── Monthly scan data: last 12 months ────────────────────────────────────
    public Map<String, Object> getMonthlyScanData() throws SQLException {
        List<String>  labels = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();

        String sql = "SELECT strftime('%Y-%m', created_at) AS mo, COUNT(*) AS cnt " +
                     "FROM foods " +
                     "WHERE created_at >= date('now', '-11 months') " +
                     "GROUP BY mo " +
                     "ORDER BY min(created_at)";

        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                labels.add(formatMonth(rs.getString("mo")));
                counts.add(rs.getInt("cnt"));
            }
        }
        Map<String, Object> result = new HashMap<>();
        result.put("labels", labels);
        result.put("counts", counts);
        return result;
    }

    // ── New users per day, aligned to the weekly labels list ─────────────────
    public List<Integer> getNewUserWeekly(List<String> weeklyLabels) throws SQLException {
        List<Integer> counts = new ArrayList<>();
        if (weeklyLabels == null || weeklyLabels.isEmpty()) return counts;

        Map<String, Integer> dayMap = new LinkedHashMap<>();
        String sql = "SELECT date(created_at) AS day, COUNT(*) AS cnt " +
                     "FROM users " +
                     "WHERE created_at >= date('now', '-6 days') " +
                     "GROUP BY day ORDER BY day";

        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                dayMap.put(rs.getString("day"), rs.getInt("cnt"));
            }
        }
        for (String label : weeklyLabels) {
            counts.add(dayMap.getOrDefault(label, 0));
        }
        return counts;
    }

    // ── New users per month, aligned to the monthly labels list ──────────────
    public List<Integer> getNewUserMonthly(List<String> monthlyLabels) throws SQLException {
        List<Integer> counts = new ArrayList<>();
        if (monthlyLabels == null || monthlyLabels.isEmpty()) return counts;

        Map<String, Integer> moMap = new LinkedHashMap<>();
        String sql = "SELECT strftime('%Y-%m', created_at) AS mo, COUNT(*) AS cnt " +
                     "FROM users " +
                     "WHERE created_at >= date('now', '-11 months') " +
                     "GROUP BY mo " +
                     "ORDER BY min(created_at)";

        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                moMap.put(formatMonth(rs.getString("mo")), rs.getInt("cnt"));
            }
        }
        for (String label : monthlyLabels) {
            counts.add(moMap.getOrDefault(label, 0));
        }
        return counts;
    }

    // ── Top 8 most-scanned foods ──────────────────────────────────────────────
    public Map<String, Object> getTopFoods() throws SQLException {
        List<String>  names  = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();

        String sql = "SELECT name, COUNT(*) AS cnt " +
                     "FROM foods " +
                     "GROUP BY name ORDER BY cnt DESC LIMIT 8";

        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                names .add(rs.getString("name"));
                counts.add(rs.getInt("cnt"));
            }
        }
        Map<String, Object> result = new HashMap<>();
        result.put("names",  names);
        result.put("counts", counts);
        return result;
    }

    // ── Most common chemicals ─────────────────────────────────────────────────
    public Map<String, Object> getTopChemicals() throws SQLException {
        List<String>  names  = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();

        String sql = "SELECT ingredients FROM foods WHERE ingredients IS NOT NULL AND ingredients <> ''";

        Map<String, Integer> freq = new LinkedHashMap<>();
        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String raw = rs.getString("ingredients");
                if (raw == null || raw.trim().isEmpty()) continue;
                for (String token : raw.split(",")) {
                    String chem = token.trim();
                    if (!chem.isEmpty()) {
                        freq.put(chem, freq.getOrDefault(chem, 0) + 1);
                    }
                }
            }
        }

        freq.entrySet().stream()
            .sorted(Map.Entry.<String, Integer>comparingByValue().reversed())
            .limit(8)
            .forEach(e -> { names.add(e.getKey()); counts.add(e.getValue()); });

        Map<String, Object> result = new HashMap<>();
        result.put("names",  names);
        result.put("counts", counts);
        return result;
    }

    // ── This week's summary numbers ───────────────────────────────────────────
    public int getActiveUsersThisWeek() throws SQLException {
        String sql = "SELECT COUNT(DISTINCT user_id) FROM foods " +
                     "WHERE created_at >= date('now', '-7 days')";
        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int getScansThisWeek() throws SQLException {
        String sql = "SELECT COUNT(*) FROM foods " +
                     "WHERE created_at >= date('now', '-7 days')";
        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int getNewUsersThisWeek() throws SQLException {
        String sql = "SELECT COUNT(*) FROM users " +
                     "WHERE created_at >= date('now', '-7 days')";
        try (Connection conn = Database.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private String formatMonth(String dbMonth) {
        if (dbMonth == null || dbMonth.length() != 7) return dbMonth;
        try {
            java.time.YearMonth ym = java.time.YearMonth.parse(dbMonth);
            return ym.format(java.time.format.DateTimeFormatter.ofPattern("MMM yyyy"));
        } catch (Exception e) {
            return dbMonth;
        }
    }
}
