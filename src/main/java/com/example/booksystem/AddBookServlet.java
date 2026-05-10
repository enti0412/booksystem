package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
@WebServlet("/AddBookServlet")
@MultipartConfig // 必须加！否则无法处理文件上传
public class AddBookServlet extends HttpServlet {
    private BookDAO bookDAO = new BookDAO();
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 设置编码防止中文乱码
        request.setCharacterEncoding("UTF-8");
        // 2. 获取普通表单字段
        String name = request.getParameter("bookName");
        String author = request.getParameter("author");
        double price = Double.parseDouble(request.getParameter("price"));
        int stock = Integer.parseInt(request.getParameter("stock"));
        // 3. 处理文件上传
        Part part = request.getPart("coverImage"); // 对应表单中的 name="coverImage"
        // 获取文件名并生成唯一名称防止冲突（比如：abc.jpg -> UUID.jpg）
        String fileName = part.getSubmittedFileName();
        String suffix = fileName.substring(fileName.lastIndexOf(".")); // 获取后缀如 .jpg
        String newFileName = UUID.randomUUID().toString() + suffix;
        // 确定保存路径：保存到 web 目录下的 images 文件夹里
        String savePath = getServletContext().getRealPath("/images");
        File fileDir = new File(savePath);
        if (!fileDir.exists()) fileDir.mkdirs(); // 文件夹不存在就建一个
        // 把文件写到服务器硬盘
        part.write(savePath + File.separator + newFileName);
        // 4. 封装成 Book 对象（路径存入数据库相对路径 images/xxx.jpg）
        Book book = new Book();
        book.setBookName(name);
        book.setAuthor(author);
        book.setPrice(price);
        book.setStock(stock);
        book.setImagePath("images/" + newFileName);
        // 5. 调用 DAO 存入数据库
        bookDAO.addBook(book);
        // 6. 成功后跳转回首页
        response.sendRedirect("index");
    }
}