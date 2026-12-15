package com.szs.warehouse.controllers;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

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
	
	
}
