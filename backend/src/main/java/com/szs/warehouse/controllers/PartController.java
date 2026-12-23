package com.szs.warehouse.controllers;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.szs.db.tables.pojos.Parts;
import com.szs.warehouse.services.PartService;

import com.szs.warehouse.requests.PartFilter;
import com.szs.warehouse.responses.PartsWithSupplier;

@RestController
@RequestMapping("/parts")
public class PartController {

	private final PartService partService;

	public PartController(PartService partService) {
		this.partService = partService;
	}

	@GetMapping
	public List<Parts> getAll(PartFilter f) {
	    return this.partService.getAll(f);
	}

	@GetMapping("/with-suppliers")
	public List<PartsWithSupplier> getAllWithSuppliers(PartFilter f) {
	    return this.partService.getAllWithSuppliers(f);
	}

	@GetMapping("/{id}")
	public Parts getById(@PathVariable Integer id) {
		return this.partService.getById(id);
	}

	@GetMapping("/catalog-number")
	public Parts getByCatalogNumber(@RequestParam String number){
		return this.partService.getByCatalogNumber(number);
	}


	@GetMapping("/search-by/catalog-number/{catalogNumber}")
	public List<Parts> searchByCatalogNumber(@PathVariable String catalogNumber){
		return this.partService.searchByCatalogNumber(catalogNumber);
	}


	@GetMapping("/search-by/name/{name}")
	public List<Parts> searchByName(@PathVariable String name){
		return this.searchByString("name", name);
	}


	@GetMapping("/search-by/string/{fieldName}/{str}")
	public List<Parts> searchByString(@PathVariable String fieldName, @PathVariable String str){
		final String fixedFieldName = fieldName.replace('-', '_');
		return this.partService.searchByString(fixedFieldName, str);
	}


	@GetMapping("/search-by/integer/{fieldName}/{val}")
	public List<Parts> searchByInteger(@PathVariable String fieldName, @PathVariable Integer val){
		final String fixedFieldName = fieldName.replace('-', '_');
		return this.partService.searchByInteger(fixedFieldName, val);
	}

    @PutMapping("/")
    public Parts updatePart(@RequestBody Parts part) {
        if (this.partService.updatePart(part)) {
            return part;
        }
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't update part");
    }

    @DeleteMapping ("/{id}")
    public Integer deletePart(@PathVariable Integer id) {
        if (this.partService.archivePart(id)) {
            return id;
        }
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't delete part");
    }
}
