package com.example.booksystem;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class BookDAO {
    private String url = "jdbc:mysql://124.71.33.192:3306/entibookstore?useSSL=false&serverTimezone=UTC";
    private String user = "root";
    private String pwd = "Hf12345678@";
    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, pwd);
    }
    // 1. 查询所有 (R)
    public List<Book> getAllBooks() {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Book book = new Book(
                        rs.getInt("id"),
                        rs.getString("book_name"),
                        rs.getString("author"),
                        rs.getDouble("price"),
                        rs.getInt("stock"),
                        rs.getString("image_path"),
                        rs.getString("ebook_path") // 映射新字段
                );
                list.add(book);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
    // 根据关键字搜索书名或作者
    public List<Book> searchBooks(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return getAllBooks();
        }
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE book_name LIKE ? OR author LIKE ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            ps.setString(2, "%" + keyword + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Book book = new Book(
                            rs.getInt("id"),
                            rs.getString("book_name"),
                            rs.getString("author"),
                            rs.getDouble("price"),
                            rs.getInt("stock"),
                            rs.getString("image_path"),
                            rs.getString("ebook_path") // 映射新字段
                    );
                    list.add(book);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
    // 2. 删除 (D)
    public boolean deleteBook(int id) {
        String sql = "DELETE FROM books WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
    // 3. 新增 (C)
    public boolean addBook(Book book) {
        String sql = "INSERT INTO books (book_name, author, price, stock, image_path, ebook_path) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getAuthor());
            ps.setDouble(3, book.getPrice());
            ps.setInt(4, book.getStock());
            ps.setString(5, book.getImagePath());
            ps.setString(6, book.getEbookPath()); // 存入电子书路径（可为NULL）
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
    // 根据 ID 查单本 (用于编辑回显)
    public Book getBookById(int id) {
        String sql = "SELECT * FROM books WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Book(
                            rs.getInt("id"),
                            rs.getString("book_name"),
                            rs.getString("author"),
                            rs.getDouble("price"),
                            rs.getInt("stock"),
                            rs.getString("image_path"),
                            rs.getString("ebook_path") // 映射新字段
                    );
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }
    // 更新书籍 (U)
    public boolean updateBook(Book book) {
        String sql = "UPDATE books SET book_name=?, author=?, price=?, stock=? WHERE id=?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getAuthor());
            ps.setDouble(3, book.getPrice());
            ps.setInt(4, book.getStock());
            ps.setInt(5, book.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
    // 根据书籍ID获取库存
    public int getStockById(int id) {
        int stock = 0;
        String sql = "SELECT stock FROM books WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stock = rs.getInt("stock");
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return stock;
    }
    // 扣减库存
    public boolean reduceStock(int id, int amount) {
        String sql = "UPDATE books SET stock = stock - ? WHERE id = ? AND stock >= ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, amount);
            ps.setInt(2, id);
            ps.setInt(3, amount);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}