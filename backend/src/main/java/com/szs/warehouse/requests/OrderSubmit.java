package com.szs.warehouse.requests;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.szs.db.tables.pojos.Parts;

public class OrderSubmit {
    public Integer          supplierId;
    public LocalDateTime    requestedAt;
    public LocalDate        expectedDeliveryDate;
    public Integer          priority;
    public List<Parts>      purchasedParts;

    public OrderSubmit(OrderSubmitWithNewParts oswnp) {
        this.supplierId             = oswnp.supplierId;
        this.requestedAt            = oswnp.requestedAt;
        this.expectedDeliveryDate   = oswnp.expectedDeliveryDate;
        this.priority               = oswnp.priority;
        this.purchasedParts         = oswnp.purchasedParts;
    }

    public OrderSubmit() {
        this.supplierId             = 0;
        this.requestedAt            = LocalDateTime.now();
        this.expectedDeliveryDate   = LocalDate.now();
        this.priority               = 0;
        this.purchasedParts         = new ArrayList<>();
    }
}
