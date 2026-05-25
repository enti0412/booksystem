<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 完美适配 Tomcat 11 & Jakarta EE 10 的 JSTL 标签库声明 --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%-- 1. 动态获取服务器当前时间对象，安全存入 page 域 --%>
<jsp:useBean id="now" class="java.util.Date" scope="page" />

<%-- 2. 升级为深色质感页脚，与主页整体的高级灰、金黄色无缝统一 --%>
<div style="background-color: #2c3e50; color: #ffffff; text-align: center; padding: 20px 10px; margin-top: 30px; box-shadow: inset 0 4px 12px rgba(0,0,0,0.1); border-top: 3px solid #f1c40f;">
    <p style="margin: 0 0 8px 0; font-size: 14px; letter-spacing: 0.5px;">
        &copy; <fmt:formatDate value="${now}" pattern="yyyy" /> 博库书店 版权所有
    </p>

    <%-- 3. 利用 JSTL fn:length 标签动态统计首页当前展示的精选图书数量，增加交互感 --%>
    <c:if test="${not empty books}">
        <p style="margin: 0; font-size: 12px; color: #bdc3c7; font-style: italic;">
            已为您上架 <span style="color: #f1c40f; font-weight: bold;">${fn:length(books)}</span> 本精选好书，祝您阅读愉快！
        </p>
    </c:if>
</div>