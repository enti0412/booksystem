package com.example.booksystem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {
    private String url = "jdbc:mysql://localhost:3306/bookstore?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private String user = "root";
    private String pwd = "root";

    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, pwd);
    }

    public boolean addToCart(String username, int bookId) {
        String sqlSelect = "SELECT quantity FROM cart WHERE username=? AND book_id=?";
        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlSelect)) {
                ps.setString(1, username);
                ps.setInt(2, bookId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String sqlUpdate = "UPDATE cart SET quantity = quantity + 1 WHERE username=? AND book_id=?";
                        try (PreparedStatement psUp = conn.prepareStatement(sqlUpdate)) {
                            psUp.setString(1, username);
                            psUp.setInt(2, bookId);
                            return psUp.executeUpdate() > 0;
                        }
                    } else {
                        String sqlInsert = "INSERT INTO cart (username, book_id, quantity) VALUES (?, ?, 1)";
                        try (PreparedStatement psIn = conn.prepareStatement(sqlInsert)) {
                            psIn.setString(1, username);
                            psIn.setInt(2, bookId);
                            return psIn.executeUpdate() > 0;
                        }
                    }
                }
            }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public List<Book> getCartItems(String username) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT b.*, c.quantity FROM cart c JOIN books b ON c.book_id = b.id WHERE c.username=?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    // 我们借用 stock 代表购物车中的购买数量
                    list.add(new Book(rs.getInt("id"), rs.getString("book_name"),
                            rs.getString("author"), rs.getDouble("price"),
                            rs.getInt("quantity"), rs.getString("image_path")));
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean clearCart(String username) {
        String sql = "DELETE FROM cart WHERE username=?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // 🌟 新增：根据用户名和图书ID，将单项商品移出购物车
    public boolean deleteCartItem(String username, int bookId) {
        String sql = "DELETE FROM cart WHERE username=? AND book_id=?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setInt(2, bookId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}