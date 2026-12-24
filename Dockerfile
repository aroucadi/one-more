# Pin base images by immutable @sha256 digest in CI before production release.
FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# 1. Copy only manifests first to maximize flutter pub get layer caching.
COPY pubspec.yaml pubspec.lock ./
COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
RUN flutter pub get

# 2. Copy application & package source after dependency resolution.
COPY . .

# 3. Declare build args AFTER pub get so config changes never bust pub cache.
# NOTE: FIREBASE_* values are public web client identifiers (never server secrets).
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""
ARG FIREBASE_SENDER_ID=""

RUN flutter build web --release \
  --no-web-resources-cdn \
  --dart-define="BACKEND=${BACKEND}" \
  --dart-define="FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
  --dart-define="FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
  --dart-define="FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
  --dart-define="FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
  --dart-define="FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
USER 101:101
COPY snippets/security-headers.conf /etc/nginx/snippets/security-headers.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider -T 2 http://127.0.0.1:8080/healthz || exit 1
