package com.szs.warehouse.requests;

public record PartFilter (
	String search,
	String category,
	String manufacturer,
	Integer supplierId,
	Integer status,
	Boolean belowMinimum,
	Integer page,
	Integer limit
)
{}
