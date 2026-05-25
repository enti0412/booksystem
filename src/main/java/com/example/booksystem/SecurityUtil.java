package com.example.booksystem;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * 对应第09章Web安全性入门提倡的安全规约
 * 提供标准的单向哈希加密算法（MD5），用于密码加密与自动登录数字签名防伪
 */
public class SecurityUtil {

    // 服务器独享的专属混淆密钥，黑客无法获取，用于为自动登录Cookie生成安全数字签名
    public static final String COOKIE_SALT = "#BokuBookStoreSecureSalt2026#";

    public static String md5(String text) {
        if (text == null) {
            return null;
        }
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] bytes = md.digest(text.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                String hex = Integer.toHexString(b & 0xff);
                if (hex.length() == 1) {
                    sb.append("0");
                }
                sb.append(hex);
            }
            return sb.toString(); // 返回32位小写十六进制密文
        } catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
            return text;
        }
    }
}