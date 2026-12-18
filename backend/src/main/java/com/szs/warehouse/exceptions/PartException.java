package com.szs.warehouse.exceptions;

import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.http.HttpStatus;

@ResponseStatus(HttpStatus.NOT_FOUND)
public class PartException extends RuntimeException {

	public PartException(Integer id) {
		super("Part not found with id: " + id);
	}


	public PartException(String message) {
		super(message);
	}

	static public PartException forCatalogNumber(String catalogNumber) {
		return new PartException("Part not found with catalogNumber: " + catalogNumber);
	}
}
