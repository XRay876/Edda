# Stage 1: сборка приложения
FROM golang:1.23-alpine AS builder
WORKDIR /app

# Копирование зависимостей и .env (если он нужен для сборки или тестов)
COPY go.mod go.sum ./
RUN go mod download

# Копирование исходного кода
COPY . .

# Вывод списка файлов для проверки (опционально)
RUN ls -lah

# Сборка приложения (статически слинкованный бинарник)
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o sso-app ./cmd/app/main.go

# Stage 2: минимальный образ для запуска
FROM alpine:latest
RUN apk --no-cache add ca-certificates

WORKDIR /app

# Копирование скомпилированного приложения из сборочного образа
COPY --from=builder /app/sso-app .

# Копирование файла .env из контекста сборки в финальный образ
COPY .env .

EXPOSE 8080

# Запуск приложения
CMD ["./sso-app"]
