package com.example.booksystem;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLDecoder;

/**
 * 登录状态与自动登录恢复过滤器
 * 负责从 Cookie 中恢复登录状态。如果 Session 丢失或用户名被修改，在签名安全校验通过后，自动查库补全用户的 username 和 role 到 Session 中。
 */
@WebFilter(filterName = "02_LoginFilter", urlPatterns = "/*")
public class LoginFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpSession session = req.getSession();
        String clientUser = null;
        String clientSign = null;

        // 1. 获取所有 Cookie 并分别解析出用户名和数字签名令牌
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("auto_user".equals(c.getName())) {
                    try {
                        // 读取时进行 URL 解码，保持与 LoginServlet 编码一致
                        clientUser = URLDecoder.decode(c.getValue(), "UTF-8");
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                } else if ("auto_sign".equals(c.getName())) {
                    clientSign = c.getValue(); // 提取浏览器传回的防伪签名
                }
            }
        }

        // 🌟 核心防篡改令牌安全校验：
        // 只有当客户端传过来的用户名和签名都不为空，且服务端重算 MD5(clientUser + SALT) 与传上来的 clientSign 完全匹配，才能证明 Cookie 未被篡改。
        boolean isTokenValid = false;
        if (clientUser != null && clientSign != null) {
            String serverExpectedSign = SecurityUtil.md5(clientUser + SecurityUtil.COOKIE_SALT);
            if (serverExpectedSign.equals(clientSign)) {
                isTokenValid = true; // 令牌签名比对一致，身份确属合法！
            } else {
                System.err.println("[安全性预警] 检测到非法的自动登录Cookie篡改企图！非法冒充用户名: " + clientUser);
            }
        }

        // 2. 只有在签名令牌完全合法的状态下，才允许承认该Cookie身份
        String loginUser = isTokenValid ? clientUser : null;

        // 核心闭环与实时同步改进：
        // 条件一：Cookie 存在有效用户名，但当前的 Session 却为空（如浏览器关闭后重新打开）
        // 条件二：🌟【新增同步逻辑】Cookie 里的最新用户名与当前 Session 缓存的用户名不一致（说明用户刚修改了用户名）
        boolean isSessionEmpty = (session.getAttribute("loginUser") == null);
        boolean isUsernameChanged = (loginUser != null && !isSessionEmpty && !loginUser.equals(session.getAttribute("loginUser")));

        if (loginUser != null && (isSessionEmpty || isUsernameChanged)) {
            try {
                // 调用现有的 UserDAO 查库，实时补全/刷新 Session 状态，防伪造、防权限丢失
                UserDAO userDAO = new UserDAO();
                User userEntity = userDAO.getUserByUsername(loginUser);
                if (userEntity != null) {
                    // 同步补写或更新回 Session，确保后续的 AdminAuthFilter 以及页面能够秒速读取到最新的正确状态
                    session.setAttribute("loginUser", userEntity.getUsername());
                    session.setAttribute("userRole", userEntity.getRole());
                    System.out.println("[自动登录安全链] 已成功为持有合法令牌的用户 " + loginUser + " 同步角色状态: " + userEntity.getRole());
                }
            } catch (Exception e) {
                System.err.println("[自动登录安全链] 同步用户状态失败: " + e.getMessage());
                e.printStackTrace();
            }
        }

        // 3. 保持你原本的逻辑：将解析出的用户名存入 request 作用域（兼容前端 ${loginUser} 展示）
        // 如果 Session 里有值，优先从 Session 获取，否则用 Cookie 解析出来的值
        String finalUser = (session.getAttribute("loginUser") != null) ?
                (String) session.getAttribute("loginUser") : loginUser;
        req.setAttribute("loginUser", finalUser);

        // 4. 继续执行后续逻辑（流向权限过滤器或页面）
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
