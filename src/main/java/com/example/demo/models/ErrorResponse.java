package com.example.demo.models;

import lombok.Builder;
import lombok.Data;

import java.time.Instant;

@Data
@Builder
public class ErrorResponse {
    private String errorCode;
    private String message;
    private String traceId;
    private Instant timestamp;
}