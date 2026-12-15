package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.POZYCJE_WYDANIA;

import com.szs.db.tables.pojos.PozycjeWydania;

@Repository
public class PozycjeWydaniaRepository {
	private final DSLContext ctx;
	
	public PozycjeWydaniaRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	
	// C
	public Integer insert(PozycjeWydania pw) {
		return this.ctx.insertInto(POZYCJE_WYDANIA)
				.set(POZYCJE_WYDANIA.ID_WYDANIA, pw.getIdWydania())
				.set(POZYCJE_WYDANIA.ID_CZESCI, pw.getIdCzesci())
				.set(POZYCJE_WYDANIA.ILOSC, pw.getIlosc())
				.returning(POZYCJE_WYDANIA.ID_POZ_WYDANIA)
				.fetchOne(POZYCJE_WYDANIA.ID_POZ_WYDANIA);
	}	
	
	
	// R
	public Optional<PozycjeWydania> findById(Integer id) {
		return this.ctx.selectFrom(POZYCJE_WYDANIA)
				.where(POZYCJE_WYDANIA.ID_POZ_WYDANIA.eq(id))
				.fetchOptionalInto(PozycjeWydania.class);
	}
	
	public List<PozycjeWydania> findAll() {
		return this.ctx.selectFrom(POZYCJE_WYDANIA).fetchInto(PozycjeWydania.class);
	}
		
	
	// U
	public boolean update(Integer id, PozycjeWydania pw) {
		return this.ctx.update(POZYCJE_WYDANIA)
				.set(POZYCJE_WYDANIA.ID_WYDANIA, pw.getIdWydania())
				.set(POZYCJE_WYDANIA.ID_CZESCI, pw.getIdCzesci())
				.set(POZYCJE_WYDANIA.ILOSC, pw.getIlosc())
				.where(POZYCJE_WYDANIA.ID_POZ_WYDANIA.eq(id))
				.execute() > 0;
	}	
		
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(POZYCJE_WYDANIA)
				.where(POZYCJE_WYDANIA.ID_POZ_WYDANIA.eq(id))
				.execute() > 0;
	}	
	
	
	
}
