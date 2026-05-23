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
        // 1. 获取要下载的文件相对路径 (来自前端页面传递的参数)
        String filePath = request.getParameter("filePath");
        if (filePath == null || filePath.isEmpty()) {
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().write("<script>alert('文件路径为空！'); history.back();</script>");
            return;
        }

        // 2. 获取服务器上的绝对物理路径
        String absolutePath = getServletContext().getRealPath("/" + filePath);
        File file = new File(absolutePath);

        if (file.exists()) {
            // 3. 【核心步骤】设置响应头，强制告诉浏览器这是一个必须弹出保存对话框的“附件”
            String fileName = file.getName();

            // 对文件名进行 URL 编码，解决 xlsx, docx, 电子书等中文文件名可能出现的乱码或无法下载的问题
            String encodedFileName = URLEncoder.encode(fileName, "UTF-8").replaceAll("\\+", "%20");

            // 设置响应头：attachment 表示附件形式，filename 指定下载框展示的默认文件名
            response.setHeader("Content-Disposition", "attachment;filename=" + encodedFileName);

            // 设置 MIME 类型为通用八位字节流（这样浏览器遇到 pdf, txt, jpg 时也不会直接打开，而是强制进行下载）
            response.setContentType("application/octet-stream");

            // 设置文件长度，以便浏览器在下载时能正确显示进度条
            response.setContentLength((int) file.length());

            // 4. 读取磁盘文件并无损流式写入到 Response 的输出流中
            try (InputStream in = new FileInputStream(file);
                 OutputStream out = response.getOutputStream()) {
                byte[] buffer = new byte[4096];
                int len;
                while ((len = in.read(buffer)) > 0) {
                    out.write(buffer, 0, len);
                }
                out.flush(); // 刷新强制输出
            }
        } else {
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().write("<script>alert('抱歉，服务器上未找到该电子书文件！'); history.back();</script>");
        }
    }
}