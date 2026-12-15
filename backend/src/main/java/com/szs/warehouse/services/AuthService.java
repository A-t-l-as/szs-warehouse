package com.szs.warehouse.services;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Optional;

import org.bouncycastle.crypto.generators.Argon2BytesGenerator;
import org.bouncycastle.crypto.params.Argon2Parameters;
import org.jooq.Record;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.argon2.Argon2PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.szs.warehouse.repositories.PracownicyRepository;
import com.szs.warehouse.requests.LoginRequest;
import com.szs.warehouse.requests.RegisterRequest;

@Service
public class AuthService {
    private final   int     iterations                                  = 2;
    private final   int     memLimit                                    = 66536;
    private final   int     parallelism                                 = 1;
    private final   int     databasePassHashBase64Len                   = 252;
    private final   int     databasePassEncodedHashBufferStorageLen     = (this.databasePassHashBase64Len * 3) / 4;


    private static  final   Logger                  log = LoggerFactory.getLogger(AuthService.class);
    private         final   PracownicyRepository    authRepository;

    public AuthService(PracownicyRepository repository) {
        this.authRepository = repository;
    }

    public boolean isRegistered(String email) {
        return authRepository.FindWorkerByEmail(email).isPresent();
    }
    
    @Transactional 
    public Optional<Record> register(RegisterRequest newUser) {
        final   var     salt                    = this.generateSalt16Byte();
        final   var     argon2BytesGenerator    = this.createArgonGenerator(salt);
                byte[]  result                  = new byte[this.databasePassEncodedHashBufferStorageLen];

        argon2BytesGenerator.generateBytes(newUser.haslo.getBytes(StandardCharsets.UTF_8), result, 0, result.length);
        log.trace("hashed password and length [" + result + ", " + result.length + " ]");

        final String encodedPassword = Base64.getEncoder().encodeToString(result);
        return authRepository.InsertNewWorker(newUser.imie, newUser.nazwisko, newUser.pesel, newUser.dataUrodzenia,
                newUser.adres, newUser.telefon, newUser.email, encodedPassword, salt, 1);
    }

    @Transactional 
    public Optional<Record> login(LoginRequest loginData) {
        var     userOpt = authRepository.FindWorkerByEmail(loginData.email);
        byte[]  result  = new byte[this.databasePassEncodedHashBufferStorageLen];

        Record user; 
        byte[] pass_hash;
        if (userOpt.isPresent()) {
            user        = userOpt.get();
            pass_hash   = Base64.getDecoder().decode(((String) user.get("haslo_hash")));
        } else {
            user        = null;
            pass_hash   = null;
        }

        var generator = (user != null)
                ? this.createArgonGenerator(((byte[]) user.get("haslo_salt")))
                : this.createArgonGenerator(this.generateSalt16Byte());

        generator.generateBytes(loginData.haslo.getBytes(StandardCharsets.UTF_8), result, 0, result.length);
        log.trace("hashed password and length [" + result + ", " + result.length + " ]");

        if (MessageDigest.isEqual(result, pass_hash)) {
            return Optional.of(user);
        } else {
            return Optional.empty();
        }
    }

    private byte[] generateSalt16Byte() {
        SecureRandom secureRandom = new SecureRandom();
        byte[] salt = new byte[16];
        secureRandom.nextBytes(salt);

        return salt;
    }

    private Argon2BytesGenerator createArgonGenerator(byte[] salt) {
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
