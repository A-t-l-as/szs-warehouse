package com.szs.warehouse.services;

import org.springframework.stereotype.Service;

import com.szs.warehouse.repositories.TokenRepository;

import jakarta.transaction.Transactional;

@Service
public class TokenService {
    private final TokenRepository tokenRepository;

    public TokenService(TokenRepository repository) {
        this.tokenRepository = repository;
    }

    @Transactional 
    public boolean createNewToken(String token, int userId) {
        return this.tokenRepository.insertToken(token, userId);
    }

    public boolean expireTokens(int userId) {
        return this.tokenRepository.expireTokens(userId);
    }
}

