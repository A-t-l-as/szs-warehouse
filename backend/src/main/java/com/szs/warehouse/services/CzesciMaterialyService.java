package com.szs.warehouse.services;

import java.util.List;

import org.springframework.stereotype.Service;

import com.szs.db.tables.pojos.CzesciMaterialy;
import com.szs.warehouse.repositories.CzesciMaterialyRepository;


@Service
public class CzesciMaterialyService {
	
	private final CzesciMaterialyRepository cmRepository;
	
	public CzesciMaterialyService(CzesciMaterialyRepository cmRepository) {
		this.cmRepository = cmRepository;
	}
	
	
	public List<CzesciMaterialy> getAll() {
		return this.cmRepository.findAll();
	}
	
	
}
