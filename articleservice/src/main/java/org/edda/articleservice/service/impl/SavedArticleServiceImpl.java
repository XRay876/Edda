package org.edda.articleservice.service.impl;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.bson.types.ObjectId;
import org.edda.articleservice.dto.CreateSavedArticleRequest;
import org.edda.articleservice.dto.PageResponse;
import org.edda.articleservice.dto.SavedArticleResponse;
import org.edda.articleservice.event.ArticleSavedEvent;
import org.edda.articleservice.event.KafkaArticleProducer;
import org.edda.articleservice.model.SavedArticle;
import org.edda.articleservice.repository.SavedArticleRepository;
import org.edda.articleservice.service.SavedArticleService;
import org.modelmapper.ModelMapper;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class SavedArticleServiceImpl implements SavedArticleService {

    private final SavedArticleRepository repo;
    private final KafkaArticleProducer producer;
    private final ModelMapper mapper;

    @Override
    public PageResponse<SavedArticleResponse> list(ObjectId uid, Pageable p) {
//        Page<SavedArticle> page = repo.findByUserId(uid, p);
//        return new PageResponse<>(
//                page.map(a -> mapper.map(a, SavedArticleResponse.class)).toList(),
//                page.getTotalElements();
        Page<SavedArticleResponse> page = repo.findByUserId(uid, p)
                .map(sa -> new SavedArticleResponse(
                        sa.getId().toHexString(),
                        sa.getArticleId(),
                        sa.getTitle(),
                        sa.getImageUrl(),
                        sa.getSavedAt()));
        return new PageResponse<>(page.toList(), page.getTotalElements());

    }

    @Override
    public SavedArticleResponse save(ObjectId uid, CreateSavedArticleRequest dto) {
        if (repo.existsByUserIdAndArticleId(uid, dto.articleId()))
            throw new IllegalStateException("already saved");

        SavedArticle entity = SavedArticle.builder()
                .userId(uid)
                .articleId(dto.articleId())
                .title(dto.title())
                .imageUrl(dto.imageUrl())
                .savedAt(LocalDateTime.now())
                .build();
        repo.save(entity);

        producer.publish(new ArticleSavedEvent(
                uid.toHexString(), dto.articleId(), entity.getSavedAt()));

        log.info("Saved article {} for user {}", dto.articleId(), uid);
//        return mapper.map(entity, SavedArticleResponse.class);
        return new SavedArticleResponse(
                entity.getId().toHexString(),
                entity.getArticleId(),
                entity.getTitle(),
                entity.getImageUrl(),
                entity.getSavedAt());
    }

    @Override
    public void remove(ObjectId uid, String articleId) {
        repo.deleteByUserIdAndArticleId(uid, articleId);
    }
}
