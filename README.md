# sb-install

供已获授权的用户在新 Linux 服务器上安装 sing-box。公开仓库只提供引导脚本，下载私有安装包需要 GitHub 授权。

## 安装

支持 amd64 和 arm64，需要 systemd 或 OpenRC。请在交互式 SSH 终端中操作，准备好 Bash、curl、CA 证书、gzip、tar 和 coreutils。先阅读[此版本的引导脚本](https://github.com/zhaomo08/sb-install/blob/42942d5fc2e8a72009faa44658913fa806c2b83c/install.sh)。

使用 root 登录时，复制下面一行。

```bash
curl -qfsSL --proto '=https' https://github.com/zhaomo08/sb-install/releases/download/v1.0.0/install.sh | bash
```

普通用户将末尾的 `| bash` 换成 `| sudo bash`。等终端提示后再粘贴 Token，按回车。不要把凭据写到命令行或公开提交。

在 [GitHub 创建细粒度 Token](https://github.com/settings/personal-access-tokens/new)，只选择存放安装源码的私有仓库，按[下载归档的权限要求](https://docs.github.com/en/rest/repos/contents#download-a-repository-archive-tar)授予 **Contents → Read-only**。建议设置短有效期，使用后撤销。

## 只检查

以下命令会请求 Token，下载源码，检查摘要和脚本语法后清理临时目录。无需 root，不会启动安装器。

```bash
curl -qfsSL --proto '=https' https://github.com/zhaomo08/sb-install/releases/download/v1.0.0/install.sh | bash -s -- --check
```

安装引导脚本 v1.0.0 的 SHA-256 为 `2aa28b2a41e824af46d43ad3fffb10c34211ba1c85106d014315fe6e99607bc6`。

## 安装后

安装器默认下载官方最新稳定版核心，创建 Hysteria2 节点并启动服务。在云防火墙中放行安装结果里显示的 UDP 端口。以 root 运行 `sb` 打开管理菜单，`sb info` 查看节点，`sb status` 检查服务。请勿公开节点凭据。

引导脚本固定私有源码提交及解压后的 tar 文件 SHA-256。校验不通过会停止，请核对源码和归档变化后再更新引导版本。已有安装请用管理菜单操作。
