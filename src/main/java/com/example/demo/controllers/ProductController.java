package com.example.demo.controllers;

import com.example.demo.models.ProductEvent;
import com.example.demo.services.ProductNotificationService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/products")
@RequiredArgsConstructor
@Slf4j
public class ProductController {

    private final ProductNotificationService notificationService;

    @PostMapping("/events")
    public ResponseEntity<Map<String, String>> publishEvent(
            @Valid @RequestBody ProductEvent event,
            HttpServletRequest request) {

        String traceId = (String) request.getAttribute("traceId");
        log.info("Received product event: type={} productId={} traceId={}",
                event.getEventType(), event.getProductId(), traceId);

       notificationService.publish(event);

        return ResponseEntity.accepted()
                .body(Map.of("status", "accepted", "traceId", traceId));
    }
}