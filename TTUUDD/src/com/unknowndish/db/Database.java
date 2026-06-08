package com.unknowndish.db;

import java.io.File;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

import javax.servlet.ServletContext;

public final class Database {

    private static volatile String jdbcUrl;
    private static final Object LOCK = new Object();

    private Database() {
    }

    public static void init(ServletContext ctx) {
        if (jdbcUrl != null) {
            return;
        }
        synchronized (LOCK) {
            if (jdbcUrl != null) {
                return;
            }
            ensureSqliteDriver();
            String path = ctx.getRealPath("/WEB-INF/unknowndish.db");
            if (path == null) {
                path = new File(System.getProperty("java.io.tmpdir"), "unknowndish.db").getAbsolutePath();
            }
            jdbcUrl = "jdbc:sqlite:" + path.replace(File.separatorChar, '/');
            try (Connection c = DriverManager.getConnection(jdbcUrl)) {
                migrate(c);
            } catch (SQLException e) {
                jdbcUrl = null;
                throw new IllegalStateException("Cannot initialize database", e);
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        if (jdbcUrl == null) {
            throw new IllegalStateException("Database not initialized");
        }
        ensureSqliteDriver();
        return DriverManager.getConnection(jdbcUrl);
    }

    /**
     * Tomcat does not always auto-register JDBC drivers from WEB-INF/lib; loading the class fixes
     * "No suitable driver found for jdbc:sqlite:...".
     */
    private static void ensureSqliteDriver() {
        try {
            Class.forName("org.sqlite.JDBC");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException(
                    "SQLite JDBC driver not found. Ensure sqlite-jdbc.jar is in WEB-INF/lib.", e);
        }
    }

    private static void migrate(Connection c) throws SQLException {
        try (Statement st = c.createStatement()) {
            st.executeUpdate("CREATE TABLE IF NOT EXISTS users ("
                    + "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                    + "email TEXT NOT NULL UNIQUE,"
                    + "password TEXT NOT NULL,"
                    + "first_name TEXT NOT NULL,"
                    + "last_name TEXT NOT NULL,"
                    + "phone TEXT,"
                    + "age INTEGER,"
                    + "gender TEXT,"
                    + "allergies TEXT,"
                    + "dietary_restrictions TEXT,"
                    + "medical_conditions TEXT,"
                    + "medications TEXT,"
                    + "health_notes TEXT,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
            st.executeUpdate("CREATE TABLE IF NOT EXISTS foods ("
                    + "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                    + "user_id INTEGER NOT NULL,"
                    + "name TEXT NOT NULL,"
                    + "ingredients TEXT,"
                    + "calories REAL NOT NULL,"
                    + "sugar REAL NOT NULL,"
                    + "fat REAL NOT NULL,"
                    + "sodium REAL NOT NULL,"
                    + "label_image_path TEXT,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "FOREIGN KEY (user_id) REFERENCES users(id))");
            st.executeUpdate("CREATE TABLE IF NOT EXISTS feedback ("
                    + "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                    + "user_id INTEGER NOT NULL,"
                    + "food_id INTEGER NOT NULL,"
                    + "rating INTEGER NOT NULL,"
                    + "comment TEXT,"
                    + "FOREIGN KEY (user_id) REFERENCES users(id),"
                    + "FOREIGN KEY (food_id) REFERENCES foods(id))");
        }
        
        // Alter tables to add created_at if they don't exist
        try (Statement st = c.createStatement()) {
            st.executeUpdate("ALTER TABLE users ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP");
        } catch (SQLException e) {
            // Column might already exist, ignore
        }
        try (Statement st = c.createStatement()) {
            st.executeUpdate("ALTER TABLE foods ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP");
        } catch (SQLException e) {
            // Column might already exist, ignore
        }
    }
}
