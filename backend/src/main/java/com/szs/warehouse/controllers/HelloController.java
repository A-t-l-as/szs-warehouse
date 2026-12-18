package com.szs.warehouse.controllers;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.web.server.context.WebServerInitializedEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.szs.warehouse.services.TokenService;

import jakarta.servlet.http.HttpServletRequest;

@Configuration
class InnerApplication implements ApplicationListener<WebServerInitializedEvent> {
    static int port;

    @Override
    public void onApplicationEvent(WebServerInitializedEvent event) {
        InnerApplication.port = event.getWebServer().getPort();
    }
}

@RestController
public class HelloController {
    private static  final Logger        log = LoggerFactory.getLogger(HelloController.class);
    private         final TokenService  tokenService;

    public HelloController(TokenService tokenService) {
        this.tokenService = tokenService;
    }

    @GetMapping("/hi")
    public String helloWorld() {
        return "Welcome from spring boot framework!, listening on port: " + Integer.toString(InnerApplication.port);
    }

    @GetMapping("/user/hi")
    public String helloUser(HttpServletRequest request, @AuthenticationPrincipal  Integer userId) {
        log.trace("/user/hi");
        return "Welcome to "
                + this.tokenService.getClaims(request.getHeader("Authorization").substring(TokenService.TOKEN_PREFIX.length()))
                        .getSubject()
                + " with id " + userId + " from spring boot framework!, listening on port: " + Integer.toString(InnerApplication.port);
    }
}
