package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

@Repository
public class PracownicyRepository {
    private final DSLContext ctx;

    public PracownicyRepository(DSLContext ctx) {
        this.ctx = ctx;
    }

    public Optional<Record> findWorkerByEmail(String email) {
        return this.ctx.selectFrom("pracownicy").where("pracownicy.email = ?", email).fetchOptional();
    }

    public Optional<Record> insertNewWorker(String imie, String nazwisko, String pesel, LocalDate data_urodzenia, String adres,
            String telefon, String email, String haslo_hash, byte[] haslo_salt, Integer status) {
         boolean isInserted = ctx.insertInto(DSL.table("pracownicy"), DSL.field("imie"), DSL.field("nazwisko"), DSL.field("pesel"),
                DSL.field("data_urodzenia"), DSL.field("adres"), DSL.field("telefon"), DSL.field("email"),
                DSL.field("haslo_hash"), DSL.field("haslo_salt"), DSL.field("status"))
                .values(imie, nazwisko, pesel, data_urodzenia, adres, telefon, email, haslo_hash, haslo_salt, status).execute() == 1;

        if (!isInserted) {
            return Optional.empty();
        }

        return ctx.selectFrom("pracownicy").where("pracownicy.email = ?", email).fetchOptional();
    }
}
