package com.szs.warehouse;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import com.szs.warehouse.services.TokenService;
import com.szs.warehouse.services.TokenService.ValidationResult;

import java.io.IOException;
import java.util.List;

@Component
public class AuthFilter extends OncePerRequestFilter {
    private static  final Logger       log = org.slf4j.LoggerFactory.getLogger(AuthFilter.class);
    private         final TokenService tokenService;

    public AuthFilter(TokenService tokenService) {
        this.tokenService = tokenService;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {

        final String ipAddr         = request.getRemoteAddr();
        final String requestURI     = request.getRequestURI();
        final String authHeader     = request.getHeader("Authorization");

        for (var endpoint : SecurityConfig.PUBLIC_ENDPOINTS) {
            if (requestURI.startsWith(endpoint.endsWith("/**") ? endpoint.substring(0, endpoint.length() - 3) : endpoint)) {
                log.trace("Passthrough at " + requestURI);
                var auth = new UsernamePasswordAuthenticationToken(
                        0, null, List.of(new SimpleGrantedAuthority("ROLE_USER")));
                SecurityContextHolder.getContext().setAuthentication(auth);
                chain.doFilter(request, response);
                return;
            }
        }
        log.trace("Must be auth " + requestURI);

        if (authHeader == null || !authHeader.startsWith(TokenService.TOKEN_PREFIX)) {
            this.setResponseUnauthorized(response);
            return;
        }
    
        String  token               = authHeader.substring(TokenService.TOKEN_PREFIX.length());
        boolean isJwtValid          = this.tokenService.validateToken(token);
        if (!isJwtValid) {
            log.trace("authfilter: jwt is invalid");
            this.setResponseUnauthorized(response);
            return;
        }


        Integer userId              = this.tokenService.forceGetClaims(token).get("inner", Integer.class);
        boolean isJwtExpired        = this.tokenService.isTokenExpired(token);
        var     validationResultOpt = this.tokenService.validateSession(token, userId, ipAddr);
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
            log.trace("authfilter: session doesnt exsits, killing session");
            this.sessionDie(userId);
            this.setResponseUnauthorized(response);
            return;
        }
        if (!sessionValidationResult.IsIpValid) {
            log.trace("authfilter: ip is invalid");
            this.setResponseUnauthorized(response);
            return;
        }

        if (!sessionValidationResult.IsSessionActive) {
            log.trace("authfilter: session isnt active, killing session");
            this.sessionDie(userId);
            this.setResponseUnauthorized(response);
            return;
        }

        if (!isJwtExpired && sessionValidationResult.IsSubnetValid && !sessionValidationResult.IsExpired
                && sessionValidationResult.IsSessionActive) {
            log.trace("authfilter: pass");
            var auth = new UsernamePasswordAuthenticationToken(
                    userId, null, List.of(new SimpleGrantedAuthority("ROLE_USER")));
            SecurityContextHolder.getContext().setAuthentication(auth);
            chain.doFilter(request, response);
            return;
        }

        log.trace("authfilter: not passed, jwt expired or sesion is expired or session isnt active");
        log.trace("authfilter: debug: " + !isJwtExpired);
        log.trace("authfilter: debug: " + !sessionValidationResult.IsExpired);
        log.trace("authfilter: debug: " + sessionValidationResult.IsSessionActive);
        this.setResponseUnauthorized(response);
    }

    private void sessionDie(Integer userId) {
        this.tokenService.deleteTokens(userId);
    }

    private void setResponseUnauthorized(HttpServletResponse response)
            throws ServletException, IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType("application/json");
        response.getWriter().write("{\"message\": \"Authorization header is missing or invalid\"}");
    }
}
