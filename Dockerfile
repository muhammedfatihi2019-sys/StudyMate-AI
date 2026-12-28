
# syntax=docker/dockerfile:1

FROM node:22-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY ["studymate-ai-complete Updated.zip", "/tmp/project.zip"]

RUN unzip -q /tmp/project.zip -d /app && \
    APP_DIR="$(dirname "$(find /app -name package.json -print -quit)")" && \
    test -f "$APP_DIR/server/app.js" && \
    node -e 'const fs=require("fs"); const p=process.argv[1]+"/server/app.js"; let s=fs.readFileSync(p,"utf8"); const marker="const app=express(), ai=createGeminiService(config);"; if(!s.includes(marker)) throw new Error("Express app declaration not found"); s=s.replace(marker,marker+" app.set(\"trust proxy\", 1);"); fs.writeFileSync(p,s)' "$APP_DIR" && \
    cd "$APP_DIR" && \
    npm install --omit=dev

RUN node <<'NODE'
const fs = require('fs');
const cp = require('child_process');

const file = cp.execFileSync('sh', ['-c', "find /app -path '*/public/index.html' -print -quit"], {encoding: 'utf8'}).trim();

if (!file) throw new Error('StudyMate AI index.html not found');

let html = fs.readFileSync(file, 'utf8');

const addition = `
<section id="about-developer" style="max-width:900px;margin:40px auto;padding:25px;text-align:center;">
<h2>About the Developer</h2>
<h3>Muhammed Fatihi Ibrahim</h3>
<p>Creator of StudyMate AI, an AI-powered educational platform designed to make learning easier, more interactive and accessible for secondary school and university students.</p>
<p>My goal is to use artificial intelligence to support education and help students understand what they learn, not just memorise it.</p>
</section>
<footer style="text-align:center;padding:25px;margin-top:20px;border-top:1px solid #ddd;">
<strong>StudyMate AI</strong>
<p>Made for curious minds</p>
<p>Created and developed by Muhammed Fatihi Ibrahim</p>
<p>AI Developer · Educator</p>
</footer>
`;

if (!html.includes('id="about-developer"')) {
  if (!/<\/body>/i.test(html)) throw new Error('HTML body closing tag not found');
  html = html.replace(/<\/body>/i, addition + '\n</body>');
  fs.writeFileSync(file, html);
}
NODE

ENV NODE_ENV=production

CMD ["sh", "-c", "APP_DIR=$(dirname \"$(find /app -name package.json -print -quit)\") && cd \"$APP_DIR\" && npm start"]
