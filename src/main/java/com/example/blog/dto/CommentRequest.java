package com.example.blog.dto;

import jakarta.validation.constraints.*;

public record CommentRequest(
        @NotBlank(message = "Comment khali nahi ho sakta")
        @Size(max = 1000, message = "Comment 1000 characters tak rakho")
        String text) {
}