package com.geobus.push;

import java.util.Map;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record PushSubscriptionRequest(
        @NotBlank String endpoint,
        @NotNull Map<String, String> keys,
        String expirationTime) {

    public String p256dh() {
        return keys.get("p256dh");
    }

    public String auth() {
        return keys.get("auth");
    }
}
