<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 🌟 新增：引入符合 Tomcat 11 (Jakarta EE 11) 规范的 JSTL 3.0 核心标签库 --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<div style="background-color: #2c3e50; color: white; padding: 20px; position: relative; font-family: 'Microsoft YaHei', sans-serif;">

    <div style="position: absolute; right: 20px; top: 20px; font-size: 14px; display: flex; align-items: center; gap: 12px;">

        <%-- 🌟 表达式 1 与 2 联动：使用 applicationScope 隐式对象与 EL 自动处理机制，健壮读取在线活跃人数，避免 null 报错 --%>
        <span style="background: rgba(241, 196, 15, 0.15); color: #f1c40f; padding: 3px 10px; border-radius: 12px; border: 1px solid rgba(241, 196, 15, 0.3); font-size: 12px; font-weight: bold; display: inline-flex; align-items: center; gap: 4px;">
            💡 今日活跃浏览: ${empty applicationScope.activeUsers ? 1 : applicationScope.activeUsers} 人
        </span>
        <span style="opacity: 0.3; color: white;">|</span>

        <%-- 🌟 标签 1：使用 <c:choose> 作为条件控制总父容器，彻底替代原有 <% if(...) { %> 脚本 --%>
        <c:choose>
            <%-- 🌟 标签 2 与 表达式 3：当满足用户已登录条件时，通过 EL 表达式 ${loginUser} 渲染出欢迎信息 --%>
            <c:when test="${not empty loginUser}">
                <span>欢迎您，<strong style="color: #f1c40f;">${loginUser}</strong></span>
                <span style="margin: 0 10px; opacity: 0.5;">|</span>
                <a href="logout.jsp" style="color: #ecf0f1; text-decoration: none; transition: color 0.3s;" onmouseover="this.style.color='#f1c40f'" onmouseout="this.style.color='#ecf0f1'">退出登录</a>
            </c:when>
            <%-- 🌟 标签 3：相当于原有 <% } else { %> 逻辑，当用户未登录时，显示精致的登录引导按钮 --%>
            <c:otherwise>
                <a href="login.jsp" style="color: white; text-decoration: none; border: 1px solid white; padding: 5px 12px; border-radius: 4px; transition: all 0.3s ease; background: transparent;" onmouseover="this.style.background='white'; this.style.color='#2c3e50';" onmouseout="this.style.background='transparent'; this.style.color='white';">立即登录</a>
            </c:otherwise>
        </c:choose>

        <span style="opacity: 0.5;">|</span>
        <%-- 🌟 表达式 4：精准保留 pageContext 动态上下文环境路径，并融入悬停微缩放动画效果 --%>
        <a href="${pageContext.request.contextPath}/explore.html" target="_blank"
           style="color: #38bdf8; text-decoration: none; font-weight: bold; background: rgba(56, 189, 248, 0.1); padding: 4px 12px; border-radius: 15px; border: 1px solid rgba(56, 189, 248, 0.3); transition: all 0.3s ease;"
           onmouseover="this.style.background='rgba(56, 189, 248, 0.25)'; this.style.transform='scale(1.05)';"
           onmouseout="this.style.background='rgba(56, 189, 248, 0.1)'; this.style.transform='scale(1)';">
            🎁 专属图书盲盒
        </a>
    </div>

    <div style="text-align: center;">
        <h1 style="margin: 0; letter-spacing: 2px;">博库网上书店 - 管理系统</h1>
        <p style="margin: 10px 0 0 0; opacity: 0.8; font-weight: lighter;">让阅读成为一种生活方式</p>
    </div>
</div>