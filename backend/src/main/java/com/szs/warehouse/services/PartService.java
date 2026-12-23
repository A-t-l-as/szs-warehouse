package com.szs.warehouse.services;

import java.math.BigDecimal;
import java.util.List;

import org.jooq.Record;
import org.springframework.stereotype.Service;

import com.szs.db.tables.pojos.Parts;
import com.szs.warehouse.repositories.PartRepository;
import com.szs.warehouse.exceptions.PartException;
import com.szs.warehouse.requests.PartFilter;
import com.szs.warehouse.responses.PartsWithSupplier;

@Service
public class PartService {

	private static final int DEFAULT_LIMIT = 50;
	private static final int MAX_LIMIT     = 200;

	private final PartRepository        partRepository;

	public PartService(PartRepository partRepository) {
		this.partRepository     = partRepository;
	}


	public List<Parts> getAll(PartFilter f) {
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

		return this.partRepository.findByFilter(f, limit, page);
	}

	public List<PartsWithSupplier> getAllWithSuppliers(PartFilter f) {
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

        return this.partRepository.findAllJoinSupplier();
	}


	public Parts getById(Integer id) {
		return
		this.partRepository
		.findById(id)
		.orElseThrow( () -> new PartException(id) );
	}


	public Parts getByCatalogNumber(String catalogNumber) {
		return this.partRepository
				.findByCatalogNumber(catalogNumber)
				.orElseThrow( () -> PartException.forCatalogNumber(catalogNumber) );
	}

	public List<Parts> searchByCatalogNumber(String catalogNumber) {
		return this.partRepository
				.searchByCatalogNumber(catalogNumber);
	}


	public List<Parts> searchByString(String field, String str) {
		return this.partRepository
				.searchByString(field, str);
	}

	public List<Parts> searchByInteger(String field, Integer val) {
		return this.partRepository
				.searchByInteger(field, val);
	}

    public Integer registerNewPart(Parts part) {
        Parts newPart = new Parts(part);
        newPart.setStatus(3);
        newPart.setCurrentQuantity(BigDecimal.ZERO);
        var result = this.partRepository.insert(newPart);
        if (result == null) {
            throw new PartException("Couldn't register");
        }
        return result;
    }

    public boolean updatePart(Parts part) {
        return this.partRepository.update(part.getPartId(), part);
    }
 
    public boolean archivePart(Integer id) {
        return this.partRepository.archive(id);
    }   
}
