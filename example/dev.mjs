import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import { join, extname } from "node:path";

const MIME = {
  ".html": "text/html",
  ".js": "text/javascript",
  ".mjs": "text/javascript",
  ".css": "text/css",
  ".json": "application/json",
};

function loadEnv() {
  try {
    const text = readFileSync(".env", "utf8");
    const env = {};
    for (const line of text.split("\n")) {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith("#")) continue;
      const idx = trimmed.indexOf("=");
      if (idx === -1) continue;
      env[trimmed.slice(0, idx).trim()] = trimmed.slice(idx + 1).trim();
    }
    return env;
  } catch {
    console.error("ERROR: .env file not found. Copy .env.example to .env and set your API key.");
    process.exit(1);
  }
}

const env = loadEnv();

if (!env.KAKAO_APP_KEY || env.KAKAO_APP_KEY === "YOUR_APP_KEY_HERE") {
  console.error("ERROR: Set KAKAO_APP_KEY in .env file.");
  process.exit(1);
}

const PORT = Number(env.PORT) || 3000;

createServer((req, res) => {
  const url = req.url === "/" ? "/index.html" : req.url;
  const filePath = join(".", url);
  const ext = extname(filePath);

  try {
    let content = readFileSync(filePath);

    if (ext === ".html") {
      content = content.toString("utf8").replace(/%KAKAO_APP_KEY%/g, env.KAKAO_APP_KEY);
    }

    res.writeHead(200, { "Content-Type": MIME[ext] || "application/octet-stream" });
    res.end(content);
  } catch {
    res.writeHead(404);
    res.end("Not Found");
  }
}).listen(PORT, () => {
  console.log(`Dev server running at http://localhost:${PORT}`);
});
