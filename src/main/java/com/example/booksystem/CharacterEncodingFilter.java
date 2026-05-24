package com.example.booksystem;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 全局字符编码过滤器
 * 拦截所有请求，统一设置编码为 UTF-8，彻底消除分散在各个 Servlet 中的重复编码设置代码
 */
@WebFilter(filterName = "01_CharacterEncodingFilter", urlPatterns = "/*")
public class CharacterEncodingFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 初始化逻辑，此处无需特异性配置
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        // 1. 统一设置请求的编码，防止接收表单参数时产生中文乱码
        req.setCharacterEncoding("UTF-8");

        // 2. 获取当前请求的 URI 路径（例如：/BookSystem/ebooks/abc.pdf）
        String uri = req.getRequestURI();

        // 3. 【核心修复点】判断是否为静态资源或电子书下载路径
        // 如果访问的是 ebooks 文件夹、images 文件夹，或者常见的静态资源后缀，则不强制设置响应类型为 text/html
        boolean isStaticResource = uri.contains("/ebooks/")
                || uri.contains("/images/")
                || uri.endsWith(".css")
                || uri.endsWith(".js")
                || uri.endsWith(".jpg")
                || uri.endsWith(".png")
                || uri.endsWith(".pdf");

        if (!isStaticResource) {
            // 普通的 Servlet 请求和 JSP 页面，依然强制设置 text/html 类型，确保网页不乱码
            res.setContentType("text/html;charset=UTF-8");
        } else {
            // 如果是电子书等静态资源，交给 Tomcat 自动识别文件真实的 MIME 类型（不设置任何 res.setContentType）
            res.setCharacterEncoding("UTF-8");
        }

        // 4. 放行请求，传递给下一个过滤器或 Servlet
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // 销毁逻辑，此处无需特异性配置
    }
}
