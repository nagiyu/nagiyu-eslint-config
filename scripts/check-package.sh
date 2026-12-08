#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で base と core を読み込んで lint できるかを確かめる。
# files や exports の書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
#
# 引数で、peerDependencies の範囲のどちらの端で確かめるかを選ぶ。
#   latest (既定): 範囲内の最新
#   lower: 範囲の下限
set -euo pipefail

target=${1:-latest}
repo_dir=$(cd "$(dirname "$0")/.." && pwd)

# 使う側に入れる版の指定を返す。範囲は package.json から読み、確かめる版が範囲の変更に追従するようにする
peer_spec() {
  local name=$1 range
  range=$(node -p "require('$repo_dir/package.json').peerDependencies['$name']")
  case "$target" in
    latest)
      echo "$name@$range"
      ;;
    lower)
      # 下限は、範囲の先頭の演算子を外した版とする。それで版にならない書き方の範囲は、下限を取り違えないよう止める
      local lower=${range#[~^]}
      lower=${lower#>=}
      if [[ ! "$lower" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "::error::$name の範囲 '$range' から下限を読み取れない" >&2
        return 1
      fi
      echo "$name@$lower"
      ;;
    *)
      echo "::error::引数は latest か lower で指定する: $target" >&2
      return 1
      ;;
  esac
}
eslint_spec=$(peer_spec eslint)
typescript_spec=$(peer_spec typescript)

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir")

consumer="$work_dir/consumer"
mkdir -p "$consumer/src"
cd "$consumer"
npm init -y >/dev/null
# 使う側が自分で入れるのは peerDependencies の eslint と typescript だけで、plugin は tarball の dependencies から入ることも見る
npm install --silent --no-save --no-package-lock --ignore-scripts "$work_dir/$tarball" "$eslint_spec" "$typescript_spec"
eslint="$consumer/node_modules/.bin/eslint"
# 指定と違う版で確かめたまま通らないよう、実際に入った版を出す
echo "eslint $("$eslint" --version) / typescript $(node -p "require('typescript/package.json').version") ($target)"

cat > src/ok.ts <<'TS'
export class Counter {
  private count = 0;

  public increment(): number {
    this.count += 1;
    return this.count;
  }
}
TS
# core が止める import。中身は lint で見るだけなので、react は入れない
echo "import { useState } from 'react';
export const hook = useState;" > src/ui.ts

for name in base core; do
  echo "import config from '@nagiyu/eslint-config/$name';
export default config;" > eslint.config.mjs

  "$eslint" src/ok.ts
  echo "ok: @nagiyu/eslint-config/$name で lint できる"

  # base は UI 系の import を止めず、core は止める
  if [ "$name" = base ]; then
    "$eslint" src/ui.ts
  else
    if output=$("$eslint" src/ui.ts); then
      echo "::error::core が react の import を止めていない"
      exit 1
    fi
    if ! grep -qF 'no-restricted-imports' <<<"$output"; then
      echo "::error::core の lint が no-restricted-imports 以外の理由で失敗した"
      echo "$output"
      exit 1
    fi
  fi
  echo "ok: @nagiyu/eslint-config/$name の UI 系の import の扱い"
done
