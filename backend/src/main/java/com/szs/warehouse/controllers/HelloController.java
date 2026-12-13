package com.szs.warehouse.controllers;

import org.springframework.boot.web.server.context.WebServerInitializedEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.szs.warehouse.services.AuthService;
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
    private final TokenService tokenService;

    public HelloController(TokenService tokenService) {
        this.tokenService = tokenService;
    }

    @GetMapping("/hi")
    public String helloWorld() {
        return "Welcome from spring boot framework!, listening on port: " + Integer.toString(InnerApplication.port);
    }

    @GetMapping("/user/hi")
    public String helloUser(HttpServletRequest request) {
        return "Welcome to "
                + this.tokenService.getClaims(request.getHeader("Authorization").substring("Bearer ".length()))
                        .getSubject()
                + " from spring boot framework!, listening on port: " + Integer.toString(InnerApplication.port);
    }
}
