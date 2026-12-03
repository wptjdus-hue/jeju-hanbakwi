// 귤멍 로고(web/src/app/icon.svg) → 앱 아이콘 그림(PNG)을 만듭니다.
//   안드로이드 런처 아이콘  android/app/src/main/res/mipmap-*/ic_launcher.png
//   웹 빌드 아이콘          web/icons/Icon-192 · 512 (+ maskable), web/favicon.png
// 그림 바꾸는 도구(sharp)는 웹 폴더에 이미 깔려 있는 것을 빌려 씁니다(새로 설치하지 않음).
// 실행 (app 폴더에서):  node tool/make_icons.mjs
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const APP = join(dirname(fileURLToPath(import.meta.url)), "..");
const require = createRequire(join(APP, "..", "web", "package.json"));
const sharp = require("sharp");

// 로고 SVG 에서 바깥 <svg> 만 벗겨 그림 부분을 꺼냅니다.
const mark = readFileSync(join(APP, "..", "web", "src", "app", "icon.svg"), "utf8")
  .replace(/^[\s\S]*?<svg[^>]*>/, "")
  .replace(/<\/svg>\s*$/, "");

const SAND = "#F5F4EE";

/** 모래색 바탕 위에 로고를 가운데. scale = 로고가 차지하는 비율, round = 모서리 둥글기(0~0.5) */
function iconSvg({ scale, round }) {
  const pad = (64 - 64 * scale) / 2;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="${64 * round}" fill="${SAND}"/>
  <g transform="translate(${pad} ${pad}) scale(${scale})">${mark}</g>
</svg>`;
}

const jobs = [
  // 안드로이드: 모서리를 둥글린 바탕 (런처가 그대로 보여 줄 때도 자연스럽게)
  ...[["mdpi", 48], ["hdpi", 72], ["xhdpi", 96], ["xxhdpi", 144], ["xxxhdpi", 192]].map(([d, px]) => ({
    out: `android/app/src/main/res/mipmap-${d}/ic_launcher.png`, px, svg: iconSvg({ scale: 0.84, round: 0.22 }),
  })),
  { out: "web/icons/Icon-192.png", px: 192, svg: iconSvg({ scale: 0.84, round: 0.22 }) },
  { out: "web/icons/Icon-512.png", px: 512, svg: iconSvg({ scale: 0.84, round: 0.22 }) },
  // maskable: 기기가 동그랗게 · 둥근 네모로 잘라도 로고가 잘리지 않게 가운데 62% 만 씁니다
  { out: "web/icons/Icon-maskable-192.png", px: 192, svg: iconSvg({ scale: 0.62, round: 0 }) },
  { out: "web/icons/Icon-maskable-512.png", px: 512, svg: iconSvg({ scale: 0.62, round: 0 }) },
  // 브라우저 탭 아이콘: 바탕 없이 로고만
  { out: "web/favicon.png", px: 32, svg: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">${mark}</svg>` },
];

for (const { out, px, svg } of jobs) {
  await sharp(Buffer.from(svg), { density: 1200 }).resize(px, px).png().toFile(join(APP, out));
  console.log(`${px}px → ${out}`);
}
