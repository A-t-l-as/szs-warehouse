package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.PURCHASE_ORDERS;

import com.szs.db.tables.pojos.PurchaseOrders;

@Repository
public class PurchaseOrderRepository {
	private final DSLContext ctx;

	public PurchaseOrderRepository(DSLContext ctx) {
		this.ctx = ctx;
	}

	// C
	public Integer insert(PurchaseOrders po) {
		return this.ctx.insertInto(PURCHASE_ORDERS)
				.set(PURCHASE_ORDERS.SUPPLIER_ID, po.getSupplierId())
				.set(PURCHASE_ORDERS.EMPLOYEE_ID, po.getEmployeeId())
				.set(PURCHASE_ORDERS.REQUESTED_AT, po.getRequestedAt())
				.set(PURCHASE_ORDERS.EXPECTED_DELIVERY_DATE, po.getExpectedDeliveryDate())
				.set(PURCHASE_ORDERS.STATUS, po.getStatus())
				.returning(PURCHASE_ORDERS.ORDER_ID)
				.fetchOne(PURCHASE_ORDERS.ORDER_ID);
	}

	// R
	public Optional<PurchaseOrders> findById(Integer id) {
		return this.ctx.selectFrom(PURCHASE_ORDERS)
				.where(PURCHASE_ORDERS.ORDER_ID.eq(id))
				.fetchOptionalInto(PurchaseOrders.class);
	}

	public List<PurchaseOrders> findAll() {
		return this.ctx.selectFrom(PURCHASE_ORDERS).fetchInto(PurchaseOrders.class);
	}


	// U
	public boolean update(Integer id, PurchaseOrders po) {
		return this.ctx.update(PURCHASE_ORDERS)
				.set(PURCHASE_ORDERS.SUPPLIER_ID, po.getSupplierId())
				.set(PURCHASE_ORDERS.EMPLOYEE_ID, po.getEmployeeId())
				.set(PURCHASE_ORDERS.REQUESTED_AT, po.getRequestedAt())
				.set(PURCHASE_ORDERS.EXPECTED_DELIVERY_DATE, po.getExpectedDeliveryDate())
				.set(PURCHASE_ORDERS.STATUS, po.getStatus())
				.where(PURCHASE_ORDERS.ORDER_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(PURCHASE_ORDERS)
				.where(PURCHASE_ORDERS.ORDER_ID.eq(id))
				.execute() > 0;
	}

}
