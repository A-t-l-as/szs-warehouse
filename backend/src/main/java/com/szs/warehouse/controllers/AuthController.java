package com.szs.warehouse.controllers;

import java.util.Date;

import javax.crypto.SecretKey;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.szs.warehouse.requests.RegisterRequest;
import com.szs.warehouse.services.AuthService;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private static final Logger log = LoggerFactory.getLogger(AuthController.class);

    private final SecretKey     secretKey;
    private final AuthService   authService;

    public AuthController(@Value("${jwt.secret}") String secret, AuthService service) {
        this.authService = service;
        this.secretKey = Keys.hmacShaKeyFor(secret.getBytes());
    }

    @PostMapping("/register")
    public String register(@RequestBody RegisterRequest newUser) {
        try {
            log.trace("normalizing email");
            newUser.email = newUser.email.toUpperCase();
            log.trace("email is normalized");

            log.trace("checking is the email already registered [ " + newUser.email + " ]");
            if (authService.isRegistered(newUser.email)) {
                log.debug("email already registered");
                throw new ResponseStatusException(HttpStatus.CONFLICT, "User is already registered");
            }
            log.trace("email isnt registered");

            log.trace("registering");
            if (!authService.register(newUser)) {
                log.debug("failde to register");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
            }
            log.trace("registered");

	        Long now = System.currentTimeMillis();
	        return Jwts.builder()
	                .subject(newUser.email)
                    .issuedAt(new Date(now)) 
	                .expiration(new Date(now + 10000)) 
                    .signWith(secretKey, Jwts.SIG.HS256) 
                    .compact();
        } catch (Exception e) {
            log.error("/register: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }
}
