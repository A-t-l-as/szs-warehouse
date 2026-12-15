package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.WYDANIA_CZESCI;
import com.szs.db.tables.pojos.WydaniaCzesci;

@Repository
public class WydaniaCzesciRepository {
	
	private final DSLContext ctx;
	
	public WydaniaCzesciRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	// C
	public Integer insert(WydaniaCzesci wd) {
		return this.ctx.insertInto(WYDANIA_CZESCI)
				.set(WYDANIA_CZESCI.ID_ZLECENIA, wd.getIdZlecenia())
				.set(WYDANIA_CZESCI.ID_PRAC_ODBIORCA, wd.getIdPracOdbiorca())	
				.set(WYDANIA_CZESCI.ID_MAGAZYNIERA, wd.getIdMagazyniera())	
				.set(WYDANIA_CZESCI.DATA_WYDANIA, wd.getDataWydania())	
				.set(WYDANIA_CZESCI.TYP_WYDANIA, wd.getTypWydania())
				.set(WYDANIA_CZESCI.STATUS, wd.getStatus())	
				.set(WYDANIA_CZESCI.UWAGI, wd.getUwagi())
				.returning(WYDANIA_CZESCI.ID_WYDANIA)
				.fetchOne(WYDANIA_CZESCI.ID_WYDANIA);
	}
	
	
	
	// R
	public Optional<WydaniaCzesci> findById(Integer id) {
		return this.ctx.selectFrom(WYDANIA_CZESCI)
				.where(WYDANIA_CZESCI.ID_WYDANIA.eq(id))
				.fetchOptionalInto(WydaniaCzesci.class);
	}
	
	public List<WydaniaCzesci> findAll() {
		return this.ctx.selectFrom(WYDANIA_CZESCI).fetchInto(WydaniaCzesci.class);
	}
	
	
	// U
	public boolean update(Integer id, WydaniaCzesci wd) {
		return this.ctx.update(WYDANIA_CZESCI)
				.set(WYDANIA_CZESCI.ID_ZLECENIA, wd.getIdZlecenia())
				.set(WYDANIA_CZESCI.ID_PRAC_ODBIORCA, wd.getIdPracOdbiorca())	
				.set(WYDANIA_CZESCI.ID_MAGAZYNIERA, wd.getIdMagazyniera())	
				.set(WYDANIA_CZESCI.DATA_WYDANIA, wd.getDataWydania())	
				.set(WYDANIA_CZESCI.TYP_WYDANIA, wd.getTypWydania())
				.set(WYDANIA_CZESCI.STATUS, wd.getStatus())	
				.set(WYDANIA_CZESCI.UWAGI, wd.getUwagi())
				.where(WYDANIA_CZESCI.ID_WYDANIA.eq(id))
				.execute() > 0;
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(WYDANIA_CZESCI)
				.where(WYDANIA_CZESCI.ID_WYDANIA.eq(id))
				.execute() > 0;
	}
	
}


