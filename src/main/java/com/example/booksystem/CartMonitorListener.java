package com.example.booksystem;

import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpSessionAttributeListener;
import jakarta.servlet.http.HttpSessionBindingEvent;


public class CartMonitorListener implements HttpSessionAttributeListener {

    @Override
    public void attributeAdded(HttpSessionBindingEvent event) {
        // 当有新属性加入到 Session 时触发
        String attrName = event.getName();
        Object attrValue = event.getValue();

        // 捕获购物车或用户登录行为
        if ("loginUser".equals(attrName)) {
            System.out.println("[购物车监控/用户日志] 检测到新用户上线登录，用户名：" + attrValue);
        } else if ("cart".equals(attrName) || attrName.toLowerCase().contains("cart")) {
            System.out.println("[购物车监控] 用户向购物车中初始化添加了商品/更新了购物车状态。属性名：" + attrName);
        }
    }

    @Override
    public void attributeRemoved(HttpSessionBindingEvent event) {
        String attrName = event.getName();
        if ("loginUser".equals(attrName)) {
            System.out.println("[购物车监控/用户日志] 用户注销登出或会话结束，清空用户名：" + event.getValue());
        } else if ("cart".equals(attrName) || attrName.toLowerCase().contains("cart")) {
            System.out.println("[购物车监控] 购物车相关属性被移出或清空！属性名：" + attrName);
        }
    }

    @Override
    public void attributeReplaced(HttpSessionBindingEvent event) {
        // 当同一个属性被覆盖时触发（用户连续重复添加同一本书时通常操作此属性）
        String attrName = event.getName();
        if ("cart".equals(attrName) || attrName.toLowerCase().contains("cart")) {
            System.out.println("[购物车监控] 检测到购物车内容发生变动（添加/修改数量）。旧值已更新，新值已生效。");
        }
    }
}
