package com.unknowndish.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import com.unknowndish.db.Database;
import com.unknowndish.model.Food;

public final class FoodDao {

    public long insert(Food food) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO foods (user_id,name,ingredients,calories,sugar,fat,sodium,label_image_path) "
                                + "VALUES (?,?,?,?,?,?,?,?)",
                        Statement.RETURN_GENERATED_KEYS)) {
            int i = 1;
            ps.setLong(i++, food.getUserId());
            ps.setString(i++, food.getName());
            ps.setString(i++, food.getIngredients());
            ps.setDouble(i++, food.getCalories());
            ps.setDouble(i++, food.getSugar());
            ps.setDouble(i++, food.getFat());
            ps.setDouble(i++, food.getSodium());
            ps.setString(i++, food.getLabelImagePath());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getLong(1);
                }
            }
        }
        throw new SQLException("No generated key for food");
    }

    public Food findByIdForUser(long foodId, long userId) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement(
                        "SELECT * FROM foods WHERE id=? AND user_id=?")) {
            ps.setLong(1, foodId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                return map(rs);
            }
        }
    }

    private static Food map(ResultSet rs) throws SQLException {
        Food f = new Food();
        f.setId(rs.getLong("id"));
        f.setUserId(rs.getLong("user_id"));
        f.setName(rs.getString("name"));
        f.setIngredients(rs.getString("ingredients"));
        f.setCalories(rs.getDouble("calories"));
        f.setSugar(rs.getDouble("sugar"));
        f.setFat(rs.getDouble("fat"));
        f.setSodium(rs.getDouble("sodium"));
        f.setLabelImagePath(rs.getString("label_image_path"));
        return f;
    }
}
