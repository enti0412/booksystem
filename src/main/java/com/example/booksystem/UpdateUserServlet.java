package com.example.booksystem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/UpdateUserServlet")
public class UpdateUserServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        // 1. 获取表单提交上来的参数
        int id = Integer.parseInt(request.getParameter("id"));
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // 2. 封装成 User 对象
        User u = new User(id, null, password, role);

        // 3. 调用 DAO 层修改数据库
        boolean success = userDAO.updateUser(u);

        // 4. 修改成功后重定向回 admin.jsp
        if (success) {
            response.sendRedirect("admin.jsp");
        } else {
            response.getWriter().print("<script>alert('Update failed!'); window.location.href='admin.jsp';</script>");
        }
    }
}