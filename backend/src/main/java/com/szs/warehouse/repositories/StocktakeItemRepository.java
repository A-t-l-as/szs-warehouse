package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.STOCKTAKE_ITEMS;
import com.szs.db.tables.pojos.StocktakeItems;

@Repository
public class StocktakeItemRepository {

	private final DSLContext ctx;

	public StocktakeItemRepository(DSLContext ctx) {
		this.ctx = ctx;
	}


	// C
	public Integer insert(StocktakeItems si) {
		return this.ctx.insertInto(STOCKTAKE_ITEMS)
				.set(STOCKTAKE_ITEMS.STOCKTAKE_ID, si.getStocktakeId())
				.set(STOCKTAKE_ITEMS.PART_ID, si.getPartId())
				.set(STOCKTAKE_ITEMS.SYSTEM_QUANTITY, si.getSystemQuantity())
				.set(STOCKTAKE_ITEMS.COUNTED_QUANTITY, si.getCountedQuantity())
				.set(STOCKTAKE_ITEMS.DIFFERENCE, si.getDifference())
				.set(STOCKTAKE_ITEMS.EXPLANATION, si.getExplanation())
				.returning(STOCKTAKE_ITEMS.STOCKTAKE_ITEM_ID)
				.fetchOne(STOCKTAKE_ITEMS.STOCKTAKE_ITEM_ID);
	}


	// R
	public Optional<StocktakeItems> findById(Integer id) {
		return this.ctx.selectFrom(STOCKTAKE_ITEMS)
				.where(STOCKTAKE_ITEMS.STOCKTAKE_ITEM_ID.eq(id))
				.fetchOptionalInto(StocktakeItems.class);
	}

	public List<StocktakeItems> findAll() {
		return this.ctx.selectFrom(STOCKTAKE_ITEMS).fetchInto(StocktakeItems.class);
	}


	// U
	public boolean update(Integer id, StocktakeItems si) {
		return this.ctx.update(STOCKTAKE_ITEMS)
				.set(STOCKTAKE_ITEMS.STOCKTAKE_ID, si.getStocktakeId())
				.set(STOCKTAKE_ITEMS.PART_ID, si.getPartId())
				.set(STOCKTAKE_ITEMS.SYSTEM_QUANTITY, si.getSystemQuantity())
				.set(STOCKTAKE_ITEMS.COUNTED_QUANTITY, si.getCountedQuantity())
				.set(STOCKTAKE_ITEMS.DIFFERENCE, si.getDifference())
				.set(STOCKTAKE_ITEMS.EXPLANATION, si.getExplanation())
				.where(STOCKTAKE_ITEMS.STOCKTAKE_ITEM_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(STOCKTAKE_ITEMS)
				.where(STOCKTAKE_ITEMS.STOCKTAKE_ITEM_ID.eq(id))
				.execute() > 0;
	}

}
