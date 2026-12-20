package com.szs.warehouse.controllers;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.szs.db.tables.pojos.PurchaseOrders;
import com.szs.warehouse.exceptions.PartException;
import com.szs.warehouse.requests.OrderSubmit;
import com.szs.warehouse.services.OrderManagerService;

@RestController
@RequestMapping("/delivery")
public class DeliveryController {
    private static  final   Logger              log = LoggerFactory.getLogger(DeliveryController.class);
    private                 OrderManagerService orderManagerService;

    public DeliveryController(OrderManagerService orderManagerService) {
        this.orderManagerService = orderManagerService;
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
    public String submitNewOrder(@RequestBody OrderSubmit order, @AuthenticationPrincipal Integer userId) {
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
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Couldn't insert");
            }
            return "OK";
        } catch (PartException e) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Part from the order doesn't exist");
        } catch (ResponseStatusException e) {
            log.trace("rethrow");
            throw e;
        } catch (Exception e) {
            log.trace("e");
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Couldn't submit");
        }
    }

    @PostMapping("/resolve-order")
    public String resolveOrder() {
        return "";
    }
}
