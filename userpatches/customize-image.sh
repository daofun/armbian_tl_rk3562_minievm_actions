#!/bin/bash
# Armbian 在 chroot 中调用: customize-image.sh $RELEASE $LINUXFAMILY $BOARD $BUILD_DESKTOP $ARCH
RELEASE=$1
LINUXFAMILY=$2
BOARD=$3
BUILD_DESKTOP=$4

set -e
echo ">>> TL3562-MiniEVM customize-image: RELEASE=${RELEASE} FAMILY=${LINUXFAMILY} BOARD=${BOARD}"

# 调试串口登录（UART2，见 board/tl3562-minievm.csc 说明；SERIALCON=ttyS0
# 对应主线 EVB2 DTS 默认 stdout-path，如板子只引出 UART2 可能无串口输出，
# 但系统大概率仍会正常启动，可通过网线 SSH 登录验证）
systemctl enable serial-getty@ttyS0.service || true

# ============================================================
# 锁定内核相关包，防止 apt upgrade 用官方源的内核覆盖掉
# 本仓库 dts/ 目录在构建时打入的板级设备树补丁（该补丁只存在于这次
# 编译出的内核包里，不在 Armbian 官方源中；apt upgrade 拉取官方内核包
# 会导致这块板子专属的 dtb 丢失，进而无法启动）。
# ============================================================
echo ">>> 锁定内核/dtb 相关包版本，防止 apt upgrade 覆盖板级专属文件"
HOLD_PKGS=$(dpkg -l 2>/dev/null | awk '/linux-(image|dtb|headers)-.*-rk35xx/ {print $2}')
if [ -n "$HOLD_PKGS" ]; then
	# shellcheck disable=SC2086
	apt-mark hold $HOLD_PKGS || true
	echo ">>> 已锁定以下内核相关包："
	echo "$HOLD_PKGS" | sed 's/^/    /'
	echo ">>> 以后执行 apt upgrade 会跳过这些包；如需升级内核，请重新走一次"
	echo ">>> GitHub Actions 编译流程（带上 dts/ 板级补丁）后整体刷机，不要单独 apt upgrade 内核。"
else
	echo ">>> WARNING: 未找到 linux-image/dtb/headers-*-rk35xx 包，跳过锁定（请人工确认包名）"
fi

# 可选：国内镜像 / 时区 / 额外软件包
# sed -i 's#http://deb.debian.org#https://mirrors.tuna.tsinghua.edu.cn#g' /etc/apt/sources.list.d/*.sources /etc/apt/sources.list 2>/dev/null || true
# ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && echo "Asia/Shanghai" > /etc/timezone
# apt-get update && apt-get install -y --no-install-recommends i2c-tools can-utils
