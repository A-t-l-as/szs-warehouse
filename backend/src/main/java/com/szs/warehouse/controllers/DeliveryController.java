package com.szs.warehouse.controllers;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.szs.db.tables.pojos.Parts;
import com.szs.db.tables.pojos.PurchaseOrders;
import com.szs.warehouse.exceptions.PartException;
import com.szs.warehouse.requests.OrderSubmit;
import com.szs.warehouse.requests.OrderSubmitWithNewParts;
import com.szs.warehouse.services.OrderManagerService;
import com.szs.warehouse.services.PartService;

@RestController
@RequestMapping("/delivery")
public class DeliveryController {
    private static  final   Logger              log = LoggerFactory.getLogger(DeliveryController.class);
    private                 OrderManagerService orderManagerService;
    private                 PartService         partService;

    public DeliveryController(OrderManagerService orderManagerService, PartService partService) {
        this.orderManagerService    = orderManagerService;
        this.partService            = partService;
    }

    /**
     * Submits a new request for order. The order must contain parts that are related with the order.
     *
     * Example request
     * {
     *   "supplierId": 3,
     *   "requestedAt": "2026-12-18T10:30:00",
     *   "expectedDeliveryDate": "2026-12-25",
     *   "priority": 1,
     *   "purchasedParts": [
     *     { "partId": 17, "currentQuantity": 50 },
     *     { "partId": 42, "currentQuantity": 12 }
     *   ]
     * }
     *
     * @throws throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't insert"); Request is malformed and couldn't be submitted into database
     * @throws throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Part from the order doesn't exist"); Included part doesn't exist
     * @throws throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit"); 
     */
    @Transactional
    @PostMapping("/submit")
    public List<Parts> submitNewOrder(@RequestBody OrderSubmit order, @AuthenticationPrincipal Integer userId) {
        try {
            if (order.purchasedParts.isEmpty()) {
                log.trace("isEmpty");
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "PurchasedParts list is empty");
            }

            PurchaseOrders po = new PurchaseOrders();

            // Automatically approve the order
            po.setStatus(1);

            po.setEmployeeId(userId);
            po.setSupplierId(order.supplierId);
            po.setRequestedAt(order.requestedAt);
            po.setExpectedDeliveryDate(order.expectedDeliveryDate);

            log.trace("about to submitNewOrder");
            if (!this.orderManagerService.submitNewOrder(po, order.purchasedParts, order.priority)) {
                log.trace("!submitNewOrder");
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't insert, selected part might be archived or request is badly formated.");
            }
            return order.purchasedParts;
        } catch (PartException e) {
            log.trace(e.toString());
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Part from the order doesn't exist");
        } catch (ResponseStatusException e) {
            log.trace("rethrow");
            throw e;
        } catch (Exception e) {
            log.trace("e" + e.toString());
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit");
        }
    }
    /**
     * Submits a new request for order. The order must contain parts that are related with the order.
     *
     * Example request
     * {
     *     "supplierId": 3,
     *     "requestedAt": "2026-12-23T10:30:00",
     *     "expectedDeliveryDate": "2027-01-05",
     *     "priority": 2,
     *     "purchasedParts": [
     *         {
     *             "partId": 5,
     *             "currentQuantity": 50
     *         },
     *         {
     *             "partId": 4,
     *             "currentQuantity": 12
     *         }
     *     ],
     *     "unregisteredParts": [
     *         {
     *             "catalogNumber": "M8-BOLT-SS",
     *             "name": "Stainless Steel Bolt M8x30",
     *             "category": "Fasteners",
     *             "manufacturer": "SteelWorks",
     *             "location": "A-12-3",
     *             "currentQuantity": 50,
     *             "unit": "pcs",
     *             "minimumLevel": 100,
     *             "purchasePrice": 0.45,
     *             "salePrice": 0.90,
     *             "supplierId": 3
     *         },
     *         {
     *             "catalogNumber": "BRG-6204-ZZ",
     *             "name": "Ball Bearing 6204 ZZ",
     *             "category": "Bearings",
     *             "manufacturer": "SKF",
     *             "location": "B-03-1",
     *             "currentQuantity": 70,
     *             "unit": "pcs",
     *             "minimumLevel": 20,
     *             "purchasePrice": 8.50,
     *             "salePrice": 14.00,
     *             "supplierId": 3
     *         }
     *     ]
     * }
     *
     * @throws throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't insert"); Request is malformed and couldn't be submitted into database
     * @throws throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Part from the order doesn't exist"); Included part doesn't exist
     * @throws throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit"); 
     */
    @PostMapping("/submit/with-new-parts")
    public List<Parts> submitNewOrderWithNewParts(@RequestBody OrderSubmitWithNewParts order, @AuthenticationPrincipal Integer userId) {
        try {
            if (order.purchasedParts.isEmpty() && order.unregisteredParts.isEmpty()) {
                log.trace("isEmpty");
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "No parts");
            }

            for (Parts p : order.unregisteredParts) {
                try {
                    p.setPartId(this.partService.registerNewPart(p));
                    log.trace(p.toString());
                } catch (DuplicateKeyException e) {
                    log.trace("duplicate");
                    var duplicatedPart = this.partService.searchByString("catalog_number", p.getCatalogNumber()).getFirst();
                    if (duplicatedPart.getStatus() == 4) { // archived
                        throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Selected part is archived.");
                    }
                    duplicatedPart.setCurrentQuantity(p.getCurrentQuantity());
                    p = duplicatedPart;
                    log.trace(p.toString());
                }
                order.purchasedParts.add(p);
            }

            return this.submitNewOrder(new OrderSubmit(order), userId);
        } catch (PartException e) {
            log.trace(e.toString());
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit");
        } catch (ResponseStatusException e) {
            log.trace("rethrow: " + e.toString());
            throw e;
        } catch (Exception e) {
            log.trace("e" + e.toString());
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit");
        }
    }

    @PostMapping("/resolve-order")
    public String resolveOrder() {
        return "";
    }
}
