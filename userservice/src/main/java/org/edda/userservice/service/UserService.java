package org.edda.userservice.service;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bson.types.ObjectId;
import org.edda.userservice.dto.*;
import org.edda.userservice.exception.ResourceNotFoundException;
import org.edda.userservice.model.SavedArticle;
import org.edda.userservice.model.User;
import org.edda.userservice.repository.UserRepository;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.data.mongodb.core.query.Criteria;
import org.springframework.data.mongodb.core.query.Query;
import org.springframework.data.mongodb.core.query.Update;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository repository;   // ─ только для getById
    private final MongoTemplate   mongo;       // ─ все изменения через $set / $addToSet / $pull

    /* ---------- READ ---------- */

    public UserResponse getById(ObjectId id) {
        User user = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return map(user);
    }

    /* ---------- UPDATE name / age ---------- */

    @Transactional
    public UserResponse updateProfile(ObjectId id, @Valid UpdateUserRequest req) {

        Query  q = new Query(Criteria.where("_id").is(id));
        Update u = new Update()
                .set("name", req.name())
                .set("age",  req.age());

        mongo.updateFirst(q, u, User.class);
        return map(mongo.findById(id, User.class));
    }

    /* ---------- UPDATE interests ---------- */

    @Transactional
    public UserResponse updateInterests(ObjectId id, @Valid UpdateInterestsRequest req) {

        Query  q = new Query(Criteria.where("_id").is(id));
        Update u = new Update().set("interests", req.interests());

        mongo.updateFirst(q, u, User.class);
        return map(mongo.findById(id, User.class));
    }

    /* ---------- ADD saved article ---------- */

    @Transactional
    public UserResponse addSavedArticle(ObjectId id, @Valid SavedArticleRequest req) {

        SavedArticle entry = SavedArticle.builder()
                                         .articleId(req.articleId())
                                         .savedAt(LocalDateTime.now())
                                         .build();

        Query  q = new Query(Criteria.where("_id").is(id)
                                     .and("savedArticles.articleId").ne(req.articleId())); // не дублируем
        Update u = new Update().addToSet("savedArticles", entry);

        mongo.updateFirst(q, u, User.class);
        return map(mongo.findById(id, User.class));
    }

    /* ---------- REMOVE saved article ---------- */

    @Transactional
    public UserResponse removeSavedArticle(ObjectId id, String articleId) {

        Query  q = new Query(Criteria.where("_id").is(id));
        Update u = new Update().pull("savedArticles",
                        Query.query(Criteria.where("articleId").is(articleId)).getQueryObject());

        mongo.updateFirst(q, u, User.class);
        return map(mongo.findById(id, User.class));
    }

    /* ---------- MAP helper ---------- */

    private UserResponse map(User u) {
        return new UserResponse(
                u.getId().toHexString(), u.getEmail(), u.getName(), u.getAge(),
                u.getInterests(), u.getSavedArticles(), u.getRegisteredAt());
    }
}
