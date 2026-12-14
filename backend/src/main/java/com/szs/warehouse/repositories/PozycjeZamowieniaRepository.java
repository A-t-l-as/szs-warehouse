package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.POZYCJE_ZAMOWIENIA;

import com.szs.db.tables.pojos.PozycjeZamowienia;

@Repository
public class PozycjeZamowieniaRepository {
	
	private final DSLContext ctx;
	
	public PozycjeZamowieniaRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	
	// C
	public Integer insert(PozycjeZamowienia pz) {
		return this.ctx.insertInto(POZYCJE_ZAMOWIENIA)
				.set(POZYCJE_ZAMOWIENIA.ID_ZAMOWIENIA, pz.getIdZamowienia())
				.set(POZYCJE_ZAMOWIENIA.ID_CZESCI, pz.getIdCzesci())	
				.set(POZYCJE_ZAMOWIENIA.ILOSC_ZAMAWIANIA, pz.getIloscZamawiania())	
				.set(POZYCJE_ZAMOWIENIA.PRIORYTET, pz.getPriorytet())	
				.returning(POZYCJE_ZAMOWIENIA.ID_POZ_ZAM)
				.fetchOne(POZYCJE_ZAMOWIENIA.ID_POZ_ZAM);
	}
	
	
	// R
	public Optional<PozycjeZamowienia> findById(Integer id) {
		return this.ctx.selectFrom(POZYCJE_ZAMOWIENIA)
				.where(POZYCJE_ZAMOWIENIA.ID_POZ_ZAM.eq(id))
				.fetchOptionalInto(PozycjeZamowienia.class);
	}
	
	public List<PozycjeZamowienia> findAll() {
		return this.ctx.selectFrom(POZYCJE_ZAMOWIENIA).fetchInto(PozycjeZamowienia.class);
	}
	
	// U
	public boolean update(Integer id, PozycjeZamowienia pz) {
		return this.ctx.update(POZYCJE_ZAMOWIENIA)
				.set(POZYCJE_ZAMOWIENIA.ID_ZAMOWIENIA, pz.getIdZamowienia())
				.set(POZYCJE_ZAMOWIENIA.ID_CZESCI, pz.getIdCzesci())	
				.set(POZYCJE_ZAMOWIENIA.ILOSC_ZAMAWIANIA, pz.getIloscZamawiania())	
				.set(POZYCJE_ZAMOWIENIA.PRIORYTET, pz.getPriorytet())	
				.where(POZYCJE_ZAMOWIENIA.ID_POZ_ZAM.eq(id))
				.execute() > 0;
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(POZYCJE_ZAMOWIENIA)
				.where(POZYCJE_ZAMOWIENIA.ID_POZ_ZAM.eq(id))
				.execute() > 0;
	}
	
	
}
