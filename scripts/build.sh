#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-all}"

check_prereqs() {
    if [[ -z "${THEOS:-}" ]]; then
        if [[ -d "$HOME/theos" ]]; then
            export THEOS="$HOME/theos"
        elif [[ -d "/opt/theos" ]]; then
            export THEOS="/opt/theos"
        else
            echo "[ERROR] 未检测到 THEOS 环境变量或 ~/theos 目录。请先参考 README.md 安装 Theos。" >&2
            exit 1
        fi
    fi

    for cmd in make dpkg-deb ldid; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "[ERROR] 缺少构建依赖: $cmd (可通过 brew install dpkg ldid 安装)" >&2
            exit 1
        fi
    done
}

build_scheme() {
    local scheme="$1"
    echo "=========================================="
    echo " Building FuckClip (${scheme})"
    echo "=========================================="
    if [[ "$scheme" == "roothide" ]] && [[ ! -d "$THEOS/vendor/mod/roothide" ]] && [[ ! -d "$THEOS/mod/roothide" ]]; then
        echo "[WARN] 当前 \$THEOS ($THEOS) 可能不是 RootHide 分支，若打包 roothide 失败请安装 roothide/theos。"
    fi
    (
        cd "$ROOT_DIR"
        make clean THEOS_PACKAGE_SCHEME="$scheme"
        make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME="$scheme"
    )
}

check_prereqs

case "$MODE" in
    rootless)
        build_scheme "rootless"
        ;;
    roothide)
        build_scheme "roothide"
        ;;
    all)
        build_scheme "rootless"
        build_scheme "roothide"
        ;;
    *)
        echo "用法: $0 [rootless | roothide | all]"
        exit 1
        ;;
esac

echo ""
echo "[DONE] 构建产物位于: $ROOT_DIR/packages/"
ls -la "$ROOT_DIR/packages/" 2>/dev/null || true
