package com.example.demo.services;


import com.example.demo.models.ProductEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import tools.jackson.databind.ObjectMapper;

@Service
@RequiredArgsConstructor
@Slf4j
public class ProductNotificationService {

    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ObjectMapper objectMapper;

    public void publish(ProductEvent event) {
        try {
            String payload = objectMapper.writeValueAsString(event);
            // Key = productId — guarantees all events for a product
            // go to the same partition (ordering guarantee)
            kafkaTemplate.send("product-events", event.getProductId(), payload)
                    .whenComplete((result, ex) -> {
                        if (ex != null) {
                            log.error("Failed to publish event for productId={}",
                                    event.getProductId(), ex);
                        } else {
                            log.info("Published event to partition={} offset={}",
                                    result.getRecordMetadata().partition(),
                                    result.getRecordMetadata().offset());
                        }
                    });
        } catch (Exception e) {
            throw new RuntimeException("Failed to serialise event", e);
        }
    }
}