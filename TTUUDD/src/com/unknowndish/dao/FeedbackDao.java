package com.unknowndish.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import com.unknowndish.db.Database;

public final class FeedbackDao {

    public void insert(long userId, long foodId, int rating, String comment) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO feedback (user_id,food_id,rating,comment) VALUES (?,?,?,?)")) {
            ps.setLong(1, userId);
            ps.setLong(2, foodId);
            ps.setInt(3, rating);
            ps.setString(4, comment == null || comment.trim().isEmpty() ? null : comment.trim());
            ps.executeUpdate();
        }
    }
}
