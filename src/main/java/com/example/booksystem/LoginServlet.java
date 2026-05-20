package com.example.booksystem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;
import java.net.URLEncoder;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("utf-8");
        response.setContentType("text/html;charset=utf-8");

        // 1. 获取页面参数
        String userParam = request.getParameter("username");
        String pwdParam = request.getParameter("password");
        String remember = request.getParameter("remember");

        String url = "jdbc:mysql://localhost:3306/bookstore?serverTimezone=UTC";
        String dbUser = "root";
        String dbPwd = "root";
        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPwd);
            String sql = "SELECT * FROM user WHERE username = ? AND password = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, userParam);
            ps.setString(2, pwdParam);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // 🌟 新增：利用上面新建的方法查出当前用户的角色，并存入 Session
                UserDAO userDAO = new UserDAO();
                User loginAccount = userDAO.getUserByUsername(userParam);
                if (loginAccount != null) {
                    HttpSession session = request.getSession();
                    session.setAttribute("userRole", loginAccount.getRole());
                    session.setAttribute("loginUser", userParam);
                }

                // --- 保持你原有的自动登录 Cookie 逻辑不变 ---
                Cookie nameCookie = new Cookie("auto_user", URLEncoder.encode(userParam, "UTF-8"));
                nameCookie.setPath("/");
                if (remember != null && remember.equals("on")) {
                    nameCookie.setMaxAge(7 * 24 * 60 * 60);
                    System.out.println("用户勾选了自动登录，有效期7天");
                } else {
                    nameCookie.setMaxAge(-1);
                    System.out.println("用户未勾选，设置为会话Cookie");
                }
                response.addCookie(nameCookie);
                response.sendRedirect("index");
            } else {
                response.sendRedirect("login.jsp?error=1");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("系统错误：" + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }
}