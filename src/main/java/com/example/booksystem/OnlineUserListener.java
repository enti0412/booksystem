package com.example.booksystem;

import jakarta.servlet.ServletContext;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;
import java.util.concurrent.atomic.AtomicInteger;


public class OnlineUserListener implements HttpSessionListener {

    // 使用线程安全的 AtomicInteger 确保在高并发下计数准确
    private static final String ACTIVE_USERS = "activeUsers";

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        ServletContext context = se.getSession().getServletContext();
        AtomicInteger count = (AtomicInteger) context.getAttribute(ACTIVE_USERS);

        if (count == null) {
            synchronized (OnlineUserListener.class) {
                count = (AtomicInteger) context.getAttribute(ACTIVE_USERS);
                if (count == null) {
                    count = new AtomicInteger(0);
                    context.setAttribute(ACTIVE_USERS, count);
                }
            }
        }

        int currentCount = count.incrementAndGet();
        System.out.println("[在线人数监控] 新增一个Session会话，当前总在线人数：" + currentCount + "人");
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        ServletContext context = se.getSession().getServletContext();
        AtomicInteger count = (AtomicInteger) context.getAttribute(ACTIVE_USERS);

        if (count != null) {
            int currentCount = count.decrementAndGet();
            if (currentCount < 0) {
                count.set(0);
                currentCount = 0;
            }
            System.out.println("[在线人数监控] 一个Session会话超时销毁，当前总在线人数：" + currentCount + "人");
        }
    }
}