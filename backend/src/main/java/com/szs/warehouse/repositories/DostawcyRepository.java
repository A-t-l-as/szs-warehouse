package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.DOSTAWCY;
import com.szs.db.tables.pojos.Dostawcy;

@Repository
public class DostawcyRepository {
	private final DSLContext ctx;
	
	public DostawcyRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	
	// C
	public Integer insert(Dostawcy d) {
		return this.ctx.insertInto(DOSTAWCY)
				.set(DOSTAWCY.NAZWA, d.getNazwa())
				.set(DOSTAWCY.NIP, d.getNip())
				.set(DOSTAWCY.ADRES, d.getAdres())
				.set(DOSTAWCY.TELEFON, d.getTelefon())
				.set(DOSTAWCY.EMAIL, d.getEmail())
				.returning(DOSTAWCY.ID_DOSTAWCY)
				.fetchOne(DOSTAWCY.ID_DOSTAWCY);
	}
	
	
	// R
	public Optional<Dostawcy> findById(Integer id) {
		return this.ctx.selectFrom(DOSTAWCY)
				.where(DOSTAWCY.ID_DOSTAWCY.eq(id))
				.fetchOptionalInto(Dostawcy.class);
	}
	
	public List<Dostawcy> findAll() {
		return this.ctx.selectFrom(DOSTAWCY).fetchInto(Dostawcy.class);
	}
		
	
	// U
	public boolean update(Integer id, Dostawcy d) {
		return this.ctx.update(DOSTAWCY)
				.set(DOSTAWCY.NAZWA, d.getNazwa())
				.set(DOSTAWCY.NIP, d.getNip())
				.set(DOSTAWCY.ADRES, d.getAdres())
				.set(DOSTAWCY.TELEFON, d.getTelefon())
				.set(DOSTAWCY.EMAIL, d.getEmail())
				.where(DOSTAWCY.ID_DOSTAWCY.eq(id))
				.execute() > 0;
				
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(DOSTAWCY)
				.where(DOSTAWCY.ID_DOSTAWCY.eq(id))
				.execute() > 0;
	}
		
	
}
