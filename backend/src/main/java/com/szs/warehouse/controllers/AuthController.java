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
        this.authService    = authService;
        this.tokenService   = tokenService;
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
                log.debug("/register: " + "failed to register");
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't register");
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
                log.debug("/login: " + "failed to login");
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Login failed");
            }
            var userInDatabase = userInDatabaseOptional.get();
            log.trace("/login: " + "logged in");

            this.tokenService.expireTokens(((int)userInDatabase.get("employee_id")));

            var tokenOpt = this.tokenService.createNewToken(request.getRemoteAddr(),
                    ((String) userInDatabase.get("email")), ((Integer) userInDatabase.get("employee_id")));
            if (tokenOpt.isEmpty()) {
                log.debug("/login: " + "failed to create token");
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                        "Logged in, but couldn't create the token");
            }
            return tokenOpt.get();
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/login: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't login");
        }
    }

    @Transactional 
    @PostMapping("/logout")
    public String logout(@RequestBody LoginRequest loginData, HttpServletRequest request) {
        try {
            final String    authHeader     = request.getHeader("Authorization");
            final String    token          = authHeader.substring(TokenService.TOKEN_PREFIX.length());
            final Integer   userId         = this.tokenService.forceGetClaims(token).get("inner", Integer.class);

            if (!this.tokenService.expireTokens(userId)) {
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't logout");
            }
            return "OK";
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/logout: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't logout");
        }
    }

    @PostMapping("/renew")
    public String renew(HttpServletRequest request) {
        try {
            final String authHeader     = request.getHeader("Authorization");

            if (authHeader == null || !authHeader.startsWith(TokenService.TOKEN_PREFIX)) {
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
            }
    
            final String  token               = authHeader.substring(TokenService.TOKEN_PREFIX.length());
            final boolean isJwtValid          = this.tokenService.validateToken(token);
            if (!isJwtValid) {
                log.trace("/renew: jwt is invalid");
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
            }

            final String  email               = this.tokenService.forceGetClaims(token).getSubject();
            final Integer userId              = this.tokenService.forceGetClaims(token).get("inner", Integer.class);
            final boolean isJwtExpired        = this.tokenService.isTokenExpired(token);
            final String  userIpAddr          = request.getRemoteAddr();
            final var     validationResultOpt = this.tokenService.validateSession(token, userId, userIpAddr);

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
                log.trace("/renew: not renewing (session doesn't exist), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
            }
            if (!sessionValidationResult.IsSubnetValid) {
                log.trace("/renew: not renewing (ip is invalid), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
            }

            if (sessionValidationResult.IsExpired && !sessionValidationResult.IsSessionActive) {
                log.trace("/renew: not renewing (session is expired and isn't active anymore), killing session");
                this.sessionDie(userId);
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
            }

            if (isJwtExpired && !sessionValidationResult.IsExpired && sessionValidationResult.IsSessionActive) {
                log.trace("/renew: renewing the token (token is expired, session isn't expired, session is active)");
                var tokenOpt = this.tokenService.updateToken(token, email, userId);
                if (tokenOpt.isEmpty()) {
                    throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Renew failed");
                }
                return tokenOpt.get();
            }

            if (isJwtExpired && sessionValidationResult.IsIpValid && sessionValidationResult.IsExpired
                    && sessionValidationResult.IsWithinTheOneDay && sessionValidationResult.IsSessionActive) {
                log.trace(
                        "/renew: renewing the token (token is expired, session is expired, session is within one day, session is active)");
                this.tokenService.expireTokens(userId);
                var tokenOpt = this.tokenService.createNewToken(userIpAddr, email, userId);
                if (tokenOpt.isEmpty()) {
                    throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Renew failed");
                }
                return tokenOpt.get();
            }

            log.trace("/renew: not renewed");
            log.trace("/renew: debug: " + !isJwtExpired);
            log.trace("/renew: debug: " + !sessionValidationResult.IsExpired);
            log.trace("/renew: debug: " + sessionValidationResult.IsSessionActive);
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Renew failed");
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            log.error("/renew: " + e);
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't renew");
        }
    }

    private void sessionDie(Integer userId) {
        this.tokenService.deleteTokens(userId);
    }
}
