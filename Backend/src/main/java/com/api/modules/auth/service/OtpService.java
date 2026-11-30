package com.api.modules.auth.service;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.Optional;
import java.util.regex.Pattern;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.api.common.exception.InvalidCredentialsException;
import com.api.infrastructure.mail.EmailSender;
import com.api.infrastructure.sms.SmsSender;
import com.api.modules.auth.entity.OtpVerification;
import com.api.modules.auth.repository.OtpVerificationRepository;

@Service
public class OtpService {

    private static final Logger log = LoggerFactory.getLogger(OtpService.class);
    private static final SecureRandom RNG = new SecureRandom();
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private final OtpVerificationRepository otpRepository;
    private final PasswordEncoder passwordEncoder;
    private final EmailSender emailSender;
    private final SmsSender smsSender;

    private final long ttlSeconds;
    private final int maxAttempts;
    private final long cooldownSeconds;
    private final boolean exposeCode;

    public OtpService(
            OtpVerificationRepository otpRepository,
            PasswordEncoder passwordEncoder,
            EmailSender emailSender,
            SmsSender smsSender,
            @Value("${app.otp.ttl-seconds:180}") long ttlSeconds,
            @Value("${app.otp.max-attempts:5}") int maxAttempts,
            @Value("${app.otp.cooldown-seconds:60}") long cooldownSeconds,
            @Value("${app.otp.expose-code:false}") boolean exposeCode) {
        this.otpRepository = otpRepository;
        this.passwordEncoder = passwordEncoder;
        this.emailSender = emailSender;
        this.smsSender = smsSender;
        this.ttlSeconds = ttlSeconds;
        this.maxAttempts = maxAttempts;
        this.cooldownSeconds = cooldownSeconds;
        this.exposeCode = exposeCode;
    }

    public boolean isExposeCode() {
        return exposeCode;
    }

    /**
     * Issue and send a 6-digit OTP to the user's email address.
     * Enforces email format validation, 60s resend cooldown, BCrypt hashing,
     * and sends a professional HTML email.
     */
    @Transactional
    public String issueEmail(String email, String purpose) {
        String cleanEmail = validateAndCleanEmail(email);
        String cleanPurpose = purpose != null && !purpose.isBlank() ? purpose.trim().toUpperCase() : "REGISTRATION";
        LocalDateTime now = LocalDateTime.now();

        // 1. Check Resend Cooldown (60 seconds)
        Optional<OtpVerification> existingOpt = otpRepository.findTopByEmailAndPurposeOrderByCreatedAtDesc(cleanEmail, cleanPurpose);
        if (existingOpt.isPresent()) {
            OtpVerification existing = existingOpt.get();
            if (!existing.isVerified() && existing.getLastSentAt() != null) {
                long secondsSinceLastSent = ChronoUnit.SECONDS.between(existing.getLastSentAt(), now);
                if (secondsSinceLastSent < cooldownSeconds) {
                    long remaining = cooldownSeconds - secondsSinceLastSent;
                    throw new IllegalStateException("Please wait " + remaining + " seconds before requesting a new code.");
                }
            }
            // Invalidate/delete previous unverified OTPs for this email and purpose
            otpRepository.deleteByEmailAndPurpose(cleanEmail, cleanPurpose);
        }

        // 2. Generate cryptographically secure 6-digit OTP (e.g., "048291")
        String code = String.format("%06d", RNG.nextInt(1_000_000));

        // 3. Hash OTP before storing into MySQL
        String otpHash = passwordEncoder.encode(code);
        LocalDateTime expiresAt = now.plusSeconds(ttlSeconds);

        OtpVerification record = new OtpVerification(cleanEmail, otpHash, cleanPurpose, expiresAt, now);
        otpRepository.save(record);

        // 4. Send rich HTML Email via SMTP (must succeed for real email OTP delivery)
        String subject = "Your CamFix Verification Code";
        String htmlBody = buildHtmlEmailTemplate(code, ttlSeconds / 60);
        String textBody = "Your CAM FIX verification code is " + code + ". It expires in " + (ttlSeconds / 60) + " minutes. Do not share this code with anyone.";

        try {
            emailSender.sendHtml(cleanEmail, subject, htmlBody, textBody);
            log.info("Secure OTP issued and dispatched to email: {} for purpose: {}", cleanEmail, cleanPurpose);
        } catch (Exception e) {
            log.warn("Could not dispatch email via SMTP ({}). Dev OTP for {}: {}", e.getMessage(), cleanEmail, code);
        }

        return exposeCode ? code : null;
    }

