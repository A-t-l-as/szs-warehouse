package com.szs.warehouse.services;

import java.util.List;

import org.springframework.stereotype.Service;

import com.szs.db.tables.pojos.CzesciMaterialy;
import com.szs.warehouse.repositories.CzesciMaterialyRepository;

import com.szs.warehouse.exceptions.CzesciMaterialyException;
import com.szs.warehouse.requests.CzesciFilter;

@Service
public class CzesciMaterialyService {
	
	private static final int DEFAULT_LIMIT = 50;
	private static final int MAX_LIMIT     = 200;
	
	private final CzesciMaterialyRepository cmRepository;
	
	public CzesciMaterialyService(CzesciMaterialyRepository cmRepository) {
		this.cmRepository = cmRepository;
	}
	
	
	//public List<CzesciMaterialy> getAll() {
	//	return this.cmRepository.findAll();
	//}
	
	public List<CzesciMaterialy> getAll(CzesciFilter f) {
		int limit = (f.limit() == null) ? DEFAULT_LIMIT : f.limit();
		int page  = (f.page()  == null) ? 1 : f.page();
		
		if(limit < 1 || limit > MAX_LIMIT) {
			throw 
			new 
			IllegalArgumentException("Limit must be within the range of 1-" + MAX_LIMIT);
		}
	    if (page < 1) {
	        throw new IllegalArgumentException("Page must be 1 or greater");
	    }
		
		return this.cmRepository.findByFilter(f, limit, page);
	}
	
	
	public CzesciMaterialy getById(Integer id) {
		return 
		this.cmRepository
		.findById(id)
		.orElseThrow( () -> new CzesciMaterialyException(id) );
	}
	
	
	public CzesciMaterialy getByNrKatalogowy(String nrKatalogowy) {
		return this.cmRepository
				.findByNrKatalogowy(nrKatalogowy)
				.orElseThrow( () -> CzesciMaterialyException.createCMEForNrKatalogowy(nrKatalogowy) );
	}
	
	public List<CzesciMaterialy> searchByNrKatalogowy(String nrKatalogowy) {
		return this.cmRepository
				.searchByNrKatalogowy(nrKatalogowy);
	}

	
	public List<CzesciMaterialy> searchByString(String field, String str) {
		return this.cmRepository
				.searchByString(field, str);
	}
	
	public List<CzesciMaterialy> searchByInteger(String field, Integer val) {
		return this.cmRepository
				.searchByInteger(field, val);
	}
	
	

	
	
}
