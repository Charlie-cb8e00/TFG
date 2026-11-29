package com.geobus.push;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/push")
@CrossOrigin(origins = "*")
public class PushController {

    private final PushSubscriptionRepository repository;
    private final PushService pushService;

    public PushController(
            PushSubscriptionRepository repository,
            PushService pushService) {
        this.repository = repository;
        this.pushService = pushService;
    }

    @GetMapping("/public-key")
    public Map<String, String> getPublicKey() {
        return Map.of("publicKey", pushService.getVapidPublicKey());
    }

    @PostMapping("/subscriptions")
    public ResponseEntity<Void> saveSubscription(
            @Valid @RequestBody PushSubscriptionRequest request) {
        if (request.p256dh() == null || request.auth() == null) {
            return ResponseEntity.badRequest().build();
        }

        repository.findByEndpoint(request.endpoint()).ifPresentOrElse(
                subscription -> {
                },
                () -> repository.save(new PushSubscriptionEntity(
                        request.endpoint(),
                        request.p256dh(),
                        request.auth())));
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }

    @DeleteMapping("/subscriptions")
    @Transactional
    public ResponseEntity<Void> deleteSubscription(
            @RequestBody Map<String, String> body) {
        repository.deleteByEndpoint(body.get("endpoint"));
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/test")
    public ResponseEntity<?> sendTest() {
        try {
            pushService.sendToAll(
                    "{\"title\":\"GeoBus\",\"body\":\"Las notificaciones push están activas\",\"tag\":\"geobus-test\"}");
            return ResponseEntity.ok(Map.of("sent", true));
        } catch (IllegalStateException exception) {
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE)
                    .body(Map.of("sent", false, "error", exception.getMessage()));
        }
    }
}
