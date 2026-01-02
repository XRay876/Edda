package org.edda.userservice.model;

import lombok.*;

import org.bson.types.ObjectId;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
import org.springframework.data.mongodb.core.mapping.Field;

import com.fasterxml.jackson.databind.annotation.JsonSerialize;
import com.fasterxml.jackson.databind.ser.std.ToStringSerializer;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Document("users")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User {

    @Id
    @JsonSerialize(using = ToStringSerializer.class)
    private ObjectId id;

    /* ------- поля, которыми владеет auth-service ------- */
    @Field("username")
    private String  username;

    @Field("password_hash")          // имя точно как в базе
    private String  passwordHash;

    @Field("email")
    private String  email;

    /* ------- поля, которыми владеет user-service ------- */

    private String  name;
    private Integer age;

    private List<Interest>     interests     = new ArrayList<>();
    private List<SavedArticle> savedArticles = new ArrayList<>();

    @Field("registered_at")
    private LocalDateTime registeredAt;
}