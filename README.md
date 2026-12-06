# nagiyu-eslint-config

nagiyu で共通に使う ESLint 設定を、`@nagiyu/eslint-config` として配る。

| 設定 | 使いどころ |
|---|---|
| `@nagiyu/eslint-config/base` | すべての TypeScript のプロジェクト |
| `@nagiyu/eslint-config/core` | UI と Browser に依存してはいけないもの (core、batch など) |

Next.js 向けの設定は、このパッケージには無い。`@nagiyu/eslint-config-next` を base の後ろに並べて使う。

それぞれが何を有効にしていて、使う側が何を当てにしてよいかと、その理由は [配るものと、その約束](https://github.com/nagiyu/nagiyu-eslint-config/blob/develop/docs/package.md) にある。

## 使い方

```sh
npm install --save-dev @nagiyu/eslint-config eslint typescript
```

```js
// eslint.config.mjs
import core from '@nagiyu/eslint-config/core';

export default core;
```

差分を足すときは spread して、後ろに並べる。

```js
// eslint.config.mjs
import base from '@nagiyu/eslint-config/base';

export default [
  ...base,
  {
    rules: {
      // このプロジェクトだけのルール
    },
  },
];
```

- 使う側が入れるのは `eslint` と `typescript` だけでよい。範囲 (`peerDependencies`) は `@nagiyu/toolchain` の範囲の中にあるので、`@nagiyu/toolchain` を入れていれば合う
- 設定は `eslint.config.mjs` から import する
- `typescript-eslint` が対応する TypeScript の版には上限がある (`typescript-eslint` の peerDependencies を見る)

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` へ PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
