---
sources:
  - package.json
  - base.mjs
  - core.mjs
sources_hash: ff67e4da438abc44fbc0cc6a1f1cbf55d384d190bdcf5de63672345f42948ece
---

# 配るものと、その約束

TypeScript のプロジェクトで共通に使う ESLint の flat config を、`base` と `core` の 2 つで配る。`core` は `base` に、UI と Browser に依存させないための import の制限を足したもの。

## 配るもの

### `@nagiyu/eslint-config/base`

flat config の配列を default export する。中身は次を、この順に並べたもの。

| 要素 | 内容 |
|---|---|
| `@eslint/js` の `recommended` | ESLint 本体の推奨ルール |
| `typescript-eslint` の `recommended` | TypeScript のパーサーと、型情報を使わない推奨ルール |
| `ignores` | `node_modules/**`、`dist/**`、`build/**`、`coverage/**`、`.next/**`、`out/**`、`**/*.json` |
| 独自のルール | `@typescript-eslint/parameter-properties` を `error` (`prefer: 'class-property'`)。コンストラクタの引数でフィールドを定義させない |
| | `@typescript-eslint/explicit-member-accessibility` を `error` (`accessibility: 'explicit'`、コンストラクタだけ `no-public`)。メンバーのアクセス修飾子を必ず書かせる |

`files` で対象を絞っていないので、ESLint が lint するファイルすべてに効く。型情報を使うルール (`recommendedTypeChecked` など) は入れていないので、`parserOptions.project` は要らない。

### `@nagiyu/eslint-config/core`

`base` の要素をすべて並べ、その後ろに `no-restricted-imports` を 1 つ足した配列を default export する。止めるのは `@nagiyu/ui`、`@nagiyu/browser`、`react`、`next`、`next/*` の import で、メッセージは「core パッケージは UI/Browser に依存してはいけません」。

### 依存

- `dependencies`: `@eslint/js` (^10) と `typescript-eslint` (^8)。設定の中で import しているもの
- `peerDependencies`: `eslint` (^10) と `typescript` (>=6)。使う側が入れて、版を決めるもの
- React、Next.js、MUI の plugin は持たない

## 使う側が当てにしてよいこと

- `exports` は `./base` と `./core` の 2 つで、どちらも flat config の配列を default export する。spread して後ろに差分を足せる
- `core` は、`base` の要素をすべて含む。`core` だけが持つのは import の制限で、`base` にルールを足すと `core` にも入る
- React と Next.js を使わないプロジェクトで、入れても余計な依存が増えない

版の上げ方は次のとおり。0.x の間も、壊れる変更はマイナーを上げる。

| 変更 | 版 |
|---|---|
| 今 lint を通っているコードが落ちうる変更 (ルールを足す、強める、`dependencies` の major を上げて推奨ルールの中身が変わる、`peerDependencies` の範囲を狭める) | マイナー (1.0 以降はメジャー) |
| 落ちる箇所が増えない変更 (ルールを外す、弱める、`ignores` を足す) | パッチ |
| `exports` のパスを変える、`base` と `core` の包含の関係を崩す | しない |

## 理由

- **base と core の 2 つに分けた**: 同じ規約を、UI を持つパッケージと持たないパッケージの両方に効かせたい。import の制限は UI を持たない側にだけ要るので、`base` を土台にして、制限を足した `core` を別の入り口にした。制限をオプションの引数で切り替える形にしなかったのは、設定ファイルが `import` と `export default` だけで済み、使う側で書き間違える余地が無いため
- **import の制限をパッケージ側で持つ**: 禁止の設定を使う側ごとに書くと、書き忘れたところで制限が効かなくなる。使う側は `core` を選ぶだけにした
- **Next.js 向けと MUI の制限は入れない**: 使う側には、React も Next.js も使わないもの (libs の common・aws、各サービスの core と batch、infra) が含まれる。Next.js 向けの差分は `@nagiyu/eslint-config-next` が持ち、使う側で `base` の後ろに並べる。MUI の制限は、MUI の部品を持つ `@nagiyu/ui` が持つ
- **plugin を dependencies に、eslint と typescript を peerDependencies にした**: 設定の中で import するものは、このパッケージが版を合わせて持つほうが、使う側の手間が少ない。`eslint` と `typescript` は使う側のコマンドやエディタも使うので、二重に入らないよう使う側に入れてもらう
- **`.` の入り口を作らない**: `@nagiyu/eslint-config-next` と並べたときに、どの設定を読んでいるかを名前で分かるようにするため
- **`ignores` に `.next/**` と `out/**` がある**: nagiyu-platform の `configs/eslint.config.base.mjs` から移したときのまま残している。Next.js を使わないプロジェクトでは、該当するディレクトリが無いので何も起きない
- **`defineConfig()` で組み立てる**: 移す前の設定が使っていた `tseslint.config()` は、typescript-eslint v8 で deprecated になり、`eslint/config` の `defineConfig()` へ置き換えるよう案内されている。できあがる配列は同じ
