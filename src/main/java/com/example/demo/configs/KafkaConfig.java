package com.example.demo.configs;

import org.apache.kafka.clients.admin.NewTopic;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.TopicBuilder;

@Configuration
public class KafkaConfig {

    @Bean
    public NewTopic productEventsTopic() {
        // 3 partitions = 3 consumers max in the group
        return TopicBuilder.name("product-events")
                .partitions(3)
                .replicas(1)
                .build();
    }
}