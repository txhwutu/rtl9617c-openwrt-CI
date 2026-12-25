#!/usr/bin/env bash
# Run make defconfig once, then verify target/subtarget/profile selection.
set -euo pipefail

SRC="${1:-$(pwd)}"
cd "$SRC"

make defconfig

# 目标平台符号随上游改名而变（rtl9617c -> taurus，2026-12 起）
TGT=""
for cand in taurus rtl9617c; do
  if grep -q "^CONFIG_TARGET_${cand}=y" .config; then TGT="$cand"; break; fi
done
if [ -z "$TGT" ]; then
  echo "::error::目标平台未选中（CONFIG_TARGET_taurus / CONFIG_TARGET_rtl9617c 均缺失）"; exit 1;
fi
grep -q "^CONFIG_TARGET_${TGT}_generic=y" .config || {
  echo "::error::Subtarget 未选中 CONFIG_TARGET_${TGT}_generic"; exit 1; }

N=$(grep -c "^CONFIG_TARGET_${TGT}_generic_DEVICE_.*=y" .config || true)
if [ "$N" -ne 1 ]; then
  echo "::error::应只选中 1 个机型，实际 $N 个"
  grep "^CONFIG_TARGET_${TGT}_generic_DEVICE_" .config || true
  exit 1
fi

echo "配置校验通过: $(grep "^CONFIG_TARGET_${TGT}_generic_DEVICE_.*=y" .config)"
