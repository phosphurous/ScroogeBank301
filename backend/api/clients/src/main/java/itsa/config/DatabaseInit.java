package itsa.config;

import itsa.Client;
import itsa.Account;
import itsa.ClientRepository;
import itsa.AccountRepository;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDate;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@Configuration
public class DatabaseInit {

        @Bean
        CommandLineRunner initDatabase(ClientRepository clientRepo, AccountRepository accountRepo) {
                return args -> {
                        // Create clients
                        Client c1 = new Client(
                                        "0b726673-2b6e-43bf-bd3f-a0869373121f", "John", "Smith",
                                        new Date(90, 6, 15),
                                        "Male", "john.smith@example.com",
                                        "+65", "12345678", "123 Main St", "New York", "NY", "USA", "10001");

                        Client c2 = new Client(
                                        "a9003bef-4d48-4603-ae7d-e29dbe1cbf33", "Emily", "Johnson",
                                        new Date(85, 2, 20),
                                        "Female", "emily.johnson@example.com",
                                        "+65", "87654321", "456 Oak Avenue", "Los Angeles", "CA", "USA", "90001");

                        Client c3 = new Client(
                                        UUID.randomUUID().toString(), "Michael", "Williams",
                                        new Date(95, 10, 5),
                                        "Male", "michael.williams@example.com",
                                        "+65", "98765432", "789 Pine Road", "Chicago", "IL", "USA", "60601");

                        Client c4 = new Client(
                                        UUID.randomUUID().toString(), "Sarah", "Lee",
                                        new Date(92, 3, 12),
                                        "Female", "sarah.lee@example.com",
                                        "+65", "11223344", "321 Maple St", "Houston", "TX", "USA", "77001");

                        Client c5 = new Client(
                                        UUID.randomUUID().toString(), "David", "Brown",
                                        new Date(88, 7, 25),
                                        "Male", "david.brown@example.com",
                                        "+65", "22334455", "654 Cedar Ave", "Phoenix", "AZ", "USA", "85001");

                        Client c6 = new Client(
                                        UUID.randomUUID().toString(), "Jessica", "Davis",
                                        new Date(93, 11, 30),
                                        "Female", "jessica.davis@example.com",
                                        "+65", "33445566", "987 Spruce Blvd", "Philadelphia", "PA", "USA", "19101");

                        Client c7 = new Client(
                                        UUID.randomUUID().toString(), "Daniel", "Martinez",
                                        new Date(87, 5, 18),
                                        "Male", "daniel.martinez@example.com",
                                        "+65", "44556677", "246 Birch Lane", "San Antonio", "TX", "USA", "78201");

                        Client c8 = new Client(
                                        UUID.randomUUID().toString(), "Ashley", "Garcia",
                                        new Date(91, 8, 9),
                                        "Female", "ashley.garcia@example.com",
                                        "+65", "55667788", "135 Willow Dr", "San Diego", "CA", "USA", "92101");

                        Client c9 = new Client(
                                        UUID.randomUUID().toString(), "Matthew", "Rodriguez",
                                        new Date(89, 1, 22),
                                        "Male", "matthew.rodriguez@example.com",
                                        "+65", "66778899", "753 Aspen Ct", "Dallas", "TX", "USA", "75201");

                        Client c10 = new Client(
                                        UUID.randomUUID().toString(), "Olivia", "Hernandez",
                                        new Date(94, 4, 17),
                                        "Female", "olivia.hernandez@example.com",
                                        "+65", "77889900", "369 Poplar St", "San Jose", "CA", "USA", "95101");

                        Client c11 = new Client(
                                        UUID.randomUUID().toString(), "James", "Lopez",
                                        new Date(86, 9, 3),
                                        "Male", "james.lopez@example.com",
                                        "+65", "88990011", "852 Chestnut Ave", "Austin", "TX", "USA", "73301");

                        // Create accounts
                        Account a1 = new Account("73aa81c1-8ac0-4359-9415-2a9cbf6e45f2",
                                        "Savings", "Active",
                                        LocalDate.of(2020, 1, 15),
                                        1000.0, "SGD", "BR001");
                        Account a2 = new Account(UUID.randomUUID().toString(),
                                        "Checking", "Active",
                                        LocalDate.of(2021, 6, 10),
                                        500.0, "SGD", "BR002");
                        Account a3 = new Account(UUID.randomUUID().toString(),
                                        "Business", "Pending",
                                        LocalDate.of(2022, 3, 5),
                                        2000.0, "SGD", "BR003");
                        Account a4 = new Account(UUID.randomUUID().toString(),
                                        "Investment", "Active",
                                        LocalDate.of(2023, 2, 20),
                                        15000.0, "SGD", "BR004");
                        Account a5 = new Account(UUID.randomUUID().toString(),
                                        "Student", "Active",
                                        LocalDate.of(2021, 9, 1),
                                        300.0, "SGD", "BR005");
                        Account a6 = new Account(UUID.randomUUID().toString(),
                                        "Joint", "Inactive",
                                        LocalDate.of(2019, 12, 25),
                                        5000.0, "SGD", "BR006");
                        Account a7 = new Account("0b726673-2b6e-43bf-bd3f-a0869373121f",
                                        "Joint", "Inactive",
                                        LocalDate.of(2019, 12, 25),
                                        5000.0, "SGD", "BR006");

                        // Link accounts to client
                        c1.addAccount(a1);
                        c1.addAccount(a2);
                        c1.addAccount(a3);
                        c1.addAccount(a4);
                        c1.addAccount(a5);
                        c1.addAccount(a6);
                        c2.addAccount(a7);

                        // Save to DB
                        clientRepo.saveAll(List.of(c1,c2,c3,c4,c5,c6,c7,c8,c9,c10,c11)); // Cascade saves accounts
                        System.out.println("Sample data initialised into Postgres");
                };
        }
}
