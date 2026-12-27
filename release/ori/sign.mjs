// 配布する zip に署名し、アプリが確認する更新情報を作る。
// 使い方: node sign.mjs <版> <zip> <zipのURL> <出力先>   鍵は環境変数 WINC_UPDATE_PRIVATE_KEY で渡す。
// 鍵を新しく作るとき: node sign.mjs --new-key   （1行目が秘密鍵、2行目が公開鍵）
import { randomBytes } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { publicKey, signBytes, signFeed, signingKey, verificationKey, verifyFeed } from "../common/update-signing.mjs";

const [version, zip, url, out] = process.argv.slice(2);
if (version === "--new-key") {
  const seed = randomBytes(32).toString("base64");
  console.log(`${seed}\n${publicKey(signingKey({ WINC_UPDATE_PRIVATE_KEY: seed }))}`);
} else {
  if (!/^\d+(\.\d+){2,3}$/.test(version ?? "") || !zip || !out) throw new Error("引数が足りません");
  if (!/^(https|file):\/\/[^"<>&\s]+$/.test(url)) throw new Error("URL の形式が違います");
  const key = signingKey();
  const expected = readFileSync(new URL("./update-key.pub", import.meta.url), "utf8").trim();
  if (publicKey(key) !== expected) throw new Error("秘密鍵と update-key.pub が対応していません");
  const bytes = readFileSync(zip);
  const xml = `<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Ori</title>
    <item>
      <title>${version}</title>
      <sparkle:version>${version}</sparkle:version>
      <sparkle:shortVersionString>${version}</sparkle:shortVersionString>
      <enclosure url="${url}" length="${bytes.length}" type="application/octet-stream" sparkle:os="windows" arch="x86_64" installer="zip" sparkle:edSignature="${signBytes(bytes, key)}"/>
    </item>
  </channel>
</rss>
`;
  const feed = signFeed(xml, key);
  if (!verifyFeed(feed, verificationKey(expected))) throw new Error("更新情報の署名を確認できません");
  writeFileSync(out, feed);
}
