package com.example.booksystem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/index") // 保持访问路径设为 /index 不变
public class BookListServlet extends HttpServlet {
    private BookDAO bookDAO = new BookDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 确保请求和响应的字符编码正确，防止搜索中文关键字时出现乱码
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 从前端获取搜索关键字参数（对应 index.jsp 中搜索框的 name="query"）
        String keyword = request.getParameter("query");

        // 2. 调用 DAO 的搜索方法
        // 如果关键字为空或没有输入，searchBooks 内部会自动调用 getAllBooks() 查询所有书籍
        List<Book> bookList = bookDAO.searchBooks(keyword);

        // 3. 将结果存入 request 作用域，取名叫 "books"（保持你原有的命名不变）
        request.setAttribute("books", bookList);

        // 4. 转发（Forward）到 index.jsp 页面进行展示
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }
}