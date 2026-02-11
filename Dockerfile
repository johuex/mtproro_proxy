FROM ubuntu:24.04 as builder
WORKDIR /src
RUN apt update && \
    apt install -y git curl build-essential libssl-dev zlib1g-dev && \
    git clone https://github.com/TelegramMessenger/MTProxy && cd MTProxy && \
    make


FROM ubuntu:24.04
RUN apt update && apt install -y curl && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/MTProxy/objs/bin/mtproto-proxy .
COPY entrypoint.sh .
RUN chmod +x ./entrypoint.sh
ENTRYPOINT ["./entrypoint.sh"]