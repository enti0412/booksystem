package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
/**
 * 更新 Servlet：接收修改表单的数据，执行数据库 UPDATE 操作
 */
@WebServlet("/UpdateBookServlet")
public class UpdateBookServlet extends HttpServlet {
    private BookDAO bookDAO = new BookDAO();
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 设置字符编码，防止接收到的中文参数乱码
        request.setCharacterEncoding("UTF-8");
        try {
            // 2. 从表单接收参数（注意：ID 是隐藏域传过来的）
            int id = Integer.parseInt(request.getParameter("id"));
            String bookName = request.getParameter("bookName");
            String author = request.getParameter("author");
            double price = Double.parseDouble(request.getParameter("price"));
            int stock = Integer.parseInt(request.getParameter("stock"));
            // 3. 封装成 Book 对象
            Book book = new Book();
            book.setId(id);
            book.setBookName(bookName);
            book.setAuthor(author);
            book.setPrice(price);
            book.setStock(stock);
            // 注意：这里我们暂时不修改图片路径，保留原来的图片
            // 4. 调用 DAO 执行更新逻辑
            boolean success = bookDAO.updateBook(book);
            if (success) {
                BookServletContextListenner.refreshBooks(getServletContext());
                System.out.println("书籍 ID:" + id + " 信息更新成功！");}
        } catch (Exception e) {
            e.printStackTrace();}
        // 5. 修改完成后，重定向回首页（走 /index 对应的 BookListServlet）
        response.sendRedirect("index");
    }}

