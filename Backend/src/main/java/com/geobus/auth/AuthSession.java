package com.geobus.auth;

import java.util.Optional;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public final class AuthSession {

    private static final String USER_ID_ATTRIBUTE = "geobus.userId";

    private AuthSession() {
    }

    public static Optional<Long> userId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute(USER_ID_ATTRIBUTE) instanceof Long userId)) {
            return Optional.empty();
        }
        return Optional.of(userId);
    }

    public static void setUserId(HttpSession session, Long userId) {
        session.setAttribute(USER_ID_ATTRIBUTE, userId);
    }
}
