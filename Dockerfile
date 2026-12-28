FROM node:26.15.1-bookworm-slim AS build

WORKDIR /web

RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig && \
    rm -rf /var/lib/apt/lists/*

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY packages/pure/ ./packages/pure/

RUN npm install --global pnpm@12.31.0 && \
    pnpm install --frozen-lockfile

COPY . .

ENV ASTRO_TELEMETRY_DISABLED=1

EXPOSE 4321
