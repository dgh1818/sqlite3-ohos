#!/usr/bin/env bash
set -euo pipefail

: "${OHOS_SDK_NATIVE:?OHOS_SDK_NATIVE must point to the OpenHarmony native SDK directory}"

cd "$(dirname "$0")/.."
arch="${1:-aarch64}"
case "$arch" in
  aarch64|x86_64) ;;
  *) echo "Unsupported OHOS architecture: $arch" >&2; exit 2 ;;
esac

target="$arch-unknown-linux-ohos"
export OHOS_POOL_TARGET="$target"
export OHOS_POOL_UNWIND="$OHOS_SDK_NATIVE/llvm/lib/$arch-linux-ohos/libunwind.a"

mkdir -p .cargo out
linker="$(pwd)/.cargo/$target-clang.sh"
cat > "$linker" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
exec "$OHOS_SDK_NATIVE/llvm/bin/clang" \
  --target="$OHOS_POOL_TARGET" \
  --sysroot="$OHOS_SDK_NATIVE/sysroot" \
  "$@" "$OHOS_POOL_UNWIND" -Wl,-soname,libsqlite3_connection_pool.so
EOF
chmod +x "$linker"

cargo --config "target.$target.linker='$linker'" build --locked --release --target "$target"
cp "target/$target/release/libsqlite3_connection_pool.so" \
  "out/libsqlite3_connection_pool.ohos_$arch.so"
