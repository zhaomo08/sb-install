#!/usr/bin/env bash
# 公开引导器。只从 GitHub 获取固定版本，输入凭据前请核对来源。
set +x
set -euo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/sbin:/usr/local/bin

fail() {
    printf '错误：%s\n' "$*" >&2
    exit 1
}

fetch_source() {
    local url token redirect
    url='https://api.github.com/repositories/1508172513/tarball/a68cc6d7d2d46d6590a52b053e414bef81823416'
    local -a options=(-qfs --globoff --proto '=https' --connect-timeout 15 --max-time 120)
    # 单独获取临时下载地址，避免把认证头带到下载主机。
    unset token redirect
    IFS= read -rs -p '请粘贴 GitHub 只读 Token 并回车（输入不显示） ' token </dev/tty ||
        fail '需要交互终端，请通过 SSH 登录后重试。'
    printf '\n' >&2
    [[ $token =~ ^[a-zA-Z0-9_]+$ ]] || fail 'Token 为空或格式不正确。'
    redirect=$(printf 'header = "Authorization: Bearer %s"\n' "$token" |
        curl "${options[@]}" --config - -o /dev/null -w '%{redirect_url}' "$url") ||
        fail '无法访问私有仓库，请检查网络、Token 有效期和 Contents 读取权限。'
    unset token
    [[ $redirect == https://codeload.github.com/* && $redirect != *[\"\\[:space:]]* ]] ||
        fail 'GitHub 下载地址异常，已停止。'
    printf 'url = "%s"\n' "$redirect" |
        curl "${options[@]}" --config - --max-filesize 5242880 -o "$stage/source.tar.gz" ||
        fail '下载私有源码失败，请检查与 codeload.github.com 的连接。'
    unset redirect
}

main() {
    local mode=install tool digest file
    case "${1:-}" in
        --check) mode=check; shift ;;
        -h|--help) printf '用法：bash install.sh [--check]\n--check 仅下载、校验并检查语法，不安装。\n'; exit 0 ;;
    esac
    [[ $# == 0 ]] || fail '参数错误，可用 --check 仅检查下载和校验。'
    if [[ $mode == install ]]; then
        [[ $(uname -s) == Linux ]] || fail '仅支持 Linux 安装。'
        (( EUID == 0 )) || fail '请切换到 root 或使用 sudo bash。'
    fi
    for tool in curl gzip sha256sum tar mktemp bash; do
        command -v "$tool" >/dev/null || fail "缺少命令 $tool，请先安装。"
    done
    stage=$(mktemp -d /tmp/sb-install.XXXXXXXXXX)
    readonly stage
    trap 'rm -r -- "$stage"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    fetch_source
    # 对解压后的 tar 校验，允许 GitHub 调整 gzip 压缩参数。
    digest=$(gzip -dc "$stage/source.tar.gz" | sha256sum) || fail '源码包损坏。'
    [[ ${digest%% *} == 311bfe6f185d7ecf41d724526d2ac5993529181940b38230c634f5a5e924cf29 ]] ||
        fail '源码 SHA-256 不匹配，已停止。'
    mkdir "$stage/src"
    tar -xzf "$stage/source.tar.gz" --strip-components=1 -C "$stage/src"
    for file in "$stage/src/install.sh" "$stage/src/sing-box.sh" "$stage/src/src/"*.sh; do
        bash -n "$file" || fail '脚本语法检查失败。'
    done
    printf '私有源码下载、SHA-256 校验和 Bash 语法检查通过。\n'
    if [[ $mode == check ]]; then
        printf '仅检查完成，未执行安装。\n'
        return 0
    fi
    bash "$stage/src/install.sh" </dev/tty
}

main "$@"
