package com.example.blog.controller;

import com.example.blog.dto.CommentRequest;
import com.example.blog.model.*;
import com.example.blog.repository.*;
import jakarta.validation.Valid;
import java.security.Principal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/posts/{postId}/comments")
public class CommentController {

    private final CommentRepository commentRepository;
    private final PostRepository postRepository;
    private final UserRepository userRepository;

    public CommentController(CommentRepository commentRepository,
                             PostRepository postRepository,
                             UserRepository userRepository) {
        this.commentRepository = commentRepository;
        this.postRepository = postRepository;
        this.userRepository = userRepository;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Comment addComment(@PathVariable Long postId,
                              @Valid @RequestBody CommentRequest request,
                              Principal principal) {
        Post post = findPost(postId);
        User author = userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED));

        Comment comment = new Comment();
        comment.setText(request.text());
        comment.setPost(post);
        comment.setAuthor(author);
        return commentRepository.save(comment);
    }

    @GetMapping
    public List<Comment> getComments(@PathVariable Long postId) {
        findPost(postId);
        return commentRepository.findByPostId(postId);
    }

    private Post findPost(Long postId) {
        return postRepository.findById(postId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Post not found"));
    }
}