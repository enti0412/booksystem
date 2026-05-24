<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%--

注意：这里不要写 String loginUser = ...

因为它会直接使用 index.jsp 中已经定义好的 loginUser 变量

--%>

<div style="background-color: #2c3e50; color: white; padding: 20px; position: relative; font-family: 'Microsoft YaHei', sans-serif;">



    <div style="position: absolute; right: 20px; top: 20px; font-size: 14px; display: flex; align-items: center; gap: 12px;">

        <%-- 🌟 新增：在线人数统计美化标签，与系统整体深蓝金黄风格高度统一 --%>

        <%

            java.util.concurrent.atomic.AtomicInteger onlineCount = (java.util.concurrent.atomic.AtomicInteger) application.getAttribute("activeUsers");

            int countNum = (onlineCount != null) ? onlineCount.get() : 1; // 默认低保为1人

        %>

        <span style="background: rgba(241, 196, 15, 0.15); color: #f1c40f; padding: 3px 10px; border-radius: 12px; border: 1px solid rgba(241, 196, 15, 0.3); font-size: 12px; font-weight: bold; display: inline-flex; align-items: center; gap: 4px;">

💡 今日活跃浏览: <%= countNum %> 人

</span>

        <span style="opacity: 0.3; color: white;">|</span>



        <% // 这里的 loginUser 是从 index.jsp 传过来的

            if (loginUser != null) { %>

        <span>欢迎您，<strong style="color: #f1c40f;"><%= loginUser %></strong></span>

        <span style="margin: 0 10px; opacity: 0.5;">|</span>

        <a href="logout.jsp" style="color: #ecf0f1; text-decoration: none;">退出登录</a>

        <% } else { %>

        <a href="login.jsp" style="color: white; text-decoration: none; border: 1px solid white; padding: 5px 12px; border-radius: 4px;">立即登录</a>

        <% } %>



        <span style="opacity: 0.5;">|</span>

        <%-- 🌟 精准挂载全新的 explore.html 盲盒页面，target="_blank" 在新标签页优雅打开 --%>

        <a href="${pageContext.request.contextPath}/explore.html" target="_blank" style="color: #38bdf8; text-decoration: none; font-weight: bold; background: rgba(56, 189, 248, 0.1); padding: 4px 12px; border-radius: 15px; border: 1px solid rgba(56, 189, 248, 0.3);">🎁 专属图书盲盒</a>

    </div>



    <div style="text-align: center;">

        <h1 style="margin: 0; letter-spacing: 2px;">博库网上书店 - 管理系统</h1>

        <p style="margin: 10px 0 0 0; opacity: 0.8; font-weight: lighter;">让阅读成为一种生活方式</p>

    </div>

</div>