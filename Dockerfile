# syntax=docker/dockerfile:1.7
FROM dart:3.6 AS domain-verify
WORKDIR /app
COPY . .
RUN dart pub get
RUN dart analyze --fatal-infos packages/domain
RUN dart test packages/domain/test/domain_test.dart

FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# Explicit build-time config
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""

COPY pubspec.yaml ./
COPY packages/ ./packages/
RUN flutter pub get

COPY . .
RUN flutter analyze --fatal-infos
RUN flutter test
RUN flutter build web --release \
    --no-web-resources-cdn \
    --dart-define=BACKEND=${BACKEND} \
    --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
    --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
    --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
    --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
