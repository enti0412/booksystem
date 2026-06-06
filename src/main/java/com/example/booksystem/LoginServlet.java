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

        String url = "jdbc:mysql://124.71.33.192:3306/entibookstore?useSSL=false&serverTimezone=UTC";
        String dbUser = "root";
        String dbPwd = "Hf12345678@";
        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPwd);
            String sql = "SELECT * FROM user WHERE username = ? AND password = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, userParam);
            // 🌟 安全加固：使用加密后的密码密文进行数据库比对，防止明文匹配
            ps.setString(2, SecurityUtil.md5(pwdParam));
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

                // --- 🌟 升级安全自动登录 Cookie 逻辑：下发用户名Cookie + 专属数字签名Cookie ---
                Cookie nameCookie = new Cookie("auto_user", URLEncoder.encode(userParam, "UTF-8"));
                nameCookie.setPath("/");

                // 利用“用户名 + 服务器专属密钥”动态生成不可伪造的哈希令牌签名
                String tokenSignature = SecurityUtil.md5(userParam + SecurityUtil.COOKIE_SALT);
                Cookie signCookie = new Cookie("auto_sign", tokenSignature);
                signCookie.setPath("/");

                if (remember != null && remember.equals("on")) {
                    nameCookie.setMaxAge(7 * 24 * 60 * 60);
                    signCookie.setMaxAge(7 * 24 * 60 * 60); // 签名生命周期与用户名Cookie完全一致
                    System.out.println("用户勾选了自动登录，安全令牌Cookie有效期7天");
                } else {
                    nameCookie.setMaxAge(-1);
                    signCookie.setMaxAge(-1);
                    System.out.println("用户未勾选，设置为会话Cookie");
                }

                // 将安全Cookie对同时响应给客户端浏览器
                response.addCookie(nameCookie);
                response.addCookie(signCookie);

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