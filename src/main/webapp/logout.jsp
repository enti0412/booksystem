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

    // 5. 退出后，重定向回到首页看效果
    response.sendRedirect("index.jsp");
%>