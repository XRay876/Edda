package org.edda.userservice.repository;

import org.edda.userservice.model.User;
import org.bson.types.ObjectId;
import org.springframework.data.mongodb.repository.MongoRepository;

public interface UserRepository extends MongoRepository<User, ObjectId> {
    boolean existsByEmail(String email);
}