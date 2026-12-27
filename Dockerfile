
FROM node:22-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY studymate-ai-complete.zip /tmp/project.zip

RUN unzip -q /tmp/project.zip -d /app && \
    APP_DIR="$(dirname "$(find /app -name package.json -print -quit)")" && \
    test -f "$APP_DIR/server/app.js" && \
    node -e 'const fs=require("fs"); const p=process.argv[1]+"/server/app.js"; let s=fs.readFileSync(p,"utf8"); const marker="const app=express(), ai=createGeminiService(config);"; if(!s.includes(marker)) throw new Error("Express app declaration not found"); s=s.replace(marker,marker+" app.set(\"trust proxy\", 1);"); fs.writeFileSync(p,s)' "$APP_DIR" && \
    cd "$APP_DIR" && \
    npm install --omit=dev

ENV NODE_ENV=production

CMD ["sh", "-c", "APP_DIR=$(dirname \"$(find /app -name package.json -print -quit)\") && cd \"$APP_DIR\" && npm start"]
