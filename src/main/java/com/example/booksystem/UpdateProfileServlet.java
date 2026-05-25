package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession; // 🌟 引入HttpSession类
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/UpdateProfileServlet")
public class UpdateProfileServlet extends HttpServlet {

    // 数据库配置信息：与项目中的DAO配置完美对齐
    private String url = "jdbc:mysql://localhost:3306/bookstore?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private String dbUser = "root";
    private String dbPwd = "root";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1. 设置请求和响应编码，防止中文乱码
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 2. 接收表单参数
        String oldUsername = request.getParameter("oldUsername");
        String newUsername = request.getParameter("newUsername");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // 3. 基础逻辑校验
        if (newUsername == null || newUsername.trim().isEmpty()) {
            request.setAttribute("error", "新用户名不能为空！");
            request.getRequestDispatcher("customer_profile.jsp").forward(request, response);
            return;
        }

        // 如果用户输入了密码，需要校验两次输入的密码是否一致
        if (newPassword != null && !newPassword.isEmpty()) {
            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("error", "两次输入的新密码不一致！");
                request.getRequestDispatcher("customer_profile.jsp").forward(request, response);
                return;
            }
        }

        // 4. 执行数据库更新流程
        Connection conn = null;
        PreparedStatement psCheck = null;
        PreparedStatement psUpdate = null;
        ResultSet rsCheck = null;

        try {
            // 注册并获取驱动连接（替代并解决原先不存在的DBUtils报错）
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPwd);

            // 🌟 核心安全改进：如果要修改新名字，先去数据库查查新名字是不是被别人占用了
            if (!newUsername.equals(oldUsername)) {
                String sqlCheck = "SELECT id FROM user WHERE username = ?";
                psCheck = conn.prepareStatement(sqlCheck);
                psCheck.setString(1, newUsername);
                rsCheck = psCheck.executeQuery();
                if (rsCheck.next()) {
                    request.setAttribute("error", "该新用户名已被其他读者占用，请换一个！");
                    request.getRequestDispatcher("customer_profile.jsp").forward(request, response);
                    return;
                }
            }

            // 5. 根据是否修改密码，动态拼接更新 SQL 语句
            String sqlUpdate;
            boolean isChangingPassword = (newPassword != null && !newPassword.isEmpty());

            if (isChangingPassword) {
                sqlUpdate = "UPDATE user SET username = ?, password = ? WHERE username = ?";
            } else {
                sqlUpdate = "UPDATE user SET username = ? WHERE username = ?";
            }

            psUpdate = conn.prepareStatement(sqlUpdate);
            if (isChangingPassword) {
                psUpdate.setString(1, newUsername);
                // 🌟【重大漏洞修复】：使用 SecurityUtil.md5 转换普通用户修改的新密码，防止明文入库
                psUpdate.setString(2, SecurityUtil.md5(newPassword));
                psUpdate.setString(3, oldUsername);
            } else {
                psUpdate.setString(1, newUsername);
                psUpdate.setString(2, oldUsername);
            }

            int rows = psUpdate.executeUpdate();

            if (rows > 0) {
                // 6. 🌟 关键：同步修改购物车中的旧用户名（防止用户名改了之后购物车数据丢失）
                if (!newUsername.equals(oldUsername)) {
                    String sqlCartUpdate = "UPDATE cart SET username = ? WHERE username = ?";
                    try (PreparedStatement psCart = conn.prepareStatement(sqlCartUpdate)) {
                        psCart.setString(1, newUsername);
                        psCart.setString(2, oldUsername);
                        psCart.executeUpdate();
                    }
                }

                // 7. 🌟 关键：更新成功后，必须同步重写用户的 Cookie 信息，否则 Filter 会判定为未登录或展示旧名字
                Cookie nameCookie = new Cookie("auto_user", URLEncoder.encode(newUsername, "UTF-8"));
                nameCookie.setPath("/");
                nameCookie.setMaxAge(7 * 24 * 60 * 60); // 默认保存7天有效期
                response.addCookie(nameCookie);

                // 🌟【同时修复自动登录防篡改令牌】：当用户名修改时，必须重新生成下发配对的安全签名 Cookie，否则自动登录系统会报警
                String tokenSignature = SecurityUtil.md5(newUsername + SecurityUtil.COOKIE_SALT);
                Cookie signCookie = new Cookie("auto_sign", tokenSignature);
                signCookie.setPath("/");
                signCookie.setMaxAge(7 * 24 * 60 * 60);
                response.addCookie(signCookie);

                // 🌟 同步刷新 Session 域，确保整个浏览器的所有页面（包括首页和官网）能实时拿到最新的用户名
                HttpSession session = request.getSession();
                session.setAttribute("loginUser", newUsername);

                // 刷新当前的 request 域，防止页面顶部校验报错
                request.setAttribute("loginUser", newUsername);
                request.setAttribute("message", "个人资料修改成功！");
            } else {
                request.setAttribute("error", "修改失败，未找到该读者记录！");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "系统数据库操作异常：" + e.getMessage());
        } finally {
            // 8. 严谨关闭数据库连接资源
            try { if (rsCheck != null) rsCheck.close(); } catch (Exception e) {}
            try { if (psCheck != null) psCheck.close(); } catch (Exception e) {}
            try { if (psUpdate != null) psUpdate.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        // 9. 带着提示消息流，通过服务器内转发回个人中心页面展示
        request.getRequestDispatcher("customer_profile.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}