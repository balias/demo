package com.example.demo.models;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;

import java.util.Map;

@Data
@Builder
@AllArgsConstructor
public class ProductEvent {

    @NotBlank(message = "productId must not be blank")
    private String productId;

    @NotBlank(message = "eventType must not be blank")
    private String eventType;   // e.g. PRICE_UPDATED, STOCK_CHANGED

    @NotNull(message = "payload must not be null")
    private Map<String, Object> payload;
}