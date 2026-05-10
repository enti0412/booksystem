<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // --- 核心优化：直接从 Filter 处获取用户名 ---
    String loginUser = (String)request.getAttribute("loginUser");

    // 获取 URL 传过来的分类参数
    String type = request.getParameter("type");
    // 如果 URL 没传 user，我们就用 loginUser 作为兜底
    String user = request.getParameter("user");
    if(user == null || "null".equals(user)) {
        user = (loginUser != null) ? loginUser : "游客";
    }
%>
<html>
<head>
    <title>分类页面</title>
</head>
<body>
<%-- 静态包含 header --%>
<%@ include file="common/header.jsp" %>
<div style="padding: 20px;">
    <h2>分类浏览</h2>
    <p>当前登录状态：<strong><%= (loginUser != null ? loginUser : "未登录") %></strong></p >
    <p>正在查看：<%= user %> 的个性化推荐</p >
    <%
        // 根据分类类型显示不同的标题
        if("tech".equals(type)){
    %>
    <h3>📚 计算机/编程类图书</h3>
    <%
    } else if("manage".equals(type)){
    %>
    <h3>📈 管理/经管类图书</h3>
    <%
    } else if("lit".equals(type)){
    %>
    <h3>📖 文学/小说类图书</h3>
    <%
    } else {
    %>
    <h3>❓ 未知分类</h3>
    <%
        }
    %>
    <hr>
    <%-- ⭐ 动态包含，将识别出的用户传给 notice.jsp --%>
    <jsp:include page="common/notice.jsp">
        <jsp:param name="username" value="<%= user %>" />
    </jsp:include>
</div>
<%-- 静态包含 footer --%>
<%@ include file="common/footer.jsp" %>
</body>
</html>