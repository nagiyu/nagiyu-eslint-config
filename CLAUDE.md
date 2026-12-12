# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- 配る設定の中身 (`base.mjs` と `core.mjs`) を変えると、使う側すべての lint の結果が変わる。変えるときは、何が変わるかを PR に書く
- React・Next.js の plugin を依存に入れない。React も Next.js も使わないパッケージ (libs の common・aws、各サービスの core と batch、infra) が使うため。Next.js 向けは `@nagiyu/eslint-config-next` が持つ
- `docs/package.md` は frontmatter の `sources` に出典を持ち、`sources_hash` で出典のコードに追従しているかを PR で検査する (`.github/workflows/docs-sources.yml`)。出典のコードを変えたら、文書の本文が今のコードと合っているかを確かめ、push の前に手元でハッシュを計算して書く。計算の仕方は nagiyu-workflows の README の「sources_hash の更新」にある。PR のコメントに出る値は、検査が落ちたときの確かめに使う
- `files` と `exports` を変えたら `npm run check:package` で確かめる。pack した tarball から base と core を読み込んで lint できるか、core が UI 系の import を止めるかを見ている
