---
sources:
  - package.json
  - base.mjs
  - core.mjs
sources_hash: 529f35d666b4b6829668d5c8a20764c3aa14797e4a5028a4ba70225dd5d139e1
---

# 配るものと、その約束

TypeScript のプロジェクトで共通に使う ESLint の flat config を、`base` と `core` の 2 つで配る。`core` は `base` に、UI と Browser に依存させないための import の制限を足したもの。

## 配るもの

### `@nagiyu/eslint-config/base`

flat config の配列を default export する。ESLint 本体と typescript-eslint の推奨ルールに、このパッケージが選んだ次のことを足している。

- クラスのフィールドを、コンストラクタの引数 (parameter properties) で定義させない。フィールドはクラスの本体に書く
- メンバーのアクセス修飾子 (`public` / `private` / `protected`) を必ず書かせる。コンストラクタだけは `public` を書かない
- ビルドやテストの出力 (`dist`、`build`、`coverage`、`.next`、`out`) と JSON は lint しない

型情報を使うルールは入れていないので、使う側で `parserOptions.project` を設定しなくてよい。

### `@nagiyu/eslint-config/core`

`base` の後ろに、`@nagiyu/ui`、`@nagiyu/browser`、`react`、`next`、`next/*` の import をエラーにする設定を足した配列を default export する。

### 依存

- `@eslint/js` と `typescript-eslint` は `dependencies` に持つ。使う側が入れるのは `eslint` と `typescript` だけでよい
- `eslint` と `typescript` の `peerDependencies` の範囲は、`@nagiyu/toolchain` の範囲の中に収める。`@nagiyu/toolchain` を入れた使う側は、そのまま範囲に合う
- React、Next.js、MUI の plugin は持たない

## 使う側が当てにしてよいこと

- `exports` は `./base` と `./core` の 2 つで、どちらも flat config の配列を default export する。spread して後ろに差分を足せる
- `core` は、`base` の要素をすべて含む。`base` にルールを足すと `core` にも入る
- React と Next.js を使わないプロジェクトで、入れても余計な依存が増えない

版の上げ方は次のとおり。0.x の間も、壊れる変更はマイナーを上げる。

| 変更 | 版 |
|---|---|
| 今 lint を通っているコードが落ちうる変更 (ルールを足す、強める、`dependencies` の major を上げて推奨ルールの中身が変わる、`peerDependencies` の範囲を狭める) | マイナー (1.0 以降はメジャー) |
| 落ちる箇所が増えない変更 (ルールを外す、弱める、lint しない対象を足す) | パッチ |
| `exports` のパスを変える、`base` と `core` の包含の関係を崩す | しない |

## 理由

- **base と core の 2 つに分ける**: 同じ規約を、UI を持つパッケージと持たないパッケージの両方に効かせる。import の制限は UI を持たない側にだけ要るので、`base` を土台にして、制限を足した `core` を別の入り口にしている。制限をオプションの引数で切り替える形にしないのは、使う側の設定ファイルが `import` と `export default` だけで済み、書き間違える余地が無いため
- **import の制限をパッケージ側で持つ**: 禁止の設定を使う側ごとに書くと、書き忘れたところで制限が効かなくなる。使う側は `core` を選ぶだけにしている
- **Next.js 向けの設定と MUI の制限を入れない**: 使う側には、React も Next.js も使わないもの (libs の common・aws、各サービスの core と batch、infra) が含まれる。Next.js 向けの差分は `@nagiyu/eslint-config-next` が持ち、使う側で `base` の後ろに並べる。MUI の制限は、MUI の部品を持つ `@nagiyu/ui` が持つ
- **`.next` と `out` を lint しない対象に含める**: `base` は Next.js を使うプロジェクトでも土台になるので、そのビルド出力も除く。Next.js を使わないプロジェクトでは、そのディレクトリが無いので何も起きない
- **plugin を dependencies に、eslint と typescript を peerDependencies にする**: 設定の中で import するものは、このパッケージが版を合わせて持つほうが、使う側の手間が少ない。`eslint` と `typescript` は使う側のコマンドやエディタも使うので、二重に入らないよう使う側に入れてもらう
- **peer の範囲を `@nagiyu/toolchain` の中に収める**: 使う側は道具の版を `@nagiyu/toolchain` で決める。その外の版まで範囲に入れても、使う側はその版を入れられないので、確かめる意味が無い
- **`.` の入り口を作らない**: `@nagiyu/eslint-config-next` と並べたときに、どの設定を読んでいるかを名前で分かるようにするため
