#build
FROM ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    cmake \
    git \
    doxygen \
    graphviz \
    libcap-dev

WORKDIR /app
COPY . .

RUN make clean && make && \
    mkdir -p apps/web-app/web/docs && \
    doxygen ./Doxyfile && \
    cp -r apps/web-app/web/docs/html/* apps/web-app/web/docs/ && \
    printf '<html><body><pre>' > apps/web-app/web/docs/README.html && \
    cat README.md >> apps/web-app/web/docs/README.html && \
    printf '</pre></body></html>' >> apps/web-app/web/docs/README.html


#runtime
FROM ubuntu:22.04

WORKDIR /app

COPY --from=builder /app/build/bin/web-app ./build/bin/web-app
COPY --from=builder /app/apps/web-app/web ./apps/web-app/web
COPY --from=builder /app/data ./data

EXPOSE 8081

CMD ["./build/bin/web-app", "8081", "apps/web-app/web", "data/scenes/default.json"]