package com.example.orderservice.controller;

import com.example.orderservice.model.Order;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    @Value("${app.version:dev}")
    private String appVersion;

    @GetMapping
    public List<Order> listOrders() {
        return List.of(
                new Order("1001", "Keyboard", 2),
                new Order("1002", "Monitor", 1)
        );
    }

    @GetMapping("/{id}")
    public Order getOrder(@PathVariable String id) {
        return new Order(id, "Sample Product", 1);
    }

    @GetMapping("/version")
    public Map<String, String> version() {
        return Map.of("service", "order-service", "version", appVersion);
    }
}
