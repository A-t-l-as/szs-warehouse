package com.szs.warehouse.services;

import java.util.List;

import com.szs.db.tables.pojos.PurchaseOrderItems;
import com.szs.db.tables.pojos.Parts;
import com.szs.db.tables.pojos.PurchaseOrders;
import com.szs.warehouse.repositories.PurchaseOrderRepository;
import com.szs.warehouse.exceptions.PartException;
import com.szs.warehouse.repositories.PartRepository;
import com.szs.warehouse.repositories.PurchaseOrderItemRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service 
public class OrderManagerService {
    private PurchaseOrderRepository orderRepository;
    private PartRepository partRepository; 
    private PurchaseOrderItemRepository purchaseOrderItemRepository;

    public OrderManagerService(PurchaseOrderRepository orderRepository, PartRepository partRepository, PurchaseOrderItemRepository purchaseOrderItemRepository) {
        this.orderRepository                = orderRepository;
        this.partRepository                 = partRepository;
        this.purchaseOrderItemRepository    = purchaseOrderItemRepository;
    }

    @Transactional  
    public boolean submitNewOrder(PurchaseOrders order, List<Parts> parts, Integer prio) {
        Integer orderId = this.orderRepository.insert(order);
        if (orderId == null) {
            return false;
        }
        for (Parts part : parts) {
            var partOpt = this.partRepository.findById(part.getPartId());
            if (partOpt.isEmpty()) {
                throw new PartException(part.getPartId());
            }
            if (partOpt.get().getStatus() == 4) {   // archived
                return false;
            }

            PurchaseOrderItems poi = new PurchaseOrderItems();
            poi.setOrderId(orderId);
            poi.setPartId(part.getPartId());
            poi.setQuantity(part.getCurrentQuantity());
            poi.setPriority(prio);

            try {
                if (this.purchaseOrderItemRepository.insert(poi) == null) {
                    return false;
                }
            } catch (Exception e) {
                return false;
            }
        }
        return true;
    }
}
