package com.unknowndish.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.unknowndish.dao.UserDao;
import com.unknowndish.db.Database;
import com.unknowndish.model.UserProfile;

public class HealthBookServlet extends HttpServlet {

    private static final Pattern RE_PHONE = Pattern.compile("^\\d{10}$");

    private final UserDao users = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        Long userId = currentUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        try {
            UserProfile profile = users.findProfile(userId);
            if (profile == null) {
                resp.sendRedirect(req.getContextPath() + "/login.jsp");
                return;
            }
            req.setAttribute("profile", profile);
            req.getRequestDispatcher("/health-book.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Could not load your health book.");
            req.getRequestDispatcher("/health-book.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        req.setCharacterEncoding("UTF-8");
        Long userId = currentUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String phone = req.getParameter("phone");
        String ageRaw = req.getParameter("age");
        String gender = req.getParameter("gender");
        String allergies = req.getParameter("allergies");
        String dietary = req.getParameter("dietaryRestrictions");
        String medical = req.getParameter("medicalConditions");
        String medications = req.getParameter("medications");
        String healthNotes = req.getParameter("healthNotes");

        // --- Phone validation (optional field) ---
        if (phone != null && !phone.trim().isEmpty() && !RE_PHONE.matcher(phone.trim()).matches()) {
            try {
                UserProfile profile = users.findProfile(userId);
                req.setAttribute("profile", profile);
            } catch (SQLException ignored) { }
            req.setAttribute("error", "Phone number must be exactly 10 digits.");
            req.getRequestDispatcher("/health-book.jsp").forward(req, resp);
            return;
        }

        Integer age = null;
        if (ageRaw != null && !ageRaw.trim().isEmpty()) {
            try {
                age = Integer.parseInt(ageRaw.trim());
            } catch (NumberFormatException e) {
                try {
                    UserProfile profile = users.findProfile(userId);
                    req.setAttribute("profile", profile);
                } catch (SQLException ignored) {
                    // ignore
                }
                req.setAttribute("error", "Age must be a number.");
                req.getRequestDispatcher("/health-book.jsp").forward(req, resp);
                return;
            }
        }

        try {
            users.updateHealth(userId, phone, age, gender, allergies, dietary, medical, medications, healthNotes);
        } catch (SQLException e) {
            try {
                UserProfile profile = users.findProfile(userId);
                req.setAttribute("profile", profile);
            } catch (SQLException ignored) {
                // ignore
            }
            req.setAttribute("error", "Could not save changes.");
            req.getRequestDispatcher("/health-book.jsp").forward(req, resp);
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/health-book");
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
