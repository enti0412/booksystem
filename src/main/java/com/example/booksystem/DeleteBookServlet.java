package com.example.booksystem;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
@WebServlet("/DeleteBookServlet")
public class DeleteBookServlet extends HttpServlet {
    private BookDAO bookDAO = new BookDAO();
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // 1. 获取 ID
        String idStr = request.getParameter("id");
        if (idStr != null) {
            bookDAO.deleteBook(Integer.parseInt(idStr));
            // 删除成功后刷新 ServletContext 中的全局图书缓存
            BookServletContextListenner.refreshBooks(getServletContext());
        }
        // 2. 删完后重新跳转到 /index，让页面重跑一遍查询逻辑
        response.sendRedirect("index");
    }
}