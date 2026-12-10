package com.szs.warehouse;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.util.Base64;
import java.util.Date;
import java.util.Optional;

import javax.crypto.SecretKey;

import org.bouncycastle.crypto.generators.Argon2BytesGenerator;
import org.bouncycastle.crypto.params.Argon2Parameters;
import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Repository;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

class RegisterRequest {
    public String imie;
    public String nazwisko;
    public String pesel;
    public LocalDate dataUrodzenia;
    public String adres;
    public String telefon;
    public String email;
    public String haslo;
}

@Repository
class PracownicyRepository {
    private final DSLContext ctx;

    public PracownicyRepository(DSLContext ctx) {
        this.ctx = ctx;
    }

    public Optional<Record> FindWorkerByEmail(String email) {
        return this.ctx.selectFrom("pracownicy").where("pracownicy.email = ?", email).fetchOptional();
    }

    public boolean InsertNewWorker(String imie, String nazwisko, String pesel, LocalDate data_urodzenia, String adres,
            String telefon, String email, String haslo_hash, byte[] haslo_salt, Integer status) {
        return ctx.insertInto(DSL.table("pracownicy"), DSL.field("imie"), DSL.field("nazwisko"), DSL.field("pesel"),
                DSL.field("data_urodzenia"), DSL.field("adres"), DSL.field("telefon"), DSL.field("email"),
                DSL.field("haslo_hash"), DSL.field("haslo_salt"), DSL.field("status"))
                .values(imie, nazwisko, pesel, data_urodzenia, adres, telefon, email, haslo_hash, haslo_salt, status)
                .execute() == 1;
    }
}

@Service
class AuthService {
    private final   int       iterations  = 2;
    private final   int       memLimit    = 66536;
    private final   int       parallelism = 1;
    private         byte[]    salt;

    private static  final   Logger                  log = LoggerFactory.getLogger(AuthController.class);
    private         final   PracownicyRepository    authRepository;
    private                 Argon2BytesGenerator    argon2BytesGenerator;

    public AuthService(PracownicyRepository repository) {
        this.authRepository = repository;

        if (argon2BytesGenerator == null) {
            argon2BytesGenerator = new Argon2BytesGenerator();
            
            this.salt = generateSalt16Byte();
            Argon2Parameters.Builder builder = new Argon2Parameters.Builder(Argon2Parameters.ARGON2_id)
                    .withVersion(Argon2Parameters.ARGON2_VERSION_13)
                    .withIterations(iterations)
                    .withMemoryAsKB(memLimit)
                    .withParallelism(parallelism)
                    .withSalt(this.salt);

            argon2BytesGenerator.init(builder.build());
        }
    }

    public boolean isRegistered(String email) {
        return authRepository.FindWorkerByEmail(email).isPresent();
    }

    public boolean register(RegisterRequest newUser) {
        final int databasePassHashStorgeLen = 252;
        byte[] result = new byte[(databasePassHashStorgeLen * 3) / 4];
        argon2BytesGenerator.generateBytes(newUser.haslo.getBytes(StandardCharsets.UTF_8), result, 0, result.length);
        
        final String encodedPassword = Base64.getEncoder().encodeToString(result);

        log.trace("hashed password and length [" + encodedPassword + ", " + encodedPassword.length() + " ]");

        return authRepository.InsertNewWorker(newUser.imie, newUser.nazwisko, newUser.pesel, newUser.dataUrodzenia,
                newUser.adres, newUser.telefon, newUser.email, encodedPassword, salt, 1);
    }

    private byte[] generateSalt16Byte() {
        SecureRandom secureRandom = new SecureRandom();
        byte[] salt = new byte[16];
        secureRandom.nextBytes(salt);

        return salt;
    }
}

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
