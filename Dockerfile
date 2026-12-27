
FROM node:22-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY studymate-ai-complete.zip /tmp/project.zip

RUN unzip -q /tmp/project.zip -d /app && \
    APP_DIR="$(dirname "$(find /app -name package.json -print -quit)")" && \
    test -f "$APP_DIR/package.json" && \
    cd "$APP_DIR" && \
    npm install --omit=dev

ENV NODE_ENV=production

CMD ["sh", "-c", "APP_DIR=$(dirname \"$(find /app -name package.json -print -quit)\") && cd \"$APP_DIR\" && npm start"]
