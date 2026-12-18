package com.szs.warehouse.repositories;

import java.util.List;
import java.util.Optional;

import org.jooq.DSLContext;
import org.springframework.stereotype.Repository;

import static com.szs.db.Tables.PART_ISSUES;
import com.szs.db.tables.pojos.PartIssues;

@Repository
public class PartIssueRepository {

	private final DSLContext ctx;

	public PartIssueRepository(DSLContext ctx) {
		this.ctx = ctx;
	}

	// C
	public Integer insert(PartIssues pi) {
		return this.ctx.insertInto(PART_ISSUES)
				.set(PART_ISSUES.SERVICE_ORDER_ID, pi.getServiceOrderId())
				.set(PART_ISSUES.RECIPIENT_EMPLOYEE_ID, pi.getRecipientEmployeeId())
				.set(PART_ISSUES.STOREKEEPER_ID, pi.getStorekeeperId())
				.set(PART_ISSUES.ISSUED_AT, pi.getIssuedAt())
				.set(PART_ISSUES.ISSUE_TYPE, pi.getIssueType())
				.set(PART_ISSUES.STATUS, pi.getStatus())
				.set(PART_ISSUES.NOTES, pi.getNotes())
				.returning(PART_ISSUES.ISSUE_ID)
				.fetchOne(PART_ISSUES.ISSUE_ID);
	}



	// R
	public Optional<PartIssues> findById(Integer id) {
		return this.ctx.selectFrom(PART_ISSUES)
				.where(PART_ISSUES.ISSUE_ID.eq(id))
				.fetchOptionalInto(PartIssues.class);
	}

	public List<PartIssues> findAll() {
		return this.ctx.selectFrom(PART_ISSUES).fetchInto(PartIssues.class);
	}


	// U
	public boolean update(Integer id, PartIssues pi) {
		return this.ctx.update(PART_ISSUES)
				.set(PART_ISSUES.SERVICE_ORDER_ID, pi.getServiceOrderId())
				.set(PART_ISSUES.RECIPIENT_EMPLOYEE_ID, pi.getRecipientEmployeeId())
				.set(PART_ISSUES.STOREKEEPER_ID, pi.getStorekeeperId())
				.set(PART_ISSUES.ISSUED_AT, pi.getIssuedAt())
				.set(PART_ISSUES.ISSUE_TYPE, pi.getIssueType())
				.set(PART_ISSUES.STATUS, pi.getStatus())
				.set(PART_ISSUES.NOTES, pi.getNotes())
				.where(PART_ISSUES.ISSUE_ID.eq(id))
				.execute() > 0;
	}


	// D
	public boolean delete(Integer id) {
		return this.ctx.deleteFrom(PART_ISSUES)
				.where(PART_ISSUES.ISSUE_ID.eq(id))
				.execute() > 0;
	}

}
