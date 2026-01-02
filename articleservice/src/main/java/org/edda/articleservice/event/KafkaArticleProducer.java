package org.edda.articleservice.event;

import lombok.RequiredArgsConstructor;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class KafkaArticleProducer {

    private final KafkaTemplate<String, ArticleSavedEvent> template;

    public void publish(ArticleSavedEvent event) {
        template.send("edda.article.saved", event.getUserId(), event);
    }
}
