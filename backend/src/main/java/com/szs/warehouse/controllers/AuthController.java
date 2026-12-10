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

import com.szs.warehouse.requests.LoginRequest;
import com.szs.warehouse.requests.RegisterRequest;
import com.szs.warehouse.services.AuthService;
import com.szs.warehouse.services.TokenService;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.transaction.Transactional;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private static final Logger log = LoggerFactory.getLogger(AuthController.class);

    private final SecretKey     secretKey;
    private final AuthService   authService;
    private final TokenService  tokenService;

    public AuthController(@Value("${jwt.secret}") String secret, AuthService authService, TokenService tokenService) {
        this.authService = authService;
        this.secretKey = Keys.hmacShaKeyFor(secret.getBytes());
        this.tokenService = tokenService;
    }

    @Transactional 
    @PostMapping("/register")
    public String register(@RequestBody RegisterRequest newUser) {
        try {
            log.trace("/register: " + "normalizing email");
            newUser.email = newUser.email.toUpperCase();
            log.trace("/register: " + "email is normalized");

            log.trace("/register: " + "checking is the email already registered [ " + newUser.email + " ]");
            if (authService.isRegistered(newUser.email)) {
                log.debug("/register: " + "email already registered");
                throw new ResponseStatusException(HttpStatus.CONFLICT, "User is already registered");
            }
            log.trace("/register: " + "email isnt registered");

            log.trace("/register: " + "registering");
            var newUserInDatabaseOptional = authService.register(newUser);
            if (newUserInDatabaseOptional.isEmpty()) {
                log.debug("/register: " + "failde to register");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
            }
            org.jooq.Record newUserInDatabase = newUserInDatabaseOptional.get();
            log.trace("/register: " + "registered");

	        Long now = System.currentTimeMillis();
            String token = Jwts.builder()
                    .subject(((String)newUserInDatabase.get("email")))
                    .claim("inner", newUserInDatabase.get("id_pracownika"))
                    .issuedAt(new Date(now))
                    .expiration(new Date(now + 10000))
                    .signWith(secretKey, Jwts.SIG.HS256)
                    .compact();

            if (!this.tokenService.createNewToken(token, ((int)newUserInDatabase.get("id_pracownika")))) {
                log.debug("/register: " + "failde to create token");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Registered, but couldn't create the token");
            }

            return token;
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/register: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }

    @Transactional 
    @PostMapping("/login")
    public String login(@RequestBody LoginRequest loginData) {
        try {
            log.trace("/login: " + "normalizing email");
            loginData.email = loginData.email.toUpperCase();
            log.trace("/login: " + "email is normalized");

            var userInDatabaseOptional = this.authService.login(loginData);
            if (userInDatabaseOptional.isEmpty()) {
                log.debug("/login: " + "failde to login");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Login falied");
            }
            var userInDatabase = userInDatabaseOptional.get();
            log.trace("/login: " + "logged in");

	        Long now = System.currentTimeMillis();
            String token = Jwts.builder()
                    .subject(((String)userInDatabase.get("email")))
                    .claim("inner", userInDatabase.get("id_pracownika"))
                    .issuedAt(new Date(now))
                    .expiration(new Date(now + 10000))
                    .signWith(secretKey, Jwts.SIG.HS256)
                    .compact();

            if (!this.tokenService.expireTokens(((int)userInDatabase.get("id_pracownika")))) {
                log.debug("/login: " + "failde to expire tokens");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Logged in, but couldn't expire previous token");
            }
            if (!this.tokenService.createNewToken(token, ((int)userInDatabase.get("id_pracownika")))) {
                log.debug("/login: " + "failde to create token");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Logged in, but couldn't create the token");
            }
            return token;
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/login: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }
}
