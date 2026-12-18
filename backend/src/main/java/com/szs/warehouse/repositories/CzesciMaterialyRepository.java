package com.szs.warehouse.repositories;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.jooq.Field;
import org.jooq.Record;
import org.jooq.TableField;
import org.jooq.impl.DSL;
import org.jooq.Condition;


import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.CZESCI_MATERIALY;
import com.szs.db.tables.pojos.CzesciMaterialy;
import com.szs.db.tables.records.CzesciMaterialyRecord;
import com.szs.warehouse.requests.CzesciFilter;

@Repository
public class CzesciMaterialyRepository {
	
	private final DSLContext ctx;
	
	public CzesciMaterialyRepository(DSLContext ctx) {
		this.ctx = ctx;
	}
	
	
	// C
	public Integer insert(CzesciMaterialy cm) {
		return this.ctx.insertInto(CZESCI_MATERIALY)
				.set(CZESCI_MATERIALY.NR_KATALOGOWY, cm.getNrKatalogowy())
				.set(CZESCI_MATERIALY.NAZWA, cm.getNazwa())
				.set(CZESCI_MATERIALY.KATEGORIA, cm.getKategoria())
				.set(CZESCI_MATERIALY.PRODUCENT, cm.getProducent())
				.set(CZESCI_MATERIALY.LOKALIZACJA, cm.getLokalizacja())
				.set(CZESCI_MATERIALY.ILOSC_AKTUALNA, cm.getIloscAktualna())
				.set(CZESCI_MATERIALY.JEDNOSTKA_MIARY, cm.getJednostkaMiary())
				.set(CZESCI_MATERIALY.POZIOM_MINIMALNY, cm.getPoziomMinimalny())
				.set(CZESCI_MATERIALY.CENA_ZAKUPU, cm.getCenaZakupu())
				.set(CZESCI_MATERIALY.CENA_SPRZEDAZY, cm.getCenaSprzedazy())
				.set(CZESCI_MATERIALY.ID_DOSTAWCY, cm.getIdDostawcy())
				.set(CZESCI_MATERIALY.STATUS, cm.getStatus())
				.returning(CZESCI_MATERIALY.ID_CZESCI)
				.fetchOne(CZESCI_MATERIALY.ID_CZESCI);
	}
	
	
	// R
	public Optional<CzesciMaterialy> findById(Integer id) {
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(CZESCI_MATERIALY.ID_CZESCI.eq(id))
				.fetchOptionalInto(CzesciMaterialy.class);
	}
	
	public Optional<CzesciMaterialy> findByNrKatalogowy(String nrKatalogowy) {
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(CZESCI_MATERIALY.NR_KATALOGOWY.eq(nrKatalogowy))
				.fetchOptionalInto(CzesciMaterialy.class);
	}
	
	public List<CzesciMaterialy> searchByNrKatalogowy(String nrKatalogowy) {
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(CZESCI_MATERIALY.NR_KATALOGOWY.startsWithIgnoreCase(nrKatalogowy))
				.fetchInto(CzesciMaterialy.class);
				
	}

	public List<CzesciMaterialy> searchByString(String fieldName, String str) {
		
		final Field<String> fs = CZESCI_MATERIALY.field(fieldName, String.class);
		
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(fs.startsWithIgnoreCase(str))
				.fetchInto(CzesciMaterialy.class);
	}
	
	
	public List<CzesciMaterialy> searchByInteger(String fieldName, Integer val) {
		
		final Field<Integer> fi = CZESCI_MATERIALY.field(fieldName, Integer.class);
		
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(fi.eq(val))
				.fetchInto(CzesciMaterialy.class);
	}
	
	
	public List<CzesciMaterialy> findAll() {
		return this.ctx.selectFrom(CZESCI_MATERIALY).fetchInto(CzesciMaterialy.class);
	}
	
	
	public List<CzesciMaterialy> findByFilter(CzesciFilter f, int limit, int page) {
		Condition condition = DSL.noCondition(); // condition oblicza warunek SQL 'WHERE'
		
		if(f.search() != null && !f.search().isBlank()) {
			condition = condition.and(
				CZESCI_MATERIALY.NAZWA.containsIgnoreCase(f.search())
				.or(CZESCI_MATERIALY.NR_KATALOGOWY.containsIgnoreCase(f.search())));
		}
		
		if(f.category() != null) {
			condition = condition.and(CZESCI_MATERIALY.KATEGORIA.equalIgnoreCase(f.category()));
		}
		
		if(f.manufacturer() != null) {
			condition = condition.and(CZESCI_MATERIALY.PRODUCENT.equalIgnoreCase(f.manufacturer()));
		}
		
		if(f.supplierId() != null) {
			condition = condition.and(CZESCI_MATERIALY.ID_DOSTAWCY.eq(f.supplierId()));
		}
		
		if(f.status() != null) {
			condition = condition.and(CZESCI_MATERIALY.STATUS.eq(f.status()));
		}
		
		if(Boolean.TRUE.equals(f.belowMinimum())) {
			condition = condition.and(CZESCI_MATERIALY.ILOSC_AKTUALNA.lt(CZESCI_MATERIALY.POZIOM_MINIMALNY));
		}
		
		return this.ctx.selectFrom(CZESCI_MATERIALY)
				.where(condition)
				.orderBy(CZESCI_MATERIALY.NAZWA, CZESCI_MATERIALY.ID_CZESCI)
				.limit(limit)
				.offset((page - 1) * limit)
				.fetchInto(CzesciMaterialy.class);
	}
	
	
	
	// U
	public boolean update(Integer id, CzesciMaterialy cm) {
		return this.ctx.update(CZESCI_MATERIALY)
				.set(CZESCI_MATERIALY.NR_KATALOGOWY, cm.getNrKatalogowy())
				.set(CZESCI_MATERIALY.NAZWA, cm.getNazwa())
				.set(CZESCI_MATERIALY.KATEGORIA, cm.getKategoria())
				.set(CZESCI_MATERIALY.PRODUCENT, cm.getProducent())
				.set(CZESCI_MATERIALY.LOKALIZACJA, cm.getLokalizacja())
				.set(CZESCI_MATERIALY.ILOSC_AKTUALNA, cm.getIloscAktualna())
				.set(CZESCI_MATERIALY.JEDNOSTKA_MIARY, cm.getJednostkaMiary())
				.set(CZESCI_MATERIALY.POZIOM_MINIMALNY, cm.getPoziomMinimalny())
				.set(CZESCI_MATERIALY.CENA_ZAKUPU, cm.getCenaZakupu())
				.set(CZESCI_MATERIALY.CENA_SPRZEDAZY, cm.getCenaSprzedazy())
				.set(CZESCI_MATERIALY.ID_DOSTAWCY, cm.getIdDostawcy())
				.set(CZESCI_MATERIALY.STATUS, cm.getStatus())
				.where(CZESCI_MATERIALY.ID_CZESCI.eq(id))
				.execute() > 0;
	}
	
	
	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(CZESCI_MATERIALY)
				.where(CZESCI_MATERIALY.ID_CZESCI.eq(id))
				.execute() > 0;
	}
	
	
	
}
