package com.szs.warehouse.responses;

import java.math.BigDecimal;

public class PartsWithSupplier {
    public Integer partId;
    public String catalogNumber;
    public String name;
    public String category;
    public String manufacturer;
    public String location;
    public BigDecimal currentQuantity;
    public String unit;
    public BigDecimal minimumLevel;
    public BigDecimal purchasePrice;
    public BigDecimal salePrice;
    public Integer status;
    public Integer supplierId;
    public String supplierName;
}
