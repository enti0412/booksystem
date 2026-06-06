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

        // 3. 处理封面图片上传 (必填项)
        Part imagePart = request.getPart("coverImage");
        String imgFileName = imagePart.getSubmittedFileName();
        String imgSuffix = imgFileName.substring(imgFileName.lastIndexOf("."));
        String newImgName = UUID.randomUUID().toString() + imgSuffix;

        String imgSavePath = getServletContext().getRealPath("/images");
        File imgDir = new File(imgSavePath);
        if (!imgDir.exists()) imgDir.mkdirs();
        imagePart.write(imgSavePath + File.separator + newImgName);

        // 4. 处理电子书附件上传 (选填项)
        String finalEbookPath = null; // 默认为 NULL
        Part ebookPart = request.getPart("ebookFile"); // 对应表单中的 name="ebookFile"

        if (ebookPart != null && ebookPart.getSize() > 0) {
            String ebookFileName = ebookPart.getSubmittedFileName();
            if (ebookFileName != null && !ebookFileName.trim().isEmpty()) {
                // 提取文件后缀 (例如 .pdf, .docx, .xlsx)
                String ebookSuffix = ebookFileName.substring(ebookFileName.lastIndexOf("."));
                String newEbookName = UUID.randomUUID().toString() + ebookSuffix;

                // 确保存储在项目的 web/ebooks 路径下
                String ebookSavePath = getServletContext().getRealPath("/ebooks");
                File ebookDir = new File(ebookSavePath);
                if (!ebookDir.exists()) ebookDir.mkdirs();

                // 写入服务器磁盘
                ebookPart.write(ebookSavePath + File.separator + newEbookName);
                finalEbookPath = "ebooks/" + newEbookName; // 赋值为相对存储路径
            }
        }

        // 5. 封装成 Book 对象并存入数据库
        Book book = new Book();
        book.setBookName(name);
        book.setAuthor(author);
        book.setPrice(price);
        book.setStock(stock);
        book.setImagePath("images/" + newImgName);
        book.setEbookPath(finalEbookPath); // 存入电子书相对路径或 NULL

        // 6. 调用 DAO 存入数据库
        bookDAO.addBook(book);

        // 7. 刷新 ServletContext 中的全局图书缓存，确保 JSP 页面能读到最新数据
        BookServletContextListenner.refreshBooks(getServletContext());

        // 8. 成功后跳转回首页
        response.sendRedirect("index");
    }
}