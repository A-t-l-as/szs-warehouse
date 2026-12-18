package com.szs.warehouse.exceptions;

import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.http.HttpStatus;

@ResponseStatus(HttpStatus.NOT_FOUND)
public class CzesciMaterialyException extends RuntimeException {
	
	public CzesciMaterialyException(Integer id) {
		super("CzesciMaterialy not found with id: " + id);
	}
	
	
	public CzesciMaterialyException(String message) {
		super(message);
	}
	
	static public CzesciMaterialyException createCMEForNrKatalogowy(String nrKatalogowy) {
		return new CzesciMaterialyException("CzesciMaterialy not found with nrKatalogowy: " + nrKatalogowy);
	}
}