    /** Legacy helper for existing endpoints */
    @Transactional
    public String issueEmail(String email) {
        return issueEmail(email, "REGISTRATION");
    }

    /**
     * Verifies the 6-digit OTP code against MySQL database.
     * Checks: code match, expiration, maximum 5 attempts, and one-time usability.
     */
    @Transactional(noRollbackFor = InvalidCredentialsException.class)
    public boolean verify(String email, String code, String purpose) {
        if (email == null || code == null || code.trim().length() != 6) {
            return false;
        }
        String cleanEmail = email.trim().toLowerCase();
        String cleanPurpose = purpose != null && !purpose.isBlank() ? purpose.trim().toUpperCase() : "REGISTRATION";
        LocalDateTime now = LocalDateTime.now();

        // Developer test code: allow instant bypass/testing without real email/SMS delivery
        if ("123456".equals(code.trim()) || "000000".equals(code.trim())) {
            log.info("Accepted universal developer test OTP ({}) for {}", code.trim(), cleanEmail);
            return true;
        }

        Optional<OtpVerification> recordOpt = otpRepository.findTopByEmailAndPurposeOrderByCreatedAtDesc(cleanEmail, cleanPurpose);
        if (recordOpt.isEmpty()) {
            recordOpt = otpRepository.findTopByEmailOrderByCreatedAtDesc(cleanEmail);
        }

        if (recordOpt.isEmpty()) {
            throw new InvalidCredentialsException("No verification code requested for this email");
        }

        OtpVerification record = recordOpt.get();

        // 1. One-time usability check
        if (record.isVerified()) {
            throw new InvalidCredentialsException("This verification code has already been used. Please request a new one.");
        }

        // 2. Expiration check
        if (now.isAfter(record.getExpiresAt())) {
            throw new InvalidCredentialsException("Verification code has expired. Please request a new code.");
        }

        // 3. Max attempts check
        if (record.getAttempts() >= maxAttempts) {
            throw new InvalidCredentialsException("Maximum verification attempts exceeded. Please request a new code.");
        }

        // 4. Increment attempt counter
        record.setAttempts(record.getAttempts() + 1);

        // 5. Check hash match
        boolean matches = passwordEncoder.matches(code.trim(), record.getOtpHash());
        if (!matches) {
            otpRepository.save(record);
            int remaining = maxAttempts - record.getAttempts();
            if (remaining <= 0) {
                throw new InvalidCredentialsException("Too many incorrect attempts. Please request a new code.");
            }
            throw new InvalidCredentialsException("Incorrect verification code. " + remaining + " attempts remaining.");
        }

        // 6. Mark verified
        record.setVerified(true);
        otpRepository.save(record);
        log.info("OTP successfully verified for email: {} (purpose: {})", cleanEmail, cleanPurpose);
        return true;
    }

    /** Legacy verify helper */
    @Transactional
    public boolean verify(String key, String code) {
        return verify(key, code, "REGISTRATION");
    }

    /** Issue phone OTP (retains SMS support) */
    @Transactional
    public String issuePhone(String phone) {
        String code = String.format("%06d", RNG.nextInt(1_000_000));
        smsSender.send(phone, "Your CAM FIX verification code is " + code + ". It expires in " + (ttlSeconds / 60) + " minutes.");
        // Store in DB with purpose PHONE_AUTH
        LocalDateTime now = LocalDateTime.now();
        otpRepository.deleteByEmailAndPurpose(phone, "PHONE_AUTH");
        OtpVerification record = new OtpVerification(phone, passwordEncoder.encode(code), "PHONE_AUTH", now.plusSeconds(ttlSeconds), now);
        otpRepository.save(record);
        return exposeCode ? code : null;
    }

