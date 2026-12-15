package com.szs.warehouse.repositories;

import java.util.Date;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

@Repository
public class TokenRepository {
    private final DSLContext ctx;

    public TokenRepository(DSLContext ctx) {
        this.ctx = ctx;
    }

    public boolean insertToken(String token, String ipAddr, Integer userId, Date expireDate, Date createDate) {
        return ctx
                .insertInto(DSL.table("tokens"), DSL.field("token"), DSL.field("expire_date"),
                        DSL.field("create_date"), DSL.field("id_pracownika"), DSL.field("status"), DSL.field("ip_address"))
                .values(token, expireDate, createDate, userId, 1, ipAddr)
                .execute() == 1;
    }

    public boolean updateSessionToken(String token, String oldToken, Integer userId) {
        return ctx.update(DSL.table("tokens")).set(DSL.field("token"), token).where("id_pracownika = ? AND token = ?", userId, oldToken).execute() >= 1;
    }

    public boolean expireTokens(Integer userId) {
        return ctx.update(DSL.table("tokens")).set(DSL.field("status"), 2).where("id_pracownika = ?", userId).execute() >= 1;
    }

    public boolean deleteTokens(Integer userId) {
        return ctx.deleteFrom(DSL.table("tokens")).where("id_pracownika = ?", userId).execute() >= 1;
    }

    public Optional<Record> findToken(String token, Integer userId) {
        return ctx.selectFrom(DSL.table("tokens")).where("id_pracownika = ? AND token = ?", userId, token).fetchOptional();
    }
}
