package com.szs.warehouse;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Arrays;

import org.jooq.DSLContext;
import org.jooq.SQLDialect;
import org.jooq.Select;
import org.jooq.codegen.GenerationTool;
import org.jooq.impl.DSL;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.ApplicationContext;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class WarehouseApplication {

	public static void main(String[] args) {
        /**
         * Connecting to the database with jOOQ
         * */
        try {
            var env = System.getenv();
            String userName = env.get("POSTGRES_USER");
            String password = env.get("POSTGRES_PASSWORD");
            String url = env.get("JDBC_POSTGRES_URL");
            Connection conn = DriverManager.getConnection(url, userName, password);
            DSLContext ctx = DSL.using(conn, SQLDialect.POSTGRES);

            try {
                ctx.insertInto(DSL.table("dostawcy"), DSL.field("nazwa"), DSL.field("nip"))
                    .values("Test Dostawca", "1234567890")
                    .execute();
            } catch (Exception e) {
                // TODO: handle exception
            }

            var result = ctx.selectFrom(DSL.table("dostawcy")).fetch();
            System.out.println(result);
        } catch (Exception e) {
            // TODO: handle exception
            System.out.println("on jOOQ connect: " + e.toString());
        }

		SpringApplication.run(WarehouseApplication.class, args);
	}

    @Bean
    public CommandLineRunner commandLineRunner(ApplicationContext ctx) {
      return args -> {

        System.out.println("Let's inspect the beans provided by Spring Boot:");

        String[] beanNames = ctx.getBeanDefinitionNames();
        Arrays.sort(beanNames);
        for (String beanName : beanNames) {
          System.out.println(beanName);
          break;
        }

      };
    }
}
