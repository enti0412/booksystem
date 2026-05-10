package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
/**
 * 编辑中转 Servlet：根据 ID 查出书籍信息，转发到修改页面
 */
@WebServlet("/EditBookServlet")
public class EditBookServlet extends HttpServlet {
    private BookDAO bookDAO = new BookDAO();
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 从 URL 获取要编辑的书籍 ID
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            try {
                int id = Integer.parseInt(idStr);
                // 2. 调用 DAO 查询该 ID 的详细数据
                Book book = bookDAO.getBookById(id);
                if (book != null) {
                    // 3. 将查询到的 Book 对象存入 request 作用域
                    request.setAttribute("book", book);
                    // 4. 转发（Forward）到 editBook.jsp 页面展示数据
                    request.getRequestDispatcher("editBook.jsp").forward(request, response);
                } else {
                    // 如果找不到书，直接回首页
                    response.sendRedirect("index");
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
                response.sendRedirect("index");
            }
        } else {
            response.sendRedirect("index");
        }
    }
}