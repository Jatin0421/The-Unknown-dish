package com.unknowndish.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.unknowndish.dao.UserDao;
import com.unknowndish.db.Database;

public class RegisterServlet extends HttpServlet {

    private static final Pattern RE_USERNAME = Pattern.compile("^[A-Za-z0-9_]+$");
    private static final Pattern RE_EMAIL    = Pattern.compile("^[A-Za-z0-9._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}$");
    private static final Pattern RE_PHONE    = Pattern.compile("^\\d{10}$");

    private final UserDao users = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        req.setCharacterEncoding("UTF-8");

        String firstName = req.getParameter("firstName");
        String lastName = req.getParameter("lastName");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String ageRaw = req.getParameter("age");
        String gender = req.getParameter("gender");
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirmPassword");
        String allergies = req.getParameter("allergies");
        String dietary = req.getParameter("dietaryRestrictions");
        String medical = req.getParameter("medicalConditions");
        String medications = req.getParameter("medications");
        String notes = req.getParameter("notes");

        if (isEmpty(firstName) || isEmpty(lastName) || isEmpty(email) || isEmpty(password) || isEmpty(confirm)) {
            req.setAttribute("error", "Please complete all required fields.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // --- Validate username (first/last name) ---
        if (!RE_USERNAME.matcher(firstName.trim()).matches()) {
            req.setAttribute("error", "First name: only letters, numbers and underscores are allowed.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        if (!RE_USERNAME.matcher(lastName.trim()).matches()) {
            req.setAttribute("error", "Last name: only letters, numbers and underscores are allowed.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // --- Validate email ---
        if (!RE_EMAIL.matcher(email.trim()).matches()) {
            req.setAttribute("error", "Please enter a valid email address.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // --- Validate phone (optional) ---
        if (!isEmpty(phone) && !RE_PHONE.matcher(phone.trim()).matches()) {
            req.setAttribute("error", "Phone number must be exactly 10 digits.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // --- Validate password complexity ---
        if (!isValidPassword(password)) {
            req.setAttribute("error", "Password must be at least 6 characters with an uppercase letter, a lowercase letter, and an @ symbol.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (!password.equals(confirm)) {
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        Integer age = null;
        if (!isEmpty(ageRaw)) {
            try {
                age = Integer.parseInt(ageRaw.trim());
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Age must be a number.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }
        }

        try {
            if (users.emailExists(email)) {
                req.setAttribute("error", "An account with this email already exists.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }
            users.createUser(email, password, firstName, lastName, phone, age, gender, allergies, dietary, medical,
                    medications, notes);
        } catch (SQLException e) {
            req.setAttribute("error", "Registration failed. Please try again.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        req.setAttribute("message", "Account created. You can sign in now.");
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    private static boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }

    private static boolean isValidPassword(String p) {
        if (p == null || p.length() < 6) return false;
        boolean hasLower = false, hasUpper = false, hasAt = false;
        for (char c : p.toCharArray()) {
            if (Character.isLowerCase(c)) hasLower = true;
            if (Character.isUpperCase(c)) hasUpper = true;
            if (c == '@') hasAt = true;
        }
        return hasLower && hasUpper && hasAt;
    }
}
