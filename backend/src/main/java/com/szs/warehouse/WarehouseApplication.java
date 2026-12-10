package com.szs.warehouse;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class WarehouseApplication {

    public static void main(String[] args) {
        /**
         * Connecting to the database with jOOQ
         */
        SpringApplication.run(WarehouseApplication.class, args);
    }
}
