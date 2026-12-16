package com.szs.warehouse.services;

import java.util.List;

import org.springframework.stereotype.Service;

import com.szs.db.tables.pojos.CzesciMaterialy;
import com.szs.warehouse.repositories.CzesciMaterialyRepository;

import com.szs.warehouse.exceptions.CzesciMaterialyException;

@Service
public class CzesciMaterialyService {
	
	private final CzesciMaterialyRepository cmRepository;
	
	public CzesciMaterialyService(CzesciMaterialyRepository cmRepository) {
		this.cmRepository = cmRepository;
	}
	
	
	public List<CzesciMaterialy> getAll() {
		return this.cmRepository.findAll();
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
