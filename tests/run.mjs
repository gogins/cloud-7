#!/usr/bin/env node
/**
 * Run cloud-7 studio checks in the browser and in NW.js, with Local and GitHub stores.
 *
 *   node tests/run.mjs
 *   node tests/run.mjs --only browser-local,nwjs-github
 *
 * GitHub credentials come from CLOUD7_GITHUB_REPO and CLOUD7_GITHUB_TOKEN,
 * or from the NW.js settings file if those are unset. The token is never printed.
 */

import { spawn } from "node:child_process";
import { createServer } from "node:net";
import { mkdir, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir, homedir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { setTimeout as delay } from "node:timers/promises";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const SERVER = "http://127.0.0.1:8765";
const CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const NWJS = "/Applications/nwjs.app/Contents/MacOS/nwjs";
const only = new Set(
  (process.argv.find((arg) => arg.startsWith("--only=")) || "")
    .slice(7)
    .split(",")
    .map((item) => item.trim())
    .filter(Boolean)
);

function want(name) {
  return only.size === 0 || only.has(name);
}

async function freePort() {
  return new Promise((resolve, reject) => {
    const server = createServer();
    server.listen(0, "127.0.0.1", () => {
      const { port } = server.address();
      server.close((error) => (error ? reject(error) : resolve(port)));
    });
    server.on("error", reject);
  });
}

async function waitHttp(url, timeout = 20000) {
  const start = Date.now();
  while (Date.now() - start < timeout) {
    try {
      const response = await fetch(url, { cache: "no-store" });
      if (response.ok) return;
    } catch (error) { /* The server is still starting. */ }
    await delay(150);
  }
  throw new Error("Timed out waiting for " + url);
}

async function ensureLocalServer() {
  try {
    const response = await fetch(SERVER + "/cloud-7.html", { cache: "no-store" });
    if (response.ok) return null;
  } catch (error) { /* Start a server for this run. */ }
  const child = spawn("python3", ["server.py"], { cwd: ROOT, stdio: "ignore" });
  await waitHttp(SERVER + "/cloud-7.html");
  return child;
}

async function githubCredentials() {
  const repo = String(process.env.CLOUD7_GITHUB_REPO || "").trim();
  const token = String(process.env.CLOUD7_GITHUB_TOKEN || "").trim();
  if (repo && token) return { repo, token };
  const settingsPath = join(homedir(), "Library/Application Support/cloud-7/Default/cloud-7-settings.json");
  try {
    const data = JSON.parse(await readFile(settingsPath, "utf8"));
    const storedRepo = String(data.githubRepo || "").trim();
    const storedToken = String(data.githubToken || "").trim();
    if (storedRepo && storedToken) return { repo: storedRepo, token: storedToken };
  } catch (error) { /* GitHub tests need a repository and token. */ }
  return null;
}

class Cdp {
  constructor(ws) {
    this.ws = ws;
    this.next = 1;
    this.pending = new Map();
    this.ws.addEventListener("message", (event) => {
      const message = JSON.parse(event.data);
      if (message.id && this.pending.has(message.id)) {
        const { resolve, reject } = this.pending.get(message.id);
        this.pending.delete(message.id);
        if (message.error) reject(new Error(message.error.message || "CDP error"));
        else resolve(message.result);
      }
    });
  }

  send(method, params = {}) {
    const id = this.next++;
    this.ws.send(JSON.stringify({ id, method, params }));
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
    });
  }

  async evaluate(expression) {
    const result = await this.send("Runtime.evaluate", {
      expression,
      awaitPromise: true,
      returnByValue: true
    });
    if (result.exceptionDetails) {
      const text = result.exceptionDetails.text || "evaluate failed";
      throw new Error(text);
    }
    return result.result ? result.result.value : undefined;
  }
}

async function connectCdp(port) {
  const start = Date.now();
  let last = "";
  while (Date.now() - start < 20000) {
    try {
      const pages = await fetch("http://127.0.0.1:" + port + "/json/list").then((response) => response.json());
      const page = pages.find((item) => item.type === "page" && item.webSocketDebuggerUrl);
      if (page) {
        const ws = new WebSocket(page.webSocketDebuggerUrl);
        await new Promise((resolve, reject) => {
          ws.addEventListener("open", resolve);
          ws.addEventListener("error", reject);
        });
        const cdp = new Cdp(ws);
        await cdp.send("Runtime.enable");
        await cdp.send("Page.enable");
        return { cdp, ws };
      }
    } catch (error) {
      last = error.message;
    }
    await delay(150);
  }
  throw new Error("Could not attach to the test browser: " + last);
}

async function runPage(cdp, url, timeout) {
  await cdp.send("Page.navigate", { url });
  const start = Date.now();
  while (Date.now() - start < timeout) {
    const result = await cdp.evaluate("window.cloud7TestResult || null");
    if (result && Array.isArray(result.results) && result.results.length) {
      const failed = result.results.some((row) => !row.ok);
      const finished = result.results.some((row) => row.name === "stop" || row.name === "play skipped" || row.name === "run");
      if (failed || finished) return result;
    }
    await delay(250);
  }
  const late = await cdp.evaluate("window.cloud7TestResult || null");
  if (late) return late;
  throw new Error("Test page did not finish");
}

