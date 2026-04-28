FROM golang:1.23-alpine AS builder
RUN apk add --no-cache git
RUN go install github.com/jpillora/chisel@v1.9.1

FROM alpine:latest
RUN apk --no-cache add ca-certificates
COPY --from=builder /go/bin/chisel /usr/local/bin/chisel
EXPOSE 8080 9100
ENTRYPOINT ["chisel"]