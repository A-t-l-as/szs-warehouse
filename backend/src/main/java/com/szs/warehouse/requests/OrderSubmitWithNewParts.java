package com.szs.warehouse.requests;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import com.szs.db.tables.pojos.Parts;

public class OrderSubmitWithNewParts {
    public Integer          supplierId;
    public LocalDateTime    requestedAt;
    public LocalDate        expectedDeliveryDate;
    public Integer          priority;
    public List<Parts>      purchasedParts;
    public List<Parts>    unregisteredParts;
}
