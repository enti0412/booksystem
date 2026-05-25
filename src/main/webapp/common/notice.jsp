<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 完美适配 Tomcat 11 & Jakarta EE 10 的 JSTL 核心标签库声明 --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<div style="border: 1px dashed #e67e22; padding: 10px; background-color: #fff5e6; margin-bottom: 15px; border-radius: 4px;">
    <strong>系统公告：</strong>
    欢迎
    <span style="color: #e67e22; font-weight: bold;">
        <%-- 1. 使用 JSTL 条件分支替代原本的 Java 脚本兜底逻辑 --%>
        <c:choose>
            <%-- 如果传入的参数为空，或者参数值恰好是字符串 "null" --%>
            <c:when test="${empty param.username || param.username eq 'null'}">
                访客
            </c:when>
            <%-- 否则，安全、直接地通过 EL 表达式展示用户名 --%>
            <c:otherwise>
                ${param.username}
            </c:otherwise>
        </c:choose>
    </span>
    光临，本站图书限时优惠中！
</div>