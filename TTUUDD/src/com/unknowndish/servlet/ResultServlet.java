package com.unknowndish.servlet;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.unknowndish.dao.FoodDao;
import com.unknowndish.dao.UserDao;
import com.unknowndish.db.Database;
import com.unknowndish.model.Food;
import com.unknowndish.model.UserProfile;
import com.unknowndish.service.AnalysisService;

public class ResultServlet extends HttpServlet {

    private final FoodDao foods = new FoodDao();
    private final UserDao users = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        serve(req, resp, req.getParameter("foodId"));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        Object fid = req.getAttribute("foodId");
        if (fid != null) {
            serve(req, resp, String.valueOf(fid));
        } else {
            serve(req, resp, req.getParameter("foodId"));
        }
    }

    private void serve(HttpServletRequest req, HttpServletResponse resp, String foodIdRaw)
            throws ServletException, IOException {

        Long userId = currentUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        if (foodIdRaw == null || foodIdRaw.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        long foodId;
        try {
            foodId = Long.parseLong(foodIdRaw.trim());
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        Food food;
        UserProfile profile;
        try {
            food = foods.findByIdForUser(foodId, userId);
            if (food == null) {
                resp.sendRedirect(req.getContextPath() + "/health-book");
                return;
            }
            profile = users.findProfile(userId);
        } catch (SQLException e) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        AnalysisService.populateRequest(req, food, profile);

        HttpSession session = req.getSession(false);
        if (session != null) {
            Object flash = session.getAttribute("flashMessage");
            if (flash != null) {
                req.setAttribute("flashMessage", flash);
                session.removeAttribute("flashMessage");
            }
        }

        Object note = req.getAttribute("analysisNote");
        if (note != null) {
            req.setAttribute("analysisNote", note);
        }

        req.getRequestDispatcher("/result.jsp").forward(req, resp);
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
