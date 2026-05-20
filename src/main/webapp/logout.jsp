<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 1. 获取浏览器传过来的所有 Cookie
    Cookie[] cookies = request.getCookies();

    if (cookies != null) {
        for (Cookie c : cookies) {
            // 2. 找到我们要销毁的那个用户名 Cookie
            if ("auto_user".equals(c.getName())) {
                // 3. 关键：创建一个新的同名 Cookie，寿命设为 0
                Cookie killCookie = new Cookie("auto_user", "");
                killCookie.setMaxAge(0);
                killCookie.setPath("/"); // 必须和 LoginServlet 里的路径一致

                // 4. 发送给浏览器，浏览器看到 MaxAge 为 0 就会立刻删掉它
                response.addCookie(killCookie);
            }
        }
    }

    // 🌟 核心新增：强力清除服务器 Session 内存中的所有状态（包括 loginUser、userRole 等）
    // 这样重新进官网或任何页面时，服务器都会彻底清空你的身份
    session.invalidate();

    // 🌟 优化过渡体验：退出登录后，直接将用户重定向送回“书店官网大厅”控制器
    // 此时官网就会完美、干净地显示为 [游客模式] 了！
    response.sendRedirect("HomeServlet");
%>