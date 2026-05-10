package com.example.booksystem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.*;
import java.net.URLEncoder;
@WebServlet("/DownloadServlet")
public class DownloadServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 获取要下载的文件相对路径 (来自 index.jsp 的 filePath 参数)
        String filePath = request.getParameter("filePath");
        if (filePath == null || filePath.isEmpty()) {
            response.getWriter().write("文件路径为空！");
            return;
        }
        // 2. 获取服务器上的绝对物理路径
        String absolutePath = getServletContext().getRealPath("/" + filePath);
        File file = new File(absolutePath);
        if (file.exists()) {
            // 3. 【核心步骤】设置响应头，告诉浏览器这是一个需要“下载”的附件
            // 获取文件名
            String fileName = file.getName();
            // 对文件名进行 URL 编码，防止中文文件名乱码
            String encodedFileName = URLEncoder.encode(fileName, "UTF-8");
            // 设置头信息：attachment 表示附件，filename 指定下载后的名字
            response.setHeader("Content-Disposition", "attachment;filename=" + encodedFileName);
            // 设置 MIME 类型为二进制流，这样浏览器就不会尝试直接打开它
            response.setContentType("application/octet-stream");
            // 设置文件大小，让浏览器显示下载进度条
            response.setContentLength((int) file.length());
            // 4. 读取文件并写入到 Response 的输出流中
            try (InputStream in = new FileInputStream(file);
                 OutputStream out = response.getOutputStream()) {
                byte[] buffer = new byte[4096];
                int len;
                while ((len = in.read(buffer)) > 0) {
                    out.write(buffer, 0, len);
                }
                out.flush(); // 刷新缓冲区
            }
        } else {
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().write("抱歉，服务器上找不到该文件！路径：" + absolutePath);
        }
    }
}