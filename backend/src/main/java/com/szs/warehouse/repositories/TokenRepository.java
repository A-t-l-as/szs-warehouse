package com.szs.warehouse.repositories;

import org.jooq.DSLContext;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

@Repository
public class TokenRepository {
    private final DSLContext ctx;

    public TokenRepository(DSLContext ctx) {
        this.ctx = ctx;
    }

    public boolean insertToken(String token, Integer userId) {
        return ctx.insertInto(DSL.table("tokens"), DSL.field("token"), DSL.field("id_pracownika"), DSL.field("status"))
                .values(token, userId, 1)
                .execute() == 1;
    }

    public boolean expireTokens(Integer userId) {
        return ctx.update(DSL.table("tokens")).set(DSL.field("status"), 2).where("id_pracownika = ?", userId).execute() >= 1;
    }
}
