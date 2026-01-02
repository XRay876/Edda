# # Этап сборки
# FROM golang:1.23 AS builder

# WORKDIR /app

# # Копируем go.mod и go.sum для загрузки зависимостей
# COPY go.mod go.sum ./
# RUN go mod download

# # Копируем исходный код
# COPY . .

# # Сборка приложения
# RUN go build -o summarizer cmd/summarizer/summarizer.go

# # Финальный этап
# FROM alpine:latest

# WORKDIR /app

# # Копируем бинарный файл из этапа сборки
# COPY --from=builder /app/summarizer .

# # Копируем .env файл
# EXPOSE 8088
# COPY .env .

# # Указываем команду для запуска
# RUN chmod +x /app/summarizer
# CMD ["/app/summarizer"]


# Этап сборки
FROM golang:1.23 AS builder

WORKDIR /app

# Копируем go.mod и go.sum для загрузки зависимостей
COPY go.mod go.sum ./
RUN go mod download

# Копируем исходный код
COPY . .

# Сборка приложения
RUN CGO_ENABLED=0 GOOS=linux go build -o summarizer ./cmd/summarizer
# Финальный этап
FROM alpine:latest

WORKDIR /app

# Копируем бинарный файл из этапа сборки
COPY --from=builder /app/summarizer .

# Копируем .env файл
COPY .env .

# Открываем порт
EXPOSE 8088

# Устанавливаем права и указываем команду запуска
RUN chmod +x /app/summarizer
CMD ["/app/summarizer"]
