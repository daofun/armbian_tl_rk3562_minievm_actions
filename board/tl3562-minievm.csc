# =============================================================================
# TL3562-MiniEVM 板级配置（社区支持 .csc —— 无官方维护者，自行验证）
#
# 本文件由 GitHub Actions 工作流在编译前，基于 Armbian 官方已验证支持的
# kickpi-k3b.csc（armbian/build 仓库自带，同为 RK3562 SoC）动态生成：
# 工作流会读取官方 kickpi-k3b.csc 的真实内容，只替换 BOARD_NAME /
# BOARD_VENDOR / BOOT_FDT_FILE / SERIALCON 这几个真正与具体板子相关的字段，
# U-Boot 相关的 BOOTCONFIG / BOOTSOURCE / BOOTBRANCH / BOOT_SCENARIO 等变量
# 全部保留官方 kickpi-k3b 的原样配置 —— 这些变量描述的是 RK3562 SoC 通用的
# 启动流程，和具体板子的外设（LED/按键/网口等）无关，照抄官方已验证过的值
# 风险最低。
#
# 本文件本身只是一个占位/说明版本，仓库里保留它方便你在不跑 CI 的情况下
# 看到我们打算覆盖哪些字段；实际参与编译的 .csc 是工作流在
# "生成最终板级配置" 这一步，用 config/boards/kickpi-k3b.csc 为基底动态
# patch 出来、写到 armbian-build/config/boards/tl3562-minievm.csc 的版本。
#
# 硬件事实（来自创龙科技 Tronlong 原厂资料分析）：
#   - SoC      : Rockchip RK3562（四核 Cortex-A53 + Mali-G52）
#   - 原厂板型 : TL3562-MiniEVM（核心板 SOM-TL3562，评估底板 TL3562-MiniEVM）
#   - 原厂内核 : Rockchip BSP Linux 5.10.209（Android bootimg 打包）
#   - 原厂 U-Boot: Rockchip fork 2017.09
#   - 调试串口 : UART2，与原厂 fiq-debugger 节点一致
#   - 存储节点 : eMMC = sdhci(mmc0)，SD = sdmmc0(mmc1)，SDIO(mmc2) 原厂已禁用
#   - 网口     : 双网口 —— gmac0（RGMII，外接 PHY@0）+ gmac1（RMII，外接 PHY@0）
#   - LED      : heartbeat(GPIO0_PA5) / disk(GPIO0_PA6，mmc0 trigger) /
#                user-led0(GPIO4_PB1) / user-led1(GPIO4_PB7)
#   - 按键     : ADC 按键 maskrom(saradc0 ch0) / user-key1(saradc0 ch1)
#   - PMIC     : RK809
#   - USB      : USB2.0 OTG + USB3.0（usbdrd_dwc3, otg 模式，经 vcc5v0_usb_otg
#                GPIO0_PB0 控制供电）
#
#   > 原厂板级设备树反编译结果见 reference/tl3562-minievm-vendor.dts。
#
# 软件选型（与 armbian_hz_rk3562_minievm_actions 保持一致架构）：
#   - 内核     : edge 分支 = 最新主线（rk35xx 家族 edge 无私有补丁，纯 mainline）
#   - U-Boot   : 继承 kickpi-k3b 官方已验证的 BOOTCONFIG/BOOTSOURCE/BOOTBRANCH
#                （同 SoC，与具体板子外设无关，不自行猜测文件名）
#
# 注意：内核 DTB 默认用主线官方 Rockchip EVB2（调试口为 UART0/ttyS0）。
# 若你的板子只引出了 UART2，首次启动时串口可能无输出 —— 系统大概率
# 仍在正常运行，可通过网线 SSH 登录验证，或按 README「进阶定制」
# 换成自己移植的 DTS。
# =============================================================================

BOARD_NAME="TL3562 MiniEVM"
BOARD_VENDOR="tronlong"
BOARDFAMILY="rk35xx"
BOARD_MAINTAINER=""
INTRODUCED="2026"

# 只启用 edge（最新主线内核）；vendor 分支为 Rockchip BSP 6.1/6.12，备选
KERNEL_TARGET="edge,vendor"
KERNEL_TEST_TARGET="edge"

# 主线内核自带的 Rockchip 官方 EVB2 设备树（同为 RK3562 EVB 类硬件）
BOOT_FDT_FILE="rockchip/rk3562-evb2-v10.dtb"
SERIALCON="ttyS0"

# U-Boot 相关变量（BOOTCONFIG/BOOTSOURCE/BOOTBRANCH/BOOT_SCENARIO/BOOTSCRIPT
# 等）不在这里手写，由工作流基于官方 kickpi-k3b.csc 动态继承，见上方说明。
