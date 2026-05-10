<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 1. 获取从父页面 (index.jsp 或 category.jsp) 传进来的 username 参数
    String username = request.getParameter("username");

    // 2. 逻辑兜底：如果没传参数，或者传的是 null 字符串，统一显示为“访客”
    if(username == null || "null".equals(username)){
        username = "访客";
    }
%>

<div style="border: 1px dashed #e67e22; padding: 10px; background-color: #fff5e6; margin-bottom: 15px; border-radius: 4px;">
    <strong>系统公告：</strong>
    欢迎 <span style="color: #e67e22; font-weight: bold;"><%= username %></span> 光临，本站图书限时优惠中！
</div>