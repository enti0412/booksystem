package com.example.booksystem;

import jakarta.servlet.ServletContext;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

public class OnlineUserListener implements HttpSessionListener {

    private static final String ACTIVE_USERS = "activeUsers";
    // 🌟 全局唯一去重哈希表：用 Session 的 ID 做 Key，确保同一个会话无论触发多少次，在总人数中只算 1 个
    private static final ConcurrentHashMap<String, Boolean> activeSessionMap = new ConcurrentHashMap<>();

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        HttpSession session = se.getSession();
        ServletContext context = session.getServletContext();

        // 🌟 防重核心：如果这个会话 ID 已经在表里了，直接跳过不计数
        if (activeSessionMap.containsKey(session.getId())) {
            return;
        }

        // 放入去重表
        activeSessionMap.put(session.getId(), true);

        // 从上下文获取或初始化计数器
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

        // 动态计算去重后的真实数量
        int currentCount = activeSessionMap.size();
        count.set(currentCount);

        System.out.println("[在线人数监控] 精准识别新访问。会话ID: " + session.getId() + " | 去重后在线人数：" + currentCount + "人");
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        HttpSession session = se.getSession();
        ServletContext context = session.getServletContext();

        // 从去重表中移除
        activeSessionMap.remove(session.getId());

        AtomicInteger count = (AtomicInteger) context.getAttribute(ACTIVE_USERS);
        if (count != null) {
            int currentCount = activeSessionMap.size();
            count.set(currentCount);
            System.out.println("[在线人数监控] 某一访问离线。会话ID: " + session.getId() + " | 去重后剩余人数：" + currentCount + "人");
        }
    }
}