package com.unknowndish.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.unknowndish.dao.AdminDao;
import com.unknowndish.db.Database;

public class AdminServlet extends HttpServlet {

    private final AdminDao adminDao = new AdminDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String userEmail = (String) session.getAttribute("email");
        if (userEmail == null || !userEmail.toLowerCase().equals("admin@admin.com")) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        try {
            // ── EXISTING (unchanged) ─────────────────────────────────────
            int totalUsers  = adminDao.getTotalUsers();
            int totalScans  = adminDao.getTotalScans();
            double avgRating = adminDao.getAverageRating();

            List<Map<String, Object>> users    = adminDao.getAllUsers();
            List<Map<String, Object>> foods    = adminDao.getAllFoods();
            List<Map<String, Object>> feedback = adminDao.getAllFeedback();

            req.setAttribute("totalUsers",  totalUsers);
            req.setAttribute("totalScans",  totalScans);
            req.setAttribute("avgRating",   String.format("%.1f", avgRating));
            req.setAttribute("usersList",   users);
            req.setAttribute("foodsList",   foods);
            req.setAttribute("feedbackList", feedback);

            // ── NEW: Analytics ────────────────────────────────────────────

            // Weekly scan chart (last 7 days)
            Map<String, Object> weeklyScans = adminDao.getWeeklyScanData();
            req.setAttribute("weeklyLabels", weeklyScans.get("labels"));
            req.setAttribute("weeklyCounts", weeklyScans.get("counts"));

            // Monthly scan chart (last 12 months)
            Map<String, Object> monthlyScans = adminDao.getMonthlyScanData();
            req.setAttribute("monthlyLabels", monthlyScans.get("labels"));
            req.setAttribute("monthlyCounts", monthlyScans.get("counts"));

            // New users per day (last 7 days, aligned to weekly labels)
            req.setAttribute("newUserWeekly",
                adminDao.getNewUserWeekly((List<String>) weeklyScans.get("labels")));

            // New users per month (last 12 months, aligned to monthly labels)
            req.setAttribute("newUserMonthly",
                adminDao.getNewUserMonthly((List<String>) monthlyScans.get("labels")));

            // Top 8 most-scanned foods
            Map<String, Object> topFoods = adminDao.getTopFoods();
            req.setAttribute("topFoodNames",  topFoods.get("names"));
            req.setAttribute("topFoodCounts", topFoods.get("counts"));

            // Most common chemicals found in scanned foods
            Map<String, Object> topChems = adminDao.getTopChemicals();
            req.setAttribute("chemNames",  topChems.get("names"));
            req.setAttribute("chemCounts", topChems.get("counts"));

            // This week's summary numbers
            req.setAttribute("activeThisWeek",   adminDao.getActiveUsersThisWeek());
            req.setAttribute("scansThisWeek",    adminDao.getScansThisWeek());
            req.setAttribute("newUsersThisWeek", adminDao.getNewUsersThisWeek());

            // ─────────────────────────────────────────────────────────────

            req.getRequestDispatcher("/admin.jsp").forward(req, resp);

        } catch (SQLException e) {
            throw new ServletException("Database error in admin panel", e);
        }
    }
}
