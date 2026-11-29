#!/usr/bin/env bash
# Downloads the third-party benchmark sources into software/bench/third_party.
# They are not committed: each file is pinned to a commit and a SHA-256.
#
#   CoreMark   https://github.com/eembc/coremark (Apache 2.0 + EEMBC CoreMark
#              acceptable use agreement, see third_party/coremark/LICENSE.md)
#   Dhrystone  the RISC-V port in https://github.com/riscv-software-src/riscv-tests
#              (BSD-3-Clause, see third_party/dhrystone/LICENSE)
set -euo pipefail
cd "$(dirname "$0")"
DEST=third_party

CM=https://raw.githubusercontent.com/eembc/coremark/1f483d5b8316753a742cbf5590caf5bd0a4e4777
RT=https://raw.githubusercontent.com/riscv-software-src/riscv-tests/fbf2e99730936310d54ed356467d2178d05d3328

FILES="
coremark/core_list_join.c  $CM/core_list_join.c            ca00e4e010ece47d7f040cb92aa50a95345a00d3171b59d088f6b243be06ce7b
coremark/core_main.c       $CM/core_main.c                 17884c93c5b94378eb0ff02b4df3725756cf2addb9b8cbcaa6200a4649ff5ca7
coremark/core_matrix.c     $CM/core_matrix.c               ecdff717b5a5c4907d221a606760e25499899cbf617582c05d40db71c91351e4
coremark/core_state.c      $CM/core_state.c                f4b84bb0a3452c45a4daa664ab502bfdccbd31cb57d93e9ac490c60937717a4e
coremark/core_util.c       $CM/core_util.c                 a3fbfcb9bb943b638624b8ece01c5836dd56a96d7bcde2697b248d077447327f
coremark/coremark.h        $CM/coremark.h                  42642b9a06c7ed2b3bd9eda971b7c3868c4f5d27bf7ef6c4bba11291a0c2598a
coremark/LICENSE.md        $CM/LICENSE.md                  9577b9c846f61fd69a0d8ac965998c6450c7d8969f71f0bb4a931b91aebad28a
dhrystone/dhrystone.c      $RT/benchmarks/dhrystone/dhrystone.c       11eb8a10d14d4a0b2e087f7d5e9ab67f76b1e9b1fd682457b5ed3ac1e7534e97
dhrystone/dhrystone.h      $RT/benchmarks/dhrystone/dhrystone.h       a66aa6e73b38afb85021b2ac751402c8b27d47e48beffed852afb36aa94a2af5
dhrystone/dhrystone_main.c $RT/benchmarks/dhrystone/dhrystone_main.c  45f1aeb092b50ccbd2f37782e5b054b446c93c49771a45a36c940386f72d338d
dhrystone/LICENSE          $RT/LICENSE                     43b7309213293b4323d65301a90e05472579abcd51feb260a850354bcb49ff8f
"

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

echo "$FILES" | while read -r path url sha; do
  [ -n "$path" ] || continue
  out="$DEST/$path"
  if [ -f "$out" ] && [ "$(sha256 "$out")" = "$sha" ]; then continue; fi
  mkdir -p "$(dirname "$out")"
  echo "Downloading $path" >&2
  curl -fsSL --retry 3 -o "$out.part" "$url"
  got="$(sha256 "$out.part")"
  [ "$got" = "$sha" ] || { echo "SHA-256 mismatch for $path: got $got" >&2; rm -f "$out.part"; exit 1; }
  mv "$out.part" "$out"
done
touch "$DEST/.stamp"
