package com.example.booksystem;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.net.URLDecoder; // 必须导入

@WebFilter("/*")
public class LoginFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        String loginUser = null;

        // 1. 获取所有 Cookie
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("auto_user".equals(c.getName())) {
                    try {
                        // 2. 核心点：读取时进行 URL 解码，防止中文乱码
                        // 这里用的编码必须和 LoginServlet 里的 URLEncoder.encode 一致
                        loginUser = URLDecoder.decode(c.getValue(), "UTF-8");
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        }

        // 3. 将解析出的用户名（不论是英文还是中文）存入 request 作用域
        req.setAttribute("loginUser", loginUser);

        // 4. 继续执行后续逻辑
        chain.doFilter(request, response);
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void destroy() {}
}
