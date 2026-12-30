package com.example.score.web;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    /**
     * 退出登录只允许 POST，避免 GET 链接/图片/预取误触发退出。
     * 直接 GET 时返回 405，并通过 Allow 头声明允许的方法。
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setHeader("Allow", "POST");
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "退出登录仅支持 POST 请求");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        logout(request, response);
    }

    private void logout(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        // 清掉浏览器端的 JSESSIONID，避免旧 Cookie 被继续发送
        Cookie cookie = new Cookie("JSESSIONID", "");
        String cookiePath = request.getContextPath().isEmpty() ? "/" : request.getContextPath();
        cookie.setPath(cookiePath);
        cookie.setMaxAge(0);
        cookie.setHttpOnly(true);
        response.addCookie(cookie);
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.sendRedirect(request.getContextPath() + "/login?logout=1");
    }
}
