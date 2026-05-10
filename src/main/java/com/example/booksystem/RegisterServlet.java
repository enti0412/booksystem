package com.example.booksystem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String u = request.getParameter("username");
        String p = request.getParameter("password");

        // 🌟 1. 核心改进：先查一下数据库里有没有这个用户名
        User existingUser = userDAO.getUserByUsername(u);

        if (existingUser != null) {
            // 2. 如果查到了，说明名字已被占用，带上 error=1 状态码重定向回注册页
            response.sendRedirect("register.jsp?error=1");
        } else {
            // 3. 如果没查到，说明该用户名可用，继续执行原有的注册流程
            User userObj = new User(0, u, p, "customer");
            boolean ok = userDAO.register(userObj);
            if (ok) {
                response.sendRedirect("login.jsp?registered=1");
            } else {
                response.sendRedirect("register.jsp?error=1");
            }
        }
    }
}