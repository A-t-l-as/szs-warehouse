package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.PART_ISSUE_ITEMS;

import com.szs.db.tables.pojos.PartIssueItems;

@Repository
public class PartIssueItemRepository {
	private final DSLContext ctx;

	public PartIssueItemRepository(DSLContext ctx) {
		this.ctx = ctx;
	}


	// C
	public Integer insert(PartIssueItems pii) {
		return this.ctx.insertInto(PART_ISSUE_ITEMS)
				.set(PART_ISSUE_ITEMS.ISSUE_ID, pii.getIssueId())
				.set(PART_ISSUE_ITEMS.PART_ID, pii.getPartId())
				.set(PART_ISSUE_ITEMS.QUANTITY, pii.getQuantity())
				.returning(PART_ISSUE_ITEMS.ISSUE_ITEM_ID)
				.fetchOne(PART_ISSUE_ITEMS.ISSUE_ITEM_ID);
	}


	// R
	public Optional<PartIssueItems> findById(Integer id) {
		return this.ctx.selectFrom(PART_ISSUE_ITEMS)
				.where(PART_ISSUE_ITEMS.ISSUE_ITEM_ID.eq(id))
				.fetchOptionalInto(PartIssueItems.class);
	}

	public List<PartIssueItems> findAll() {
		return this.ctx.selectFrom(PART_ISSUE_ITEMS).fetchInto(PartIssueItems.class);
	}


	// U
	public boolean update(Integer id, PartIssueItems pii) {
		return this.ctx.update(PART_ISSUE_ITEMS)
				.set(PART_ISSUE_ITEMS.ISSUE_ID, pii.getIssueId())
				.set(PART_ISSUE_ITEMS.PART_ID, pii.getPartId())
				.set(PART_ISSUE_ITEMS.QUANTITY, pii.getQuantity())
				.where(PART_ISSUE_ITEMS.ISSUE_ITEM_ID.eq(id))
				.execute() > 0;
	}



	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(PART_ISSUE_ITEMS)
				.where(PART_ISSUE_ITEMS.ISSUE_ITEM_ID.eq(id))
				.execute() > 0;
	}



}
