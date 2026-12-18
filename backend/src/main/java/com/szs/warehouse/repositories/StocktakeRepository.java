package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.STOCKTAKES;

import com.szs.db.tables.pojos.Stocktakes;

@Repository
public class StocktakeRepository {

	private final DSLContext ctx;

	public StocktakeRepository(DSLContext ctx) {
		this.ctx = ctx;
	}

	// C
	public Integer insert(Stocktakes s) {
		return this.ctx.insertInto(STOCKTAKES)
				.set(STOCKTAKES.STOCKTAKE_DATE, s.getStocktakeDate())
				.set(STOCKTAKES.SCOPE, s.getScope())
				.set(STOCKTAKES.APPROVER_ID, s.getApproverId())
				.set(STOCKTAKES.STATUS, s.getStatus())
				.returning(STOCKTAKES.STOCKTAKE_ID)
				.fetchOne(STOCKTAKES.STOCKTAKE_ID);
	}


	// R
	public Optional<Stocktakes> findById(Integer id) {
		return this.ctx.selectFrom(STOCKTAKES)
				.where(STOCKTAKES.STOCKTAKE_ID.eq(id))
				.fetchOptionalInto(Stocktakes.class);
	}

	public List<Stocktakes> findAll() {
		return this.ctx.selectFrom(STOCKTAKES).fetchInto(Stocktakes.class);
	}


	// U
	public boolean update(Integer id, Stocktakes s) {
		return this.ctx.update(STOCKTAKES)
				.set(STOCKTAKES.STOCKTAKE_DATE, s.getStocktakeDate())
				.set(STOCKTAKES.SCOPE, s.getScope())
				.set(STOCKTAKES.APPROVER_ID, s.getApproverId())
				.set(STOCKTAKES.STATUS, s.getStatus())
				.where(STOCKTAKES.STOCKTAKE_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(STOCKTAKES)
				.where(STOCKTAKES.STOCKTAKE_ID.eq(id))
				.execute() > 0;
	}

}
