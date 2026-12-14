package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.POZYCJE_INWENTARYZACJI;
import com.szs.db.tables.pojos.PozycjeInwentaryzacji;

@Repository
public class PozycjeInwentaryzacjiRepository {
	
	private final DSLContext ctx;
	
	public PozycjeInwentaryzacjiRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	
	// C
	public Integer insert(PozycjeInwentaryzacji pi) {
		return this.ctx.insertInto(POZYCJE_INWENTARYZACJI)
				.set(POZYCJE_INWENTARYZACJI.ID_INWENTARYZACJI, pi.getIdInwentaryzacji())
				.set(POZYCJE_INWENTARYZACJI.ID_CZESCI, pi.getIdCzesci())
				.set(POZYCJE_INWENTARYZACJI.ILOSC_SYSTEMOWA, pi.getIloscSystemowa())
				.set(POZYCJE_INWENTARYZACJI.ILOSC_RZECZYWISTA, pi.getIloscRzeczywista())
				.set(POZYCJE_INWENTARYZACJI.ROZNICA, pi.getRoznica())
				.set(POZYCJE_INWENTARYZACJI.WYJASNIENIE, pi.getWyjasnienie())
				.returning(POZYCJE_INWENTARYZACJI.ID_POZ_INW)
				.fetchOne(POZYCJE_INWENTARYZACJI.ID_POZ_INW);
	}
	
	
	// R
	public Optional<PozycjeInwentaryzacji> findById(Integer id) {
		return this.ctx.selectFrom(POZYCJE_INWENTARYZACJI)
				.where(POZYCJE_INWENTARYZACJI.ID_INWENTARYZACJI.eq(id))
				.fetchOptionalInto(PozycjeInwentaryzacji.class);
	}
	
	public List<PozycjeInwentaryzacji> findAll() {
		return this.ctx.selectFrom(POZYCJE_INWENTARYZACJI).fetchInto(PozycjeInwentaryzacji.class);
	}
	
	
	// U
	public boolean update(Integer id, PozycjeInwentaryzacji pi) {
		return this.ctx.update(POZYCJE_INWENTARYZACJI)
				.set(POZYCJE_INWENTARYZACJI.ID_INWENTARYZACJI, pi.getIdInwentaryzacji())
				.set(POZYCJE_INWENTARYZACJI.ID_CZESCI, pi.getIdCzesci())
				.set(POZYCJE_INWENTARYZACJI.ILOSC_SYSTEMOWA, pi.getIloscSystemowa())
				.set(POZYCJE_INWENTARYZACJI.ILOSC_RZECZYWISTA, pi.getIloscRzeczywista())
				.set(POZYCJE_INWENTARYZACJI.ROZNICA, pi.getRoznica())
				.set(POZYCJE_INWENTARYZACJI.WYJASNIENIE, pi.getWyjasnienie())
				.where(POZYCJE_INWENTARYZACJI.ID_POZ_INW.eq(id))
				.execute() > 0;
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(POZYCJE_INWENTARYZACJI)
				.where(POZYCJE_INWENTARYZACJI.ID_POZ_INW.eq(id))
				.execute() > 0;
	}	
	
}
