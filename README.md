# Armbian RK3562 云端编译工作流（TL3562-MiniEVM）

在 GitHub Actions 上为创龙科技（Tronlong）RK3562 开发板（TL3562-MiniEVM）编译
Armbian Debian 13 (Trixie) Minimal 固件，内核使用最新主线（edge 分支，Linux 7.2）。

无需本地编译环境，Fork 本仓库后点几下鼠标即可出固件。

本项目是 [armbian_hz_rk3562_minievm_actions](https://github.com/daofun/armbian_hz_rk3562_minievm_actions)
的姊妹项目，架构完全一致，仅替换了板级配置与设备树以适配 TL3562-MiniEVM 的硬件差异。

---

## 1. 原厂固件分析结论

对本板原厂资料（创龙科技 TL3562-MiniEVM 资料包）的分析结果：

| 项目 | 结论 |
|------|------|
| SoC | Rockchip RK3562（4×Cortex-A53 + Mali-G52） |
| 原厂板型标识 | TL3562-MiniEVM（核心板 SOM-TL3562，评估底板 TL3562-MiniEVM） |
| 原厂内核 | Rockchip BSP 5.10.209（Android bootimg 打包） |
| 原厂 U-Boot | Rockchip fork 2017.09 |
| DDR 固件 | Rockchip blob（LP4，evb2-ddr4-v10 配置） |
| 调试串口 | UART2，常规波特率 115200 8n1 |
| 存储节点 | eMMC = sdhci(mmc0)，SD = sdmmc0(mmc1) |
| 网口 | 双网口：ETH0 = gmac0(RGMII)，ETH1 = gmac1(RMII) |
| LED | heartbeat / disk / user-led0 / user-led1，共 4 个 |
| 按键 | ADC 按键：maskrom、user-key1 |
| PMIC | RK809 |

> 原厂板级设备树反编译/原文参考见 `reference/tl3562-minievm-vendor.dts`，
> 是后续移植/核对对外设（LED、按键、双网口、USB 供电 GPIO 等）的重要参考。

为什么这套方案可行：
- Armbian 官方 rk35xx 家族已支持 RK3562（首款参考板 KICKPI K3B），主线
  U-Boot v2026.07 + 纯主线内核；
- 主线内核自带 Rockchip 官方 `rk3562-evb2-v10.dtb`（同为 RK3562 EVB 类硬件，
  与 TL3562-MiniEVM 的核心板布局高度接近）；
- 主线 U-Boot 提供 `kickpi-k3b-rk3562_defconfig`（binman + rkbin DDR blob，
  与具体板子的外设无关，同 SoC 可复用）。

## 2. 仓库结构

```
├── .github/workflows/build-armbian.yml   # GitHub Actions 编译工作流（核心）
├── board/tl3562-minievm.csc              # 自定义板级配置（构建时注入 armbian/build）
├── dts/tl3562-minievm.dts(.dtsi)         # 板级设备树补丁（构建时注入内核源码）
├── reference/tl3562-minievm-vendor.dts   # 原厂板级设备树原文（移植参考，不参与编译）
└── userpatches/customize-image.sh        # 镜像定制脚本（启用串口登录、锁定内核包版本）
```

## 3. 快速上手（约 5 分钟配置 + 1~2 小时云端编译）

1. 上传仓库：把本目录推送到你自己的 GitHub 账号
   （`git init && git add -A && git commit -m init`，
   再 `git remote add origin ... && git push`）；
2. 开权限：仓库 Settings → Actions → General → Workflow permissions 选择
   Read and write permissions（发 Release 需要）；
3. 触发构建：Actions → Build Armbian (RK3562 · Debian 13 Trixie · Minimal) →
   Run workflow，参数保持默认即可；
4. 下载固件：构建完成后在运行记录底部的 Artifacts 下载 `*.img.xz`（附
   `*.sha` 校验）；勾选 `create_release` 时会同步发到 Releases；
5. 烧录：用 Balena Etcher / Rufus / `xzcat *.img.xz | sudo dd of=/dev/sdX
   bs=1M status=progress` 写入 TF 卡（或 USB 烧录到 eMMC），插卡上电。

### 构建参数说明

| 参数 | 默认 | 说明 |
|------|------|------|
| board | tl3562-minievm | 目标板。kickpi-k3b 为官方同 SoC 参考板，可作对照 |
| branch | edge | 内核分支：edge = 最新主线（7.2）；vendor = Rockchip BSP 6.1/6.12 |
| release | trixie | 发行版，trixie = Debian 13 |
| build_minimal | true | Minimal 精简镜像（纯命令行、最小软件包集） |
| armbian_repo / armbian_branch | armbian/build / main | 深度定制时指向自己的 fork |
| create_release | false | 是否发布到仓库 Releases |

首次登录：用户名 root，密码 1234，系统会强制改密并引导创建普通用户。

## 4. 串口与首次启动注意

- 波特率 115200（8n1）；USB 转串口建议 CH343/CP2102/FT232/CH340 均可，常规
  速率下无乱码风险；
- 当前内核设备树用的是主线官方 EVB2，调试口为 UART0（ttyS0）；而原厂固件走
  UART2。因此：
  - 若板子同时引出了 UART0 → 直接看 UART0；
  - 若只有 UART2 → 串口可能无输出，但系统大概率已正常启动，插网线后在路由器
    里找 armbian 主机名 SSH 登录即可；
  - 想完全匹配原板引脚，请按下节「进阶定制」移植自己的 DTS。

## 5. 进阶定制：移植自己的设备树

`dts/tl3562-minievm.dts` 与 `dts/tl3562-minievm.dtsi` 是基于原厂
`reference/tl3562-minievm-vendor.dts` 移植到 Armbian 主线内核 include 链后的
结果，已覆盖调试串口、存储、双网口、USB、LED、按键这些基础外设。如果你需要：

- 让调试串口匹配原厂 UART2（修改 `board/tl3562-minievm.csc` 的
  `SERIALCON`/`BOOT_FDT_FILE`，并在 dts 里调整 `chosen/stdout-path`）；
- 补齐原厂资料里尚未移植的外设（MIPI 双路 OV13850 摄像头、LT8912B
  MIPI-to-HDMI、AMP rpmsg/M0 核心等）；

可以参照 `reference/tl3562-minievm-vendor.dts` 里对应的节点，加进
`dts/` 目录下的文件，重新 Run workflow 即可生效（工作流会在编译前把
`dts/*.dts(.dtsi)` 打成内核补丁合入 `arch/arm64/boot/dts/rockchip/`）。

## 6. 不要对内核包执行 apt upgrade

本仓库编译出的 `linux-image-*-rk35xx`、`linux-dtb-*-rk35xx` 等包里打包了这块
板子专属的设备树（dts/ 目录内容），**不在 Armbian 官方源中**。`customize-image.sh`
已在镜像制作阶段自动 `apt-mark hold` 锁定这些包，避免误执行 `apt upgrade` 时
被官方源的内核覆盖导致开不了机。如需升级内核，请重新走一遍本仓库的 Actions
构建流程整体刷机，不要单独升级内核包。