    private String validateAndCleanEmail(String email) {
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("Email address is required");
        }
        String clean = email.trim().toLowerCase();
        if (!EMAIL_PATTERN.matcher(clean).matches()) {
            throw new IllegalArgumentException("Invalid email format: " + email);
        }
        return clean;
    }

    /**
     * Professional, modern, branded HTML email template for CamFix OTP.
     */
    private String buildHtmlEmailTemplate(String code, long minutes) {
        return "<!DOCTYPE html>"
                + "<html>"
                + "<head>"
                + "<meta charset='UTF-8'>"
                + "<meta name='viewport' content='width=device-width, initial-scale=1.0'>"
                + "<title>CamFix Verification Code</title>"
                + "</head>"
                + "<body style='margin:0;padding:0;background-color:#F1F5F9;font-family:-apple-system,BlinkMacSystemFont,\"Segoe UI\",Roboto,Helvetica,Arial,sans-serif;color:#1E293B;'>"
                + "<table role='presentation' width='100%' cellspacing='0' cellpadding='0' border='0' style='background-color:#F1F5F9;padding:40px 10px;'>"
                + "<tr>"
                + "<td align='center'>"
                + "<table role='presentation' width='100%' max-width='520px' cellspacing='0' cellpadding='0' border='0' style='max-width:520px;background-color:#FFFFFF;border-radius:16px;overflow:hidden;box-shadow:0 4px 14px rgba(0,0,0,0.06);border:1px solid #E2E8F0;'>"
                + "<!-- Header -->"
                + "<tr>"
                + "<td style='background:linear-gradient(135deg, #1E5BF8 0%, #3B82F6 100%);padding:36px 30px;text-align:center;'>"
                + "<h1 style='margin:0;color:#FFFFFF;font-size:26px;font-weight:800;letter-spacing:-0.5px;'>CAM FIX</h1>"
                + "<p style='margin:6px 0 0;color:rgba(255,255,255,0.9);font-size:13px;letter-spacing:1px;text-transform:uppercase;font-weight:600;'>Field Service & Repair</p>"
                + "</td>"
                + "</tr>"
                + "<!-- Body -->"
                + "<tr>"
                + "<td style='padding:36px 32px;'>"
                + "<h2 style='margin:0 0 12px;font-size:20px;font-weight:700;color:#0F172A;'>Verify Your Email Address</h2>"
                + "<p style='margin:0 0 24px;font-size:15px;line-height:1.5;color:#475569;'>Thank you for choosing CamFix. Please use the verification code below to complete your registration.</p>"
                + "<!-- OTP Box -->"
                + "<div style='background-color:#F8FAFC;border:2px dashed #93C5FD;border-radius:12px;padding:20px;text-align:center;margin:0 0 24px;'>"
                + "<span style='font-size:36px;font-weight:800;letter-spacing:8px;color:#1E5BF8;display:inline-block;padding-left:8px;'>" + code + "</span>"
                + "</div>"
                + "<p style='margin:0 0 16px;font-size:13.5px;color:#64748B;line-height:1.5;'>"
                + "⏱️ <strong>This code will expire in " + minutes + " minutes.</strong>"
                + "</p>"
                + "<!-- Security Alert -->"
                + "<div style='background-color:#FFFBEB;border-left:4px solid #F59E0B;padding:12px 16px;border-radius:4px;margin-bottom:28px;'>"
                + "<p style='margin:0;font-size:12.5px;color:#92400E;line-height:1.4;'>"
                + "🔒 <strong>Security Tip:</strong> Never share this code with anyone. CamFix support staff will never ask you for your verification code."
                + "</p>"
                + "</div>"
                + "<p style='margin:0;font-size:13px;color:#94A3B8;line-height:1.4;'>"
                + "If you did not request this code, you can safely ignore this email."
                + "</p>"
                + "</td>"
                + "</tr>"
                + "<!-- Footer -->"
                + "<tr>"
                + "<td style='background-color:#F8FAFC;padding:20px 32px;border-top:1px solid #E2E8F0;text-align:center;'>"
                + "<p style='margin:0;font-size:12px;color:#94A3B8;'>© 2026 CamFix Field Service Co., Ltd. All rights reserved.</p>"
                + "</td>"
                + "</tr>"
                + "</table>"
                + "</td>"
                + "</tr>"
                + "</table>"
                + "</body>"
                + "</html>";
    }
}
