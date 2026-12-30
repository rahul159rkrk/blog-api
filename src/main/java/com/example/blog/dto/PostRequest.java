package com.example.blog.dto;

import jakarta.validation.constraints.*;

public record PostRequest(
        @NotBlank(message = "Title zaroori hai")
        @Size(max = 255, message = "Title 255 characters tak rakho")
        String title,

        @NotBlank(message = "Content zaroori hai")
        @Size(max = 5000, message = "Content 5000 characters tak rakho")
        String content) {
}