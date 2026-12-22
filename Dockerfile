# Stage 1: Build the application
FROM rust:bookworm@sha256:ee8a3230f0354f37138a93947f3e75893448215e160623e125340aa2da114b1d AS builder

RUN USER=root cargo new --bin app
WORKDIR /app
# Allow Bookworm security revisions within the OpenSSL and Git release series.
RUN apt-get update && apt-get install --no-install-recommends -y \
    build-essential=12.9 \
    cmake=3.25.1-1 \
    openssl=3.0.* \
    libssl-dev=3.0.* \
    libftdi1=0.20-4+b1 \
    libftdi1-dev=1.5-6+b2 \
    git=1:2.39.* && \
    rm -rf /var/lib/apt/lists/*
COPY . .
# Build the application in release mode
RUN cargo build --release --no-default-features --features=prod && cargo build --no-default-features --features prod


# Stage 2: Create the runtime image
FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS prod
RUN apt-get update && apt-get install --no-install-recommends -y \
    openssl=3.0.* \
    libssl-dev=3.0.* && \
    rm -rf /var/lib/apt/lists/*
# Copy the build artifact from the builder stage
COPY --from=builder /app/target/release/presence-detector /usr/local/bin/presence-detector
# Set the startup command to run the binary
CMD ["presence-detector"]

# Stage 3: Create the development image
FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS dev
RUN apt-get update && apt-get install --no-install-recommends -y \
    openssl=3.0.* \
    libssl-dev=3.0.* \
    libftdi1=0.20-4+b1 \
    libftdi1-dev=1.5-6+b2 && \
    rm -rf /var/lib/apt/lists/*
# Copy the build artifact from the builder stage
COPY --from=builder /app/target/debug/presence-detector /usr/local/bin/presence-detector
# Set the startup command to run the binary
CMD ["presence-detector"]
