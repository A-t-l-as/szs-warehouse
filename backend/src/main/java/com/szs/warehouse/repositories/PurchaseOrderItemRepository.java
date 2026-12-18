package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.PURCHASE_ORDER_ITEMS;

import com.szs.db.tables.pojos.PurchaseOrderItems;

@Repository
public class PurchaseOrderItemRepository {

	private final DSLContext ctx;

	public PurchaseOrderItemRepository(DSLContext ctx) {
		this.ctx = ctx;
	}


	// C
	public Integer insert(PurchaseOrderItems poi) {
		return this.ctx.insertInto(PURCHASE_ORDER_ITEMS)
				.set(PURCHASE_ORDER_ITEMS.ORDER_ID, poi.getOrderId())
				.set(PURCHASE_ORDER_ITEMS.PART_ID, poi.getPartId())
				.set(PURCHASE_ORDER_ITEMS.QUANTITY, poi.getQuantity())
				.set(PURCHASE_ORDER_ITEMS.PRIORITY, poi.getPriority())
				.returning(PURCHASE_ORDER_ITEMS.ORDER_ITEM_ID)
				.fetchOne(PURCHASE_ORDER_ITEMS.ORDER_ITEM_ID);
	}


	// R
	public Optional<PurchaseOrderItems> findById(Integer id) {
		return this.ctx.selectFrom(PURCHASE_ORDER_ITEMS)
				.where(PURCHASE_ORDER_ITEMS.ORDER_ITEM_ID.eq(id))
				.fetchOptionalInto(PurchaseOrderItems.class);
	}

	public List<PurchaseOrderItems> findAll() {
		return this.ctx.selectFrom(PURCHASE_ORDER_ITEMS).fetchInto(PurchaseOrderItems.class);
	}

	// U
	public boolean update(Integer id, PurchaseOrderItems poi) {
		return this.ctx.update(PURCHASE_ORDER_ITEMS)
				.set(PURCHASE_ORDER_ITEMS.ORDER_ID, poi.getOrderId())
				.set(PURCHASE_ORDER_ITEMS.PART_ID, poi.getPartId())
				.set(PURCHASE_ORDER_ITEMS.QUANTITY, poi.getQuantity())
				.set(PURCHASE_ORDER_ITEMS.PRIORITY, poi.getPriority())
				.where(PURCHASE_ORDER_ITEMS.ORDER_ITEM_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(PURCHASE_ORDER_ITEMS)
				.where(PURCHASE_ORDER_ITEMS.ORDER_ITEM_ID.eq(id))
				.execute() > 0;
	}


}