function printResult(name, result) {
  console.log("\n== " + name + " ==");
  if (!result || !Array.isArray(result.results)) {
    console.log("FAIL  no result");
    return false;
  }
  for (const row of result.results) {
    console.log((row.ok ? "PASS" : "FAIL") + "  " + row.name + (row.detail ? " — " + row.detail : ""));
  }
  return !!result.ok;
}

async function withProcess(command, args, options, run) {
  const child = spawn(command, args, { stdio: "ignore", ...options });
  try {
    return await run(child);
  } finally {
    child.kill("SIGTERM");
    await delay(400);
    if (!child.killed) child.kill("SIGKILL");
  }
}

async function runBrowser(store, creds) {
  const port = await freePort();
  const profile = await mkdtemp(join(tmpdir(), "cloud7-chrome-"));
  const url = SERVER + "/tests/studio.html?store=" + store + "&play=" + (store === "local" ? "1" : "0");
  try {
    return await withProcess(CHROME, [
      "--headless=new",
      "--disable-gpu",
      "--no-first-run",
      "--no-default-browser-check",
      "--autoplay-policy=no-user-gesture-required",
      "--remote-debugging-port=" + port,
      "--user-data-dir=" + profile,
      "about:blank"
    ], {}, async () => {
      const { cdp, ws } = await connectCdp(port);
      try {
        await cdp.send("Page.navigate", { url: SERVER + "/cloud-7.html" });
        await delay(500);
        if (store === "github") {
          await cdp.evaluate("localStorage.setItem('cloud-7-settings', " + JSON.stringify(JSON.stringify({
            root: "~/Documents/cloud-7",
            midi: "",
            soundfile: "",
            apiKey: "",
            githubRepo: creds.repo,
            githubToken: creds.token,
            piecesStore: "github",
            preamble: ""
          })) + ")");
        } else {
          await cdp.evaluate("localStorage.setItem('cloud-7-settings', " + JSON.stringify(JSON.stringify({
            root: "~/Documents/cloud-7",
            midi: "",
            soundfile: "",
            apiKey: "",
            githubRepo: "",
            githubToken: "",
            piecesStore: "local",
            preamble: ""
          })) + ")");
        }
        return await runPage(cdp, url, store === "github" ? 200000 : 120000);
      } finally {
        ws.close();
      }
    });
  } finally {
    await rm(profile, { recursive: true, force: true });
  }
}

async function runNwjs(store, creds) {
  const port = await freePort();
  const profile = await mkdtemp(join(tmpdir(), "cloud7-nwjs-"));
  const page = "file://" + join(ROOT, "tests/studio.html") + "?store=" + store + "&play=" + (store === "local" ? "1" : "0");
  const seed = {
    root: "~/Documents/cloud-7",
    midi: "",
    soundfile: "",
    apiKey: "",
    githubRepo: store === "github" ? creds.repo : "",
    githubToken: store === "github" ? creds.token : "",
    piecesStore: store,
    preamble: ""
  };
  try {
    await mkdir(join(profile, "Default"), { recursive: true });
    const settingsText = JSON.stringify(seed, null, 2) + "\n";
    await writeFile(join(profile, "cloud-7-settings.json"), settingsText);
    await writeFile(join(profile, "Default", "cloud-7-settings.json"), settingsText);
    return await withProcess(NWJS, [
      "--remote-debugging-port=" + port,
      "--user-data-dir=" + profile,
      ROOT
    ], {
      env: {
        ...process.env,
        NODE_PATH: process.env.NODE_PATH || "/Users/michaelgogins/csound-nwjs/build/Release"
      }
    }, async () => {
      const { cdp, ws } = await connectCdp(port);
      try {
        await delay(800);
        await cdp.evaluate("localStorage.setItem('cloud-7-settings', " + JSON.stringify(JSON.stringify(seed)) + ")");
        return await runPage(cdp, page, store === "github" ? 200000 : 90000);
      } finally {
        ws.close();
      }
    });
  } finally {
    await rm(profile, { recursive: true, force: true });
  }
}

const started = await ensureLocalServer();
const creds = await githubCredentials();
const jobs = [
  ["browser-local", () => runBrowser("local")],
  ["browser-github", () => creds ? runBrowser("github", creds) : Promise.reject(new Error("GitHub repository and token are missing"))],
  ["nwjs-local", () => runNwjs("local")],
  ["nwjs-github", () => creds ? runNwjs("github", creds) : Promise.reject(new Error("GitHub repository and token are missing"))]
];

let failed = 0;
try {
  for (const [name, run] of jobs) {
    if (!want(name)) continue;
    try {
      const result = await run();
      if (!printResult(name, result)) failed += 1;
    } catch (error) {
      failed += 1;
      console.log("\n== " + name + " ==");
      console.log("FAIL  " + (error && error.message ? error.message : error));
    }
  }
} finally {
  if (started) started.kill("SIGTERM");
}

if (failed) {
  console.log("\n" + failed + " mode(s) failed");
  process.exit(1);
}
console.log("\nAll requested modes passed");
