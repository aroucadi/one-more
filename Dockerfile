# syntax=docker/dockerfile:1.7
FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# 1. Dependency layer cached strictly on workspace manifests
COPY pubspec.yaml pubspec.lock* ./
COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
RUN flutter pub get

# 2. Copy workspace sources
COPY . .

# 3. Declare build-time defines after pub get to preserve dependency cache
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""
ARG FIREBASE_SENDER_ID=""

RUN test -f web/index.html || (echo "ERROR: Flutter web entrypoint (web/index.html) not yet scaffolded in this milestone." >&2 && exit 1) && \
    flutter build web --release --no-web-resources-cdn \
      "--dart-define=BACKEND=${BACKEND}" \
      "--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
      "--dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
      "--dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
      "--dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
      "--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
COPY --chown=0:0 --chmod=0444 nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build --chown=0:0 --chmod=a-w,a+rX /app/build/web /usr/share/nginx/html

USER 101:101
EXPOSE 8080
