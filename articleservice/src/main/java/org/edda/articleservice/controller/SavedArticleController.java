package org.edda.articleservice.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bson.types.ObjectId;
import org.edda.articleservice.dto.CreateSavedArticleRequest;
import org.edda.articleservice.dto.PageResponse;
import org.edda.articleservice.dto.SavedArticleResponse;
import org.edda.articleservice.service.SavedArticleService;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/saved")
@RequiredArgsConstructor
public class SavedArticleController {

    private final SavedArticleService service;

    private ObjectId uid(Authentication a) { return new ObjectId(a.getName()); }

    @GetMapping
    public PageResponse<SavedArticleResponse> list(
            Authentication auth,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "30") int size) {
        return service.list(uid(auth), PageRequest.of(page, size,
                Sort.by(Sort.Direction.DESC, "savedAt")));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SavedArticleResponse save(
            Authentication auth,
            @Valid @RequestBody CreateSavedArticleRequest req) {
        return service.save(uid(auth), req);
    }

    @DeleteMapping("/{articleId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(Authentication auth, @PathVariable String articleId) {
        service.remove(uid(auth), articleId);
    }
}
