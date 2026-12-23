package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.jooq.Condition;
import org.jooq.DSLContext;
import org.jooq.Field;
import org.jooq.impl.DSL;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.PARTS;
import static com.szs.db.Tables.SUPPLIERS;

import com.szs.db.tables.pojos.Parts;
import com.szs.warehouse.requests.PartFilter;
import com.szs.warehouse.responses.PartsWithSupplier;

@Repository
public class PartRepository {

    private static final Logger log = LoggerFactory.getLogger(PartRepository.class);
	private final DSLContext ctx;

	public PartRepository(DSLContext ctx) {
		this.ctx = ctx;
	}


	// C
	public Integer insert(Parts p) {
		return this.ctx.insertInto(PARTS)
				.set(PARTS.CATALOG_NUMBER, p.getCatalogNumber())
				.set(PARTS.NAME, p.getName())
				.set(PARTS.CATEGORY, p.getCategory())
				.set(PARTS.MANUFACTURER, p.getManufacturer())
				.set(PARTS.LOCATION, p.getLocation())
				.set(PARTS.CURRENT_QUANTITY, p.getCurrentQuantity())
				.set(PARTS.UNIT, p.getUnit())
				.set(PARTS.MINIMUM_LEVEL, p.getMinimumLevel())
				.set(PARTS.PURCHASE_PRICE, p.getPurchasePrice())
				.set(PARTS.SALE_PRICE, p.getSalePrice())
				.set(PARTS.SUPPLIER_ID, p.getSupplierId())
				.set(PARTS.STATUS, p.getStatus())
				.returning(PARTS.PART_ID)
				.fetchOne(PARTS.PART_ID);
	}


	// R
	public Optional<Parts> findById(Integer id) {
		return this.ctx.selectFrom(PARTS)
				.where(PARTS.PART_ID.eq(id))
				.fetchOptionalInto(Parts.class);
	}

	public Optional<Parts> findByCatalogNumber(String catalogNumber) {
		return this.ctx.selectFrom(PARTS)
				.where(PARTS.CATALOG_NUMBER.eq(catalogNumber))
				.fetchOptionalInto(Parts.class);
	}

	public List<Parts> searchByCatalogNumber(String catalogNumber) {
		return this.ctx.selectFrom(PARTS)
				.where(PARTS.CATALOG_NUMBER.startsWithIgnoreCase(catalogNumber))
				.fetchInto(Parts.class);

	}

	public List<Parts> searchByString(String fieldName, String str) {

		final Field<String> fs = PARTS.field(fieldName, String.class);
        log.trace(fs.toString());

		return this.ctx.selectFrom(PARTS)
				.where(fs.startsWithIgnoreCase(str))
				.fetchInto(Parts.class);
	}


	public List<Parts> searchByInteger(String fieldName, Integer val) {

		final Field<Integer> fi = PARTS.field(fieldName, Integer.class);

		return this.ctx.selectFrom(PARTS)
				.where(fi.eq(val))
				.fetchInto(Parts.class);
	}


	public List<Parts> findAll() {
		return this.ctx.selectFrom(PARTS).fetchInto(Parts.class);
	}

    public List<PartsWithSupplier> findAllJoinSupplier() {
        return this.ctx.select(
	            PARTS.PART_ID,
	            PARTS.CATALOG_NUMBER,
				PARTS.NAME,
				PARTS.CATEGORY,
				PARTS.MANUFACTURER,
				PARTS.LOCATION,
				PARTS.CURRENT_QUANTITY,
				PARTS.UNIT,
				PARTS.MINIMUM_LEVEL,
				PARTS.PURCHASE_PRICE,
				PARTS.SALE_PRICE,
				PARTS.SUPPLIER_ID,
				PARTS.STATUS,
                SUPPLIERS.NAME.as("supplierName")

        ).from(PARTS).join(SUPPLIERS).on(PARTS.SUPPLIER_ID.eq(SUPPLIERS.SUPPLIER_ID))
                .fetchInto(PartsWithSupplier.class);
    }


	public List<Parts> findByFilter(PartFilter f, int limit, int page) {
		Condition condition = DSL.noCondition(); // condition builds the SQL 'WHERE' clause

		if(f.search() != null && !f.search().isBlank()) {
			condition = condition.and(
				PARTS.NAME.containsIgnoreCase(f.search())
				.or(PARTS.CATALOG_NUMBER.containsIgnoreCase(f.search())));
		}

		if(f.category() != null) {
			condition = condition.and(PARTS.CATEGORY.equalIgnoreCase(f.category()));
		}

		if(f.manufacturer() != null) {
			condition = condition.and(PARTS.MANUFACTURER.equalIgnoreCase(f.manufacturer()));
		}

		if(f.supplierId() != null) {
			condition = condition.and(PARTS.SUPPLIER_ID.eq(f.supplierId()));
		}

		if(f.status() != null) {
			condition = condition.and(PARTS.STATUS.eq(f.status()));
		}

		if(Boolean.TRUE.equals(f.belowMinimum())) {
			condition = condition.and(PARTS.CURRENT_QUANTITY.lt(PARTS.MINIMUM_LEVEL));
		}

		return this.ctx.selectFrom(PARTS)
				.where(condition)
				.orderBy(PARTS.NAME, PARTS.PART_ID)
				.limit(limit)
				.offset((page - 1) * limit)
				.fetchInto(Parts.class);
	}



	// U
	public boolean update(Integer id, Parts p) {
		return this.ctx.update(PARTS)
				.set(PARTS.CATALOG_NUMBER, p.getCatalogNumber())
				.set(PARTS.NAME, p.getName())
				.set(PARTS.CATEGORY, p.getCategory())
				.set(PARTS.MANUFACTURER, p.getManufacturer())
				.set(PARTS.LOCATION, p.getLocation())
				.set(PARTS.CURRENT_QUANTITY, p.getCurrentQuantity())
				.set(PARTS.UNIT, p.getUnit())
				.set(PARTS.MINIMUM_LEVEL, p.getMinimumLevel())
				.set(PARTS.PURCHASE_PRICE, p.getPurchasePrice())
				.set(PARTS.SALE_PRICE, p.getSalePrice())
				.set(PARTS.SUPPLIER_ID, p.getSupplierId())
				.set(PARTS.STATUS, p.getStatus())
				.where(PARTS.PART_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(PARTS)
				.where(PARTS.PART_ID.eq(id))
				.execute() > 0;
	}

	public boolean archive(Integer id) {
		return this.ctx.update(PARTS)
                .set(PARTS.STATUS, 4)
				.where(PARTS.PART_ID.eq(id))
				.execute() > 0;
	}
}
