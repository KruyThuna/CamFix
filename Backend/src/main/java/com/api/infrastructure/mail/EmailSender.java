package com.api.infrastructure.mail;

/** Sends an email (plain-text or HTML). */
public interface EmailSender {

    /**
     * @param to      recipient address
     * @param subject subject line
     * @param body    plain-text body
     * @throws RuntimeException if the mail server rejects the send
     */
    void send(String to, String subject, String body);

    /**
     * Sends an HTML email with an optional plain-text fallback.
     */
    default void sendHtml(String to, String subject, String htmlBody, String textFallback) {
        send(to, subject, textFallback != null ? textFallback : htmlBody);
    }
}
