package com.example.booksystem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/DeleteCartItemServlet")
public class DeleteCartItemServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        // 1. 获取登录用户名
        Object userObj = request.getAttribute("loginUser");
        String loginUser = (userObj != null) ? userObj.toString() : null;

        if (loginUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. 获取图书 ID
        String bookIdStr = request.getParameter("bookId");
        if (bookIdStr != null && !bookIdStr.isEmpty()) {
            int bookId = Integer.parseInt(bookIdStr);
            CartDAO cartDAO = new CartDAO();
            cartDAO.deleteCartItem(loginUser, bookId);
        }

        // 3. 移出后重定向回购物车页面
        response.sendRedirect("cart.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}