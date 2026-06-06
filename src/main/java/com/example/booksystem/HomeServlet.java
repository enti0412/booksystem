package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLDecoder;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/HomeServlet")
public class HomeServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("utf-8");
        response.setContentType("text/html;charset=utf-8");

        HttpSession session = request.getSession();
        String loginUser = (String) session.getAttribute("loginUser");

        // 1. 自动登录/身份识别桥梁：如果Session里没有，尝试从Cookie里读取已记录的用户
        if (loginUser == null) {
            Cookie[] cookies = request.getCookies();
            if (cookies != null) {
                for (Cookie cookie : cookies) {
                    if ("auto_user".equals(cookie.getName())) {
                        loginUser = URLDecoder.decode(cookie.getValue(), "UTF-8");
                        // 帮用户把Session补上，确保状态同步
                        session.setAttribute("loginUser", loginUser);

                        // 顺便补上角色信息（保持与你LoginServlet一致的稳健风格）
                        try {
                            UserDAO userDAO = new UserDAO();
                            User loginAccount = userDAO.getUserByUsername(loginUser);
                            if (loginAccount != null) {
                                session.setAttribute("userRole", loginAccount.getRole());
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                        break;
                    }
                }
            }
        }

        // 2. 从数据库动态读取 4 本精选图书作为官网“镇店之宝”橱窗展示
        List<Map<String, Object>> featuredBooks = new ArrayList<>();
        String url = "jdbc:mysql://124.71.33.192:3306/entibookstore?useSSL=false&serverTimezone=UTC";
        String dbUser = "root";
        String dbPwd = "Hf12345678@";
        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPwd);
            // 查出库存大于0的前4本书展示在官网大厅
            String sql = "SELECT * FROM book WHERE stock > 0 LIMIT 4";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> book = new HashMap<>();
                book.put("id", rs.getInt("id"));
                book.put("name", rs.getString("name"));
                book.put("author", rs.getString("author"));
                book.put("price", rs.getDouble("price"));
                book.put("cover", rs.getString("cover")); // 这里的图片列名需对应你book表的字段
                featuredBooks.add(book);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }

        // 3. 将数据放入请求域，转发到高级精美的 home.jsp 官网
        request.setAttribute("featuredBooks", featuredBooks);
        request.getRequestDispatcher("home.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}