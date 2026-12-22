# Stage 1: Build the application
FROM rust:bookworm AS builder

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
FROM debian:bookworm-slim AS prod
RUN apt-get update && apt-get install --no-install-recommends -y \
    openssl=3.0.* \
    libssl-dev=3.0.* && \
    rm -rf /var/lib/apt/lists/*
# Copy the build artifact from the builder stage
COPY --from=builder /app/target/release/presence-detector /usr/local/bin/presence-detector
# Set the startup command to run the binary
CMD ["presence-detector"]

# Stage 3: Create the development image
FROM debian:bookworm-slim AS dev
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
