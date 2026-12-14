package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Record;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.ZAMOWIENIA_ZAKUPU;

import com.szs.db.tables.pojos.ZamowieniaZakupu;

@Repository
public class ZamowieniaZakupuRepository {
	private final DSLContext ctx;
	
	public ZamowieniaZakupuRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	// C
	public Integer insert(ZamowieniaZakupu zz) {
		return this.ctx.insertInto(ZAMOWIENIA_ZAKUPU)
				.set(ZAMOWIENIA_ZAKUPU.ID_DOSTAWCY, zz.getIdDostawcy())
				.set(ZAMOWIENIA_ZAKUPU.ID_PRACOWNIKA, zz.getIdPracownika())
				.set(ZAMOWIENIA_ZAKUPU.DATA_ZGLOSZENIA, zz.getDataZgloszenia())
				.set(ZAMOWIENIA_ZAKUPU.DATA_OCZEK_DOSTAWY, zz.getDataOczekDostawy())
				.set(ZAMOWIENIA_ZAKUPU.STATUS, zz.getStatus())
				.returning(ZAMOWIENIA_ZAKUPU.ID_ZAMOWIENIA)
				.fetchOne(ZAMOWIENIA_ZAKUPU.ID_ZAMOWIENIA);
	}
	
	// R
	public Optional<ZamowieniaZakupu> findById(Integer id) {
		return this.ctx.selectFrom(ZAMOWIENIA_ZAKUPU)
				.where(ZAMOWIENIA_ZAKUPU.ID_ZAMOWIENIA.eq(id))
				.fetchOptionalInto(ZamowieniaZakupu.class);
	}
	
	public List<ZamowieniaZakupu> findAll() {
		return this.ctx.selectFrom(ZAMOWIENIA_ZAKUPU).fetchInto(ZamowieniaZakupu.class);
	}
	
	
	// U
	public boolean update(Integer id, ZamowieniaZakupu zz) {
		return this.ctx.update(ZAMOWIENIA_ZAKUPU)
				.set(ZAMOWIENIA_ZAKUPU.ID_DOSTAWCY, zz.getIdDostawcy())
				.set(ZAMOWIENIA_ZAKUPU.ID_PRACOWNIKA, zz.getIdPracownika())
				.set(ZAMOWIENIA_ZAKUPU.DATA_ZGLOSZENIA, zz.getDataZgloszenia())
				.set(ZAMOWIENIA_ZAKUPU.DATA_OCZEK_DOSTAWY, zz.getDataOczekDostawy())
				.set(ZAMOWIENIA_ZAKUPU.STATUS, zz.getStatus())
				.where(ZAMOWIENIA_ZAKUPU.ID_ZAMOWIENIA.eq(id))
				.execute() > 0;
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(ZAMOWIENIA_ZAKUPU)
				.where(ZAMOWIENIA_ZAKUPU.ID_ZAMOWIENIA.eq(id))
				.execute() > 0;
	}
	
}
