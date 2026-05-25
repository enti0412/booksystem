package com.example.booksystem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {
    private String url = "jdbc:mysql://localhost:3306/bookstore?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private String user = "root";
    private String pwd = "root";

    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, pwd);
    }

    // 根据用户名获取用户对象，用于登录时取出角色(role)
    public User getUserByUsername(String username) {
        String sql = "SELECT * FROM user WHERE username = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new User(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("password"),
                            rs.getString("role")
                    );
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    // 注册新用户
    public boolean register(User userObj) {
        String sql = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userObj.getUsername());
            // 安全加固：将明文密码转化为MD5密文再存储，解决明文存储隐患
            ps.setString(2, SecurityUtil.md5(userObj.getPassword()));
            ps.setString(3, userObj.getRole() == null ? "customer" : userObj.getRole());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // 查询所有用户 (R)
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM user";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new User(rs.getInt("id"), rs.getString("username"), rs.getString("password"), rs.getString("role")));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // ==================== 根据关键字模糊搜索用户 ====================
    public List<User> searchUsers(String keyword) {
        List<User> list = new ArrayList<>();
        // 匹配用户名(username)或者系统角色(role)
        String sql = "SELECT * FROM user WHERE username LIKE ? OR role LIKE ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String matchPattern = "%" + keyword.trim() + "%";
            ps.setString(1, matchPattern);
            ps.setString(2, matchPattern);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new User(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("password"),
                            rs.getString("role")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 修改用户信息 (U)
    // 🌟 核心升级点：引入智能正则拦截，彻底切断管理员在后台编辑资料时的“二次加密漏洞”
    public boolean updateUser(User u) {
        String sql = "UPDATE user SET password=?, role=? WHERE id=?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String finalPassword = u.getPassword();

            // 使用正则表达式精确匹配 32 位十六进制特征 (包含数字 0-9 以及字母 a-f, A-F)
            if (finalPassword != null && finalPassword.matches("^[a-fA-F0-9]{32}$")) {
                // 情况 1：长度正好是 32 位且符合哈希特征，证明前端回显的是已加密的现有密文，直接保留原密码入库
                System.out.println("[DAO安全卫士] 检测到传入密码已是密文，已拦截二次加密。");
            } else {
                // 情况 2：不符合 32 位哈希格式（如新设置的明文明字），触发标准的单向哈希加密
                finalPassword = SecurityUtil.md5(finalPassword);
                System.out.println("[DAO安全卫士] 检测到新明文密码输入，已转换为全新 MD5 密文存储。");
            }

            ps.setString(1, finalPassword);
            ps.setString(2, u.getRole());
            ps.setInt(3, u.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // 删除用户 (D)
    public boolean deleteUser(int id) {
        String sql = "DELETE FROM user WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public User getUserById(int id) {
        String sql = "SELECT * FROM user WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new User(rs.getInt("id"), rs.getString("username"), rs.getString("password"), rs.getString("role"));
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }
}