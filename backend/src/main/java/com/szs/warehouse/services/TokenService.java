package com.szs.warehouse.services;

import java.time.OffsetDateTime;
import java.util.Date;
import java.util.Optional;
import java.util.concurrent.TimeUnit;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.szs.warehouse.repositories.TokenRepository;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.transaction.Transactional;

@Service
public class TokenService {
    private final TokenRepository tokenRepository;
    private final SecretKey       secretKey;
    private final long            jwtExpirationTime;
    private final long            sessionExpirationTime;

    static public String TOKEN_PREFIX = "Session-";
 
    public TokenService(@Value("${jwt.secret}") String secret, TokenRepository repository) {
        this.tokenRepository        = repository;
        this.secretKey              = Keys.hmacShaKeyFor(secret.getBytes());
        this.jwtExpirationTime      = TimeUnit.MINUTES.toMillis(5);
        this.sessionExpirationTime  = TimeUnit.HOURS.toMillis(6);
    }

    @Transactional 
    public Optional<String> createNewToken(String ipAddr, String email, Integer userId) {
        Long now = System.currentTimeMillis();

        String token = Jwts.builder()
                .subject(email)
                .claim("inner", userId)
                .issuedAt(new Date(now))
                .expiration(new Date(now + this.jwtExpirationTime))
                .signWith(secretKey, Jwts.SIG.HS256)
                .compact();

        if (!this.tokenRepository.insertToken(token, ipAddr, userId,
                new Date(now + this.sessionExpirationTime), new Date(now))) {
            return Optional.empty();
        }
        return Optional.of(token);
    }

    public Optional<String> updateToken(String oldToken, String email, Integer userId) {
        Long now = System.currentTimeMillis();

        String token = Jwts.builder()
                .subject(email)
                .claim("inner", userId)
                .issuedAt(new Date(now))
                .expiration(new Date(now + this.jwtExpirationTime))
                .signWith(secretKey, Jwts.SIG.HS256)
                .compact();

        if (!this.tokenRepository.updateSessionToken(token, oldToken, userId)) {
            return Optional.empty();
        }
        return Optional.of(token);
    }

    public boolean validateToken(String token) {
        try {
            Jwts.parser()
                .verifyWith(this.secretKey)
                .build()
                .parseSignedClaims(token);
            return true;
        } catch (ExpiredJwtException e) {
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public boolean isTokenExpired(String token) {
        try {
            Jwts.parser()
                    .verifyWith(this.secretKey)
                    .build()
                    .parseSignedClaims(token);
            return false;
        } catch (Exception e) {
            return true;
        }
    }

    public Claims getClaims(String token) {
        return Jwts.parser()
                .verifyWith(this.secretKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public Claims forceGetClaims(String token) {
        try {
            return Jwts.parser()
                    .verifyWith(this.secretKey)
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
        } catch (ExpiredJwtException e) {
            return e.getClaims();
        }
    }

    public class ValidationResult {
        public boolean IsSubnetValid;
        public boolean IsIpValid;
        public boolean IsSessionActive;
        public boolean IsExpired;
        public boolean IsWithinTheOneDay;
    }

    public Optional<ValidationResult> validateSession(String token, Integer userId, String ipAddr) {
        ValidationResult result = new ValidationResult();
        var sessionOpt = this.tokenRepository.findToken(token, userId);
        if (sessionOpt.isEmpty()) {
            return Optional.empty();
        }

        Long now    = System.currentTimeMillis();
        var session = sessionOpt.get();

        result.IsSessionActive      = ((Integer)session.get("status")).equals(1);
        result.IsExpired            = (new Date(now)).after(Date.from(((OffsetDateTime)session.get("expire_date")).toInstant()));
        result.IsWithinTheOneDay    = now - ((OffsetDateTime)session.get("create_date")).toInstant().toEpochMilli() <= TimeUnit.DAYS.toMillis(1);
        result.IsSubnetValid        = this.sameSubnet(((String)session.get("ip_address")), ipAddr);
        result.IsIpValid            = ((String)session.get("ip_address")).equals(ipAddr);

        return Optional.of(result);
    }

    @Transactional
    public boolean expireTokens(int userId) {
        return this.tokenRepository.expireTokens(userId);
    }

    @Transactional
    public boolean deleteTokens(int userId) {
        return this.tokenRepository.deleteTokens(userId);
    }

    private boolean sameSubnet(String sessionIp, String requestIp) {
        if (sessionIp == null || requestIp == null) {
            return false;
        }

        String[] a = sessionIp.split("\\.");
        String[] b = requestIp.split("\\.");
        if (a.length != 4 || b.length != 4) {
            return sessionIp.equals(requestIp);
        }

        return a[0].equals(b[0]) && a[1].equals(b[1]) && a[2].equals(b[2]);
    }
}

