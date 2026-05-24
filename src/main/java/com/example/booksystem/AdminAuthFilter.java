package com.example.booksystem;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 后台管理权限拦截过滤器
 * 专门拦截管理员专用的 JSP 页面和操作 Servlet，防止普通用户(customer)或游客通过修改 URL 越权访问
 */
@WebFilter(
        filterName = "03_AdminAuthFilter",
        urlPatterns = {
                "/admin.jsp",            // 管理员后台主页
                "/admin_dashboard.jsp",  // 你提及的后台仪表盘页
                "/AddBookServlet",       // 添加图书接口
                "/DeleteBookServlet",    // 删除图书接口（根据你的项目命名规则推导）
                "/UpdateBookServlet"     // 修改图书接口（根据你的项目命名规则推导）
        }
)
public class AdminAuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession();

        // 1. 从 Session 中获取被前置过滤器注入的角色和用户名
        String role = (String) session.getAttribute("userRole");
        String username = (String) session.getAttribute("loginUser");

        // 2. 权限校验安全断言：如果未登录，或者登录了但角色不是 admin，则拦截
        if (username == null || role == null || !"admin".equalsIgnoreCase(role)) {
            System.err.println("[安全拦截警告] 用户 " + username + " 越权尝试访问管理员资源: " + req.getRequestURI() + "，已被系统强制拦截！");

            // 优雅美观的提示：重定向到登录页面，或弹窗提示后跳转
            // 此处直接重定向回首页或登录页，并附带错误编码（你可以结合前端美化提示）
            res.sendRedirect(req.getContextPath() + "/login.jsp?error=unauthorized");
            return; // 极其重要：拦截后必须 return，不能再调用 chain.doFilter
        }

        // 3. 校验通过，说明是货真价实的 admin 管理员，放行
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}