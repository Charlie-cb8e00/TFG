package com.geobus.push;

import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import nl.martijndwars.webpush.Notification;
import nl.martijndwars.webpush.Subscription;

@Service
public class PushService {

    private final PushSubscriptionRepository repository;
    private final String vapidPublicKey;
    private final String vapidPrivateKey;
    private final String vapidSubject;

    public PushService(
            PushSubscriptionRepository repository,
            @Value("${geobus.push.vapid-public-key}") String vapidPublicKey,
            @Value("${geobus.push.vapid-private-key}") String vapidPrivateKey,
            @Value("${geobus.push.vapid-subject}") String vapidSubject) {
        this.repository = repository;
        this.vapidPublicKey = vapidPublicKey;
        this.vapidPrivateKey = vapidPrivateKey;
        this.vapidSubject = vapidSubject;
    }

    public String getVapidPublicKey() {
        return vapidPublicKey;
    }

    public boolean hasVapidKeys() {
        return vapidPublicKey != null && !vapidPublicKey.isBlank()
                && vapidPrivateKey != null && !vapidPrivateKey.isBlank();
    }

    public void sendToAll(String payload) {
        if (!hasVapidKeys()) {
            throw new IllegalStateException("Las claves VAPID no están configuradas.");
        }

        nl.martijndwars.webpush.PushService pushService;
        try {
            pushService = new nl.martijndwars.webpush.PushService(
                    vapidPublicKey,
                    vapidPrivateKey);
        } catch (Exception exception) {
            throw new IllegalStateException(
                    "Las claves VAPID no son válidas.",
                    exception);
        }
        pushService.setSubject(vapidSubject);

        List<PushSubscriptionEntity> subscriptions = repository.findAll();
        for (PushSubscriptionEntity subscription : subscriptions) {
            try {
                Subscription pushSubscription = new Subscription(
                        subscription.getEndpoint(),
                        new Subscription.Keys(
                                subscription.getP256dh(),
                                subscription.getAuth()));
                pushService.send(new Notification(pushSubscription, payload));
            } catch (Exception exception) {
                if (exception.getMessage() != null
                        && exception.getMessage().contains("410")) {
                    repository.deleteByEndpoint(subscription.getEndpoint());
                }
            }
        }
    }
}
