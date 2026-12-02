// 웹의 번역 사전(web/src/lib/i18n/*.ts)을 앱이 읽는 JSON(app/assets/i18n/*.json)으로 옮깁니다.
// 왜: 웹과 앱이 같은 문장을 쓰도록 사전은 웹 한 곳에서만 고치고, 앱은 그 결과를 받아 씁니다.
//
// 실행 (Node 23.6 이상 — .ts 파일을 바로 읽습니다):
//   node app/tool/export_i18n.mjs          (저장소 맨 위 폴더에서)
// 웹의 ko.ts · en.ts · zh.ts · ja.ts · content.*.ts 를 고쳤다면 다시 실행하고, 바뀐 JSON 도 함께 커밋합니다.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
// WEB_I18N_DIR 를 주면 그 폴더에서 읽습니다. 웹에서 아직 작업 중인(커밋 전) 문장을 빼고
// 커밋된 사전만 옮기고 싶을 때, `git archive` 로 꺼낸 폴더를 가리키면 됩니다.
const webI18n = process.env.WEB_I18N_DIR ?? join(here, "..", "..", "web", "src", "lib", "i18n");
const outDir = join(here, "..", "assets", "i18n");

const load = async (file, name) => (await import(pathToFileURL(join(webI18n, file)).href))[name];

mkdirSync(outDir, { recursive: true });
const write = (file, data) => writeFileSync(join(outDir, file), JSON.stringify(data, null, 1) + "\n", "utf8");

// 1) 화면 문구 사전
for (const lang of ["ko", "en", "zh", "ja"]) {
  write(`${lang}.json`, await load(`${lang}.ts`, lang));
}

// 2) 데이터 번역: { programs: { JW001: { en: {...}, zh: {...} } }, ... } 모양으로 모읍니다.
const byLang = {
  en: await load("content.en.ts", "contentEn"),
  zh: await load("content.zh.ts", "contentZh"),
  ja: await load("content.ja.ts", "contentJa"),
};
const content = {};
for (const [lang, kinds] of Object.entries(byLang)) {
  for (const [kind, items] of Object.entries(kinds)) {
    content[kind] ??= {};
    for (const [id, entry] of Object.entries(items)) {
      (content[kind][id] ??= {})[lang] = entry;
    }
  }
}
write("content.json", content);
console.log(`번역 사전을 ${outDir} 에 썼습니다.`);
