<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%--
    注意：这里不要写 String loginUser = ...
    因为它会直接使用 index.jsp 中已经定义好的 loginUser 变量
--%>
<div style="background-color: #2c3e50; color: white; padding: 20px; position: relative; font-family: 'Microsoft YaHei', sans-serif;">

    <div style="position: absolute; right: 20px; top: 20px; font-size: 14px;">
        <%
            // 这里的 loginUser 是从 index.jsp 传过来的
            if (loginUser != null) {
        %>
        <span>欢迎您，<strong style="color: #f1c40f;"><%= loginUser %></strong></span>
        <span style="margin: 0 10px;">|</span>
        <a href="logout.jsp" style="color: #ecf0f1; text-decoration: none;">退出登录</a>
        <% } else { %>
        <a href="login.jsp" style="color: white; text-decoration: none; border: 1px solid white; padding: 5px 12px; border-radius: 4px;">立即登录</a>
        <% } %>
    </div>

    <div style="text-align: center;">
        <h1 style="margin: 0; letter-spacing: 2px;">博库网上书店 - 管理系统</h1>
        <p style="margin: 10px 0 0 0; opacity: 0.8; font-weight: lighter;">让阅读成为一种生活方式</p>
    </div>
</div>