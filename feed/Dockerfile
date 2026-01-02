FROM golang:1.24-alpine AS builder
WORKDIR /app

# загрузка зависимостей
COPY go.mod go.sum ./
RUN go mod download

# исходники + конфиг
COPY . .
# скопируем конфиг так, чтобы он лежал в /app/config.yaml
COPY configs/config.yaml ./config.yaml

# сборка
RUN go build -o feed cmd/feed/feed.go


FROM alpine:latest
WORKDIR /app

# бинарь
COPY --from=builder /app/feed .

# КОПИРУЕМ ФАЙЛ КОНФИГА
COPY --from=builder /app/config.yaml .

EXPOSE 8089
RUN chmod +x ./feed
CMD ["./feed"]
