package com.unknowndish.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import com.unknowndish.db.Database;
import com.unknowndish.model.UserProfile;

public final class UserDao {

    public boolean emailExists(String email) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement("SELECT 1 FROM users WHERE lower(email)=lower(?)")) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public long createUser(String email, String password, String firstName, String lastName, String phone,
            Integer age, String gender, String allergies, String dietaryRestrictions, String medicalConditions,
            String medications, String healthNotes) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO users (email,password,first_name,last_name,phone,age,gender,allergies,"
                                + "dietary_restrictions,medical_conditions,medications,health_notes) "
                                + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                        Statement.RETURN_GENERATED_KEYS)) {
            int i = 1;
            ps.setString(i++, email.trim().toLowerCase());
            ps.setString(i++, password);
            ps.setString(i++, firstName.trim());
            ps.setString(i++, lastName.trim());
            ps.setString(i++, emptyToNull(phone));
            if (age == null) {
                ps.setNull(i++, java.sql.Types.INTEGER);
            } else {
                ps.setInt(i++, age);
            }
            ps.setString(i++, emptyToNull(gender));
            ps.setString(i++, emptyToNull(allergies));
            ps.setString(i++, emptyToNull(dietaryRestrictions));
            ps.setString(i++, emptyToNull(medicalConditions));
            ps.setString(i++, emptyToNull(medications));
            ps.setString(i++, emptyToNull(healthNotes));
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getLong(1);
                }
            }
        }
        throw new SQLException("No generated key for new user");
    }

    public Long authenticate(String email, String password) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement("SELECT id FROM users WHERE lower(email)=lower(?) "
                        + "AND password=?")) {
            ps.setString(1, email.trim());
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
            }
        }
        return null;
    }

    public String findDisplayName(long userId) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement(
                        "SELECT first_name,last_name FROM users WHERE id=?")) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("first_name") + " " + rs.getString("last_name");
                }
            }
        }
        return "User";
    }

    public UserProfile findProfile(long userId) throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement("SELECT * FROM users WHERE id=?")) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                UserProfile p = new UserProfile();
                p.setUserId(rs.getLong("id"));
                p.setFirstName(rs.getString("first_name"));
                p.setLastName(rs.getString("last_name"));
                p.setEmail(rs.getString("email"));
                p.setPhone(rs.getString("phone"));
                int age = rs.getInt("age");
                p.setAge(rs.wasNull() ? null : age);
                p.setGender(rs.getString("gender"));
                p.setAllergies(rs.getString("allergies"));
                p.setDietaryRestrictions(rs.getString("dietary_restrictions"));
                p.setMedicalConditions(rs.getString("medical_conditions"));
                p.setMedications(rs.getString("medications"));
                p.setHealthNotes(rs.getString("health_notes"));
                return p;
            }
        }
    }

    public void updateHealth(long userId, String phone, Integer age, String gender, String allergies,
            String dietaryRestrictions, String medicalConditions, String medications, String healthNotes)
            throws SQLException {
        try (Connection c = Database.getConnection();
                PreparedStatement ps = c.prepareStatement("UPDATE users SET phone=?,age=?,gender=?,"
                        + "allergies=?,dietary_restrictions=?,medical_conditions=?,medications=?,health_notes=? "
                        + "WHERE id=?")) {
            int i = 1;
            ps.setString(i++, emptyToNull(phone));
            if (age == null) {
                ps.setNull(i++, java.sql.Types.INTEGER);
            } else {
                ps.setInt(i++, age);
            }
            ps.setString(i++, emptyToNull(gender));
            ps.setString(i++, emptyToNull(allergies));
            ps.setString(i++, emptyToNull(dietaryRestrictions));
            ps.setString(i++, emptyToNull(medicalConditions));
            ps.setString(i++, emptyToNull(medications));
            ps.setString(i++, emptyToNull(healthNotes));
            ps.setLong(i++, userId);
            ps.executeUpdate();
        }
    }

    private static String emptyToNull(String s) {
        if (s == null) {
            return null;
        }
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}
