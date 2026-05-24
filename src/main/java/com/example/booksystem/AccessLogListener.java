package com.example.booksystem;

import jakarta.servlet.ServletRequestEvent;
import jakarta.servlet.ServletRequestListener;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpServletRequest;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;


public class AccessLogListener implements ServletRequestListener {

    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS");

    @Override
    public void requestInitialized(ServletRequestEvent sre) {
        HttpServletRequest request = (HttpServletRequest) sre.getServletRequest();

        // 记录高精度的开始时间戳，并临时存入当前的请求域中（绝对线程安全、无负面影响）
        long startTime = System.currentTimeMillis();
        request.setAttribute("req_start_time", startTime);
    }

    @Override
    public void requestDestroyed(ServletRequestEvent sre) {
        HttpServletRequest request = (HttpServletRequest) sre.getServletRequest();

        // 从请求域中取出开始时间
        Long startTime = (Long) request.getAttribute("req_start_time");
        if (startTime != null) {
            long endTime = System.currentTimeMillis();
            long costTime = endTime - startTime; // 计算处理耗时（毫秒）

            // 获取请求的页面路径和请求用户的标识（如果有）
            String requestURI = request.getRequestURI();
            String method = request.getMethod();
            Object loginUser = request.getAttribute("loginUser");
            String userTag = (loginUser != null) ? loginUser.toString() : "游客/未登录";

            String timeStr = LocalDateTime.now().format(FORMATTER);

            // 排除对静态资源（图片、css）的干扰，专注于页面和Servlet接口的日志审计
            if (!requestURI.contains("/images/") && !requestURI.contains("/css/") && !requestURI.contains("/js/")) {
                System.out.printf("[访问日志审计] 时间:%s | 用户:%s | 动作:%s | 页面路径:%s | 处理耗时:%d 毫秒\n",
                        timeStr, userTag, method, requestURI, costTime);
            }
        }
    }
}