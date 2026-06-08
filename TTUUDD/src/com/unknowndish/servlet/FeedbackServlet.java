package com.unknowndish.servlet;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.unknowndish.dao.FeedbackDao;
import com.unknowndish.db.Database;

public class FeedbackServlet extends HttpServlet {

    private final FeedbackDao feedback = new FeedbackDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Database.init(getServletContext());
        req.setCharacterEncoding("UTF-8");

        Long userId = currentUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String foodIdRaw = req.getParameter("foodId");
        String ratingRaw = req.getParameter("rating");
        String comment = req.getParameter("comment");
        if (foodIdRaw == null || ratingRaw == null) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        long foodId;
        int rating;
        try {
            foodId = Long.parseLong(foodIdRaw.trim());
            rating = Integer.parseInt(ratingRaw.trim());
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/health-book");
            return;
        }

        if (rating < 1 || rating > 5) {
            resp.sendRedirect(req.getContextPath() + "/result?foodId=" + foodId);
            return;
        }

        try {
            feedback.insert(userId, foodId, rating, comment);
        } catch (SQLException e) {
            HttpSession session = req.getSession();
            session.setAttribute("flashMessage", "Feedback could not be saved.");
            resp.sendRedirect(req.getContextPath() + "/result?foodId=" + foodId);
            return;
        }

        HttpSession session = req.getSession();
        session.setAttribute("flashMessage", "Thanks — your feedback was saved.");
        resp.sendRedirect(req.getContextPath() + "/result?foodId=" + foodId);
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
