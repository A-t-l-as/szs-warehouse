package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.DOSTAWCY;
import static com.szs.db.Tables.INWENTARYZACJE;

import com.szs.db.tables.pojos.Dostawcy;
import com.szs.db.tables.pojos.Inwentaryzacje;

@Repository
public class InwentaryzacjeRepository {
	
	private final DSLContext ctx;
	
	public InwentaryzacjeRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	// C
	public Integer insert(Inwentaryzacje i) {
		return this.ctx.insertInto(INWENTARYZACJE)
				.set(INWENTARYZACJE.DATA, i.getData())
				.set(INWENTARYZACJE.ZAKRES, i.getZakres())
				.set(INWENTARYZACJE.ID_PRAC_ZATWIERDZAJACEGO, i.getIdPracZatwierdzajacego())
				.set(INWENTARYZACJE.STATUS, i.getStatus())
				.returning(INWENTARYZACJE.ID_INWENTARYZACJI)
				.fetchOne(INWENTARYZACJE.ID_INWENTARYZACJI);
	}	
	
	
	// R
	public Optional<Inwentaryzacje> findById(Integer id) {
		return this.ctx.selectFrom(INWENTARYZACJE)
				.where(INWENTARYZACJE.ID_INWENTARYZACJI.eq(id))
				.fetchOptionalInto(Inwentaryzacje.class);
	}
	
	public List<Inwentaryzacje> findAll() {
		return this.ctx.selectFrom(INWENTARYZACJE).fetchInto(Inwentaryzacje.class);
	}
	
	
	// U
	public boolean update(Integer id, Inwentaryzacje i) {
		return this.ctx.update(INWENTARYZACJE)
				.set(INWENTARYZACJE.DATA, i.getData())
				.set(INWENTARYZACJE.ZAKRES, i.getZakres())
				.set(INWENTARYZACJE.ID_PRAC_ZATWIERDZAJACEGO, i.getIdPracZatwierdzajacego())
				.set(INWENTARYZACJE.STATUS, i.getStatus())
				.where(INWENTARYZACJE.ID_INWENTARYZACJI.eq(id))
				.execute() > 0;
	}		
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(INWENTARYZACJE)
				.where(INWENTARYZACJE.ID_INWENTARYZACJI.eq(id))
				.execute() > 0;
	}
	
}



