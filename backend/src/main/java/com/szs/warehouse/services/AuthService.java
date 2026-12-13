package com.szs.warehouse.services;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Optional;

import org.bouncycastle.crypto.generators.Argon2BytesGenerator;
import org.bouncycastle.crypto.params.Argon2Parameters;
import org.jooq.Record;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.szs.warehouse.repositories.PracownicyRepository;
import com.szs.warehouse.requests.LoginRequest;
import com.szs.warehouse.requests.RegisterRequest;

@Service
public class AuthService {
    private final   int       iterations  = 2;
    private final   int       memLimit    = 66536;
    private final   int       parallelism = 1;
    private         byte[]    salt;

    private static  final   Logger                  log = LoggerFactory.getLogger(AuthService.class);
    private         final   PracownicyRepository    authRepository;
    private                 Argon2BytesGenerator    argon2BytesGenerator;

    public AuthService(PracownicyRepository repository) {
        this.authRepository = repository;

        if (this.argon2BytesGenerator == null) {
            this.salt                   = generateSalt16Byte();
            this.argon2BytesGenerator   = createArgon(this.salt);
        }
    }

    public boolean isRegistered(String email) {
        return authRepository.FindWorkerByEmail(email).isPresent();
    }
    
    @Transactional 
    public Optional<Record> register(RegisterRequest newUser) {
        final int databasePassHashStorgeLen = 252;
        byte[] result = new byte[(databasePassHashStorgeLen * 3) / 4];
        argon2BytesGenerator.generateBytes(newUser.haslo.getBytes(StandardCharsets.UTF_8), result, 0, result.length);
        
        final String encodedPassword = Base64.getEncoder().encodeToString(result);
        log.trace("hashed password and length [" + encodedPassword + ", " + encodedPassword.length() + " ]");

        return authRepository.InsertNewWorker(newUser.imie, newUser.nazwisko, newUser.pesel, newUser.dataUrodzenia,
                newUser.adres, newUser.telefon, newUser.email, encodedPassword, salt, 1);
    }

    @Transactional 
    public Optional<Record> login(LoginRequest loginData) {
        var userOpt = authRepository.FindWorkerByEmail(loginData.email);
        if (userOpt.isEmpty()) {
            return Optional.empty();
        }
        Record user = userOpt.get(); 

        var generator = createArgon(((byte[])user.get("haslo_salt")));
        final int databasePassHashStorgeLen = 252;
        byte[] result = new byte[(databasePassHashStorgeLen * 3) / 4];
        generator.generateBytes(loginData.haslo.getBytes(StandardCharsets.UTF_8), result, 0, result.length);
        
        final String encodedPassword = Base64.getEncoder().encodeToString(result);
        log.trace("hashed password and length [" + encodedPassword + ", " + encodedPassword.length() + " ]");
        if (!encodedPassword.equals(((String)user.get("haslo_hash")))) {
            return Optional.empty();
        }

        return Optional.of(user);
    }

    private byte[] generateSalt16Byte() {
        SecureRandom secureRandom = new SecureRandom();
        byte[] salt = new byte[16];
        secureRandom.nextBytes(salt);

        return salt;
    }

    private Argon2BytesGenerator createArgon(byte[] salt) {
        var result = new Argon2BytesGenerator();

        Argon2Parameters.Builder builder = new Argon2Parameters.Builder(Argon2Parameters.ARGON2_id)
                .withVersion(Argon2Parameters.ARGON2_VERSION_13)
                .withIterations(iterations)
                .withMemoryAsKB(memLimit)
                .withParallelism(parallelism)
                .withSalt(salt);

        result.init(builder.build());
        return result;
    }
}


