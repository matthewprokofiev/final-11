# --- Стадия сборки ---
FROM golang:1.22-alpine AS builder

WORKDIR /app

# Сначала зависимости — для кеширования слоёв
COPY go.mod go.sum ./
RUN go mod download

# Затем исходный код
COPY . .

# Сборка статического бинарника (modernc.org/sqlite — чистый Go, CGO не нужен)
RUN CGO_ENABLED=0 GOOS=linux go build -o /parcel .

# --- Финальный образ ---
FROM alpine:3.20

WORKDIR /app

# Бинарник и база с готовой таблицей parcel
COPY --from=builder /parcel /app/parcel
COPY --from=builder /app/tracker.db /app/tracker.db

CMD ["/app/parcel"]
