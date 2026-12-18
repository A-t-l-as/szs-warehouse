package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.SUPPLIERS;
import com.szs.db.tables.pojos.Suppliers;

@Repository
public class SupplierRepository {
	private final DSLContext ctx;

	public SupplierRepository(DSLContext ctx) {
		this.ctx = ctx;
	}


	// C
	public Integer insert(Suppliers s) {
		return this.ctx.insertInto(SUPPLIERS)
				.set(SUPPLIERS.NAME, s.getName())
				.set(SUPPLIERS.TAX_ID, s.getTaxId())
				.set(SUPPLIERS.ADDRESS, s.getAddress())
				.set(SUPPLIERS.PHONE, s.getPhone())
				.set(SUPPLIERS.EMAIL, s.getEmail())
				.returning(SUPPLIERS.SUPPLIER_ID)
				.fetchOne(SUPPLIERS.SUPPLIER_ID);
	}


	// R
	public Optional<Suppliers> findById(Integer id) {
		return this.ctx.selectFrom(SUPPLIERS)
				.where(SUPPLIERS.SUPPLIER_ID.eq(id))
				.fetchOptionalInto(Suppliers.class);
	}

	public List<Suppliers> findAll() {
		return this.ctx.selectFrom(SUPPLIERS).fetchInto(Suppliers.class);
	}


	// U
	public boolean update(Integer id, Suppliers s) {
		return this.ctx.update(SUPPLIERS)
				.set(SUPPLIERS.NAME, s.getName())
				.set(SUPPLIERS.TAX_ID, s.getTaxId())
				.set(SUPPLIERS.ADDRESS, s.getAddress())
				.set(SUPPLIERS.PHONE, s.getPhone())
				.set(SUPPLIERS.EMAIL, s.getEmail())
				.where(SUPPLIERS.SUPPLIER_ID.eq(id))
				.execute() > 0;

	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(SUPPLIERS)
				.where(SUPPLIERS.SUPPLIER_ID.eq(id))
				.execute() > 0;
	}


}
