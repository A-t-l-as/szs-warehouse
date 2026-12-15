package com.szs.warehouse.controllers;

import org.jooq.exception.DataAccessException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DuplicateKeyException;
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
import com.szs.warehouse.services.TokenService.ValidationResult;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.transaction.Transactional;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private static final Logger log = LoggerFactory.getLogger(AuthController.class);

    private final AuthService authService;
    private final TokenService tokenService;

    public AuthController(AuthService authService, TokenService tokenService) {
        this.authService = authService;
        this.tokenService = tokenService;
    }

    @Transactional
    @PostMapping("/register")
    public String register(@RequestBody RegisterRequest newUser, HttpServletRequest request) {
        try {
            log.trace("/register: " + "normalizing email");
            newUser.email = newUser.email.toUpperCase();
            log.trace("/register: " + "email is normalized");

            log.trace("/register: " + "is the email already registered [ " + authService.isRegistered(newUser.email) + " ]");

            log.trace("/register: " + "registering");
            var newUserInDatabaseOptional = authService.register(newUser);
            if (newUserInDatabaseOptional.isEmpty()) {
                log.debug("/register: " + "failde to register");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
            }
            return "OK";
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't register");
        } catch (DataAccessException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't register");
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/register: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }

    @Transactional 
    @PostMapping("/login")
    public String login(@RequestBody LoginRequest loginData, HttpServletRequest request) {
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

            if (!this.tokenService.expireTokens(((int)userInDatabase.get("id_pracownika")))) {
                log.debug("/login: " + "failde to expire tokens");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Logged in, but couldn't expire previous token");
            }
            var tokenOpt = this.tokenService.createNewToken(request.getRemoteAddr(), ((String)userInDatabase.get("email")), ((Integer)userInDatabase.get("id_pracownika")));
            if (tokenOpt.isEmpty()) {
                log.debug("/login: " + "failde to create token");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Logged in, but couldn't create the token");
            }
            return tokenOpt.get();
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/login: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }

    @Transactional 
    @PostMapping("/logout")
    public String logout(@RequestBody LoginRequest loginData, HttpServletRequest request) {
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

            if (!this.tokenService.expireTokens(((int)userInDatabase.get("id_pracownika")))) {
                log.debug("/login: " + "failde to expire tokens");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Logged in, but couldn't expire previous token");
            }
            return "OK";
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/login: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }

    @PostMapping("/renew")
    public String renew(HttpServletRequest request) {
        try {
            final String tokenPrefix    = "Bearer ";
                  String authHeader     = request.getHeader("Authorization");

            if (authHeader == null || !authHeader.startsWith(tokenPrefix)) {
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
            }
    
            String  token               = authHeader.substring(tokenPrefix.length());
            boolean isJwtValid          = this.tokenService.validateToken(token);
            if (!isJwtValid) {
                log.trace("/renew: jwt is invalid");
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
            }


            String  email               = this.tokenService.forceGetClaims(token).getSubject();
            Integer userId              = this.tokenService.forceGetClaims(token).get("inner", Integer.class);
            boolean isJwtExpired        = this.tokenService.isTokenExpired(token);
            var     validationResultOpt = this.tokenService.validateSession(token, userId, request.getRemoteAddr());
            boolean             doesSessionExists;
            ValidationResult    sessionValidationResult;

            if (validationResultOpt.isEmpty()) {
                doesSessionExists = false;
                sessionValidationResult = this.tokenService.new ValidationResult() ;
            } else {
                doesSessionExists = true;
                sessionValidationResult = validationResultOpt.get();
            }

            if (!doesSessionExists) {
                log.trace("/renew: not renenwing (session doesnt exsits), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
            }
            if (!sessionValidationResult.IsIpValid) {
                log.trace("/renew: not renenwing (ip is invalid), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
            }

            if (sessionValidationResult.IsExpired && !sessionValidationResult.IsSessionActive) {
                log.trace("/renew: not renenwing (session is expired and isnt active anymore), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
            }

            if (isJwtExpired && !sessionValidationResult.IsExpired && sessionValidationResult.IsSessionActive) {
                log.trace("/renew: renenwing the token (token is expired, session isnt expired, session is active)");
                var tokenOpt = this.tokenService.updateToken(token, email, userId);
                if (tokenOpt.isEmpty()) {
                    throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Renew falied");
                }
                return tokenOpt.get();
            }

            if (isJwtExpired && sessionValidationResult.IsExpired && sessionValidationResult.IsWithinTheOneDay && sessionValidationResult.IsSessionActive) {
                log.trace("/renew: renenwing the token (token is expired, session is expired, session is within one day, session is active)");
                this.tokenService.expireTokens(userId);
                var tokenOpt = this.tokenService.createNewToken(request.getRemoteAddr(), email, userId);
                if (tokenOpt.isEmpty()) {
                    throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Renew falied");
                }
                return tokenOpt.get();
            }

            log.trace("/rernew: not renewed");
            log.trace("/rernew: debug: " + !isJwtExpired);
            log.trace("/rernew: debug: " + !sessionValidationResult.IsExpired);
            log.trace("/rernew: debug: " + sessionValidationResult.IsSessionActive);
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew falied");
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/renew: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't register");
        }
    }

    private void sessionDie(Integer userId) {
        this.tokenService.deleteTokens(userId);
    }
}
