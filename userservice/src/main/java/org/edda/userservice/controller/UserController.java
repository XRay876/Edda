package org.edda.userservice.controller;

import org.bson.types.ObjectId;
import org.edda.userservice.dto.*;
import org.edda.userservice.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users/me")
@RequiredArgsConstructor
public class UserController {

    private final UserService service;

    private ObjectId uid(Authentication auth) {      
        return new ObjectId(auth.getName());        
    }

    @GetMapping
    public ResponseEntity<UserResponse> getMe(Authentication authentication) {
        return ResponseEntity.ok(service.getById(uid(authentication)));
    }

    @PutMapping
    public ResponseEntity<UserResponse> updateProfile(Authentication authentication,
                                                      @RequestBody @Valid UpdateUserRequest request) {
        return ResponseEntity.ok(service.updateProfile(uid(authentication), request));
    }

    @PutMapping("/interests")
    public ResponseEntity<UserResponse> updateInterests(Authentication authentication,
                                                        @RequestBody @Valid UpdateInterestsRequest request) {
        return ResponseEntity.ok(service.updateInterests(uid(authentication), request));
    }

    @PostMapping("/saved-articles")
    public ResponseEntity<UserResponse> addArticle(Authentication authentication,
                                                   @RequestBody @Valid SavedArticleRequest request) {
        return ResponseEntity.ok(service.addSavedArticle(uid(authentication), request));
    }

    @DeleteMapping("/saved-articles/{articleId}")
    public ResponseEntity<UserResponse> removeArticle(Authentication authentication,
                                                      @PathVariable String articleId) {
        return ResponseEntity.ok(service.removeSavedArticle(uid(authentication), articleId));
    }
}
