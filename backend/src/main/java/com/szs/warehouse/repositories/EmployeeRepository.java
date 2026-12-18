package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

@Repository
public class EmployeeRepository {
    private final DSLContext ctx;

    public EmployeeRepository(DSLContext ctx) {
        this.ctx = ctx;
    }

    public Optional<Record> findWorkerByEmail(String email) {
        return this.ctx.selectFrom("employees").where("employees.email = ?", email).fetchOptional();
    }

    public Optional<Record> insertNewWorker(String firstName, String lastName, String pesel, LocalDate birthDate, String address,
            String phone, String email, String passwordHash, byte[] passwordSalt, Integer status) {
         boolean isInserted = ctx.insertInto(DSL.table("employees"), DSL.field("first_name"), DSL.field("last_name"), DSL.field("pesel"),
                DSL.field("birth_date"), DSL.field("address"), DSL.field("phone"), DSL.field("email"),
                DSL.field("password_hash"), DSL.field("password_salt"), DSL.field("status"))
                .values(firstName, lastName, pesel, birthDate, address, phone, email, passwordHash, passwordSalt, status).execute() == 1;

        if (!isInserted) {
            return Optional.empty();
        }

        return ctx.selectFrom("employees").where("employees.email = ?", email).fetchOptional();
    }
}
