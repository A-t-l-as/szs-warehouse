package com.szs.warehouse.controllers;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;

import com.szs.db.tables.pojos.CzesciMaterialy;
import com.szs.warehouse.services.CzesciMaterialyService;


@RestController
@RequestMapping("/czesci")
public class CzesciMaterialyController {
	
	private final CzesciMaterialyService cmService;
	
	public CzesciMaterialyController(CzesciMaterialyService cmService) {
		this.cmService = cmService;
	}
	
	@GetMapping
	public List<CzesciMaterialy> getAll() {
		return this.cmService.getAll();
	}
	
	@GetMapping("/read/get-by/id/{id}")
	public CzesciMaterialy getById(@PathVariable Integer id) {
		return this.cmService.getById(id);
	}
	
	@GetMapping("/read/get-by/nr-katalogowy/{nrKatalogowy}")
	public CzesciMaterialy getByNrKatalogowy(@PathVariable String nrKatalogowy){
		return this.cmService.getByNrKatalogowy(nrKatalogowy);
	}
	
	
	@GetMapping("/read/search-by/nr-katalogowy/{nrKatalogowy}")
	public List<CzesciMaterialy> searchByNrKatalogowy(@PathVariable String nrKatalogowy){
		return this.cmService.searchByNrKatalogowy(nrKatalogowy);
	}
	
	
	@GetMapping("/read/search-by/nazwa/{nazwa}")
	public List<CzesciMaterialy> searchByNazwa(@PathVariable String nazwa){
		return this.searchByString("nazwa", nazwa);
	}
	
	
	@GetMapping("/read/search-by/string/{fieldName}/{str}")
	public List<CzesciMaterialy> searchByString(@PathVariable String fieldName, @PathVariable String str){
		final String fixedFieldName = fieldName.replace('-', '_');
		return this.cmService.searchByString(fixedFieldName, str);
	}
	
	
	@GetMapping("/read/search-by/integer/{fieldName}/{val}")
	public List<CzesciMaterialy> searchByString(@PathVariable String fieldName, @PathVariable Integer val){
		final String fixedFieldName = fieldName.replace('-', '_');
		return this.cmService.searchByInteger(fixedFieldName, val);
	}
	
}
