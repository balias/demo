package com.example.demo.consumers;

import com.example.demo.models.ProductEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.time.Duration;

@Component
@RequiredArgsConstructor
@Slf4j
public class ProductEventConsumer {

    private final StringRedisTemplate redisTemplate;
    private final ObjectMapper objectMapper;

    @KafkaListener(topics = "product-events", groupId = "product-notifications")
    public void consume(ConsumerRecord<String, String> record) {
        String productId = record.key();
        long offset = record.offset();
        int partition = record.partition();

        // Idempotency key: partition + offset uniquely identifies a Kafka message
        String idempotencyKey = "processed:event:" + partition + ":" + offset;

        // Check if already processed — handles redelivery after rebalance
        Boolean alreadyProcessed = redisTemplate.hasKey(idempotencyKey);
        if (Boolean.TRUE.equals(alreadyProcessed)) {
            log.info("Skipping duplicate event partition={} offset={}", partition, offset);
            return;
        }

        try {
            ProductEvent event = objectMapper.readValue(record.value(), ProductEvent.class);
            log.info("Processing event: type={} productId={}", event.getEventType(), productId);

            // --- your business logic goes here ---
            processEvent(event);
            // -------------------------------------

            // Mark as processed with TTL of 24 hours
            redisTemplate.opsForValue().set(idempotencyKey, "1", Duration.ofHours(24));

        } catch (Exception e) {
            log.error("Failed to process event partition={} offset={}", partition, offset, e);
            // Re-throw so Kafka retries (or sends to DLQ if configured)
            throw new RuntimeException("Event processing failed", e);
        }
    }

    private void processEvent(ProductEvent event) {
        // Simulate processing
        log.info("Event processed successfully: {}", event.getProductId());
    }
}