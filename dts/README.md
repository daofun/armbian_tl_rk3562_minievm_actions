# 板级设备树

把 TL3562-MiniEVM 的板级设备树放在这里（Linux 换行 LF）：

- `tl3562-minievm.dts`
- `tl3562-minievm.dtsi`
- 以及它们 `#include` 的其它板级文件

不要放 SoC 级文件（`rk3562.dtsi`、`rk3562-linux.dtsi`、`rk3562-rk809.dtsi`、
`rk3562-pinctrl.dtsi` 等），Armbian/linux-rockchip 内核里已经有了，工作流遇到
同名文件会直接报错。

工作流会把这里的文件加进 `armbian/linux-rockchip` 的
`arch/arm64/boot/dts/rockchip/`，编译检查后生成内核补丁交给 Armbian。

## 与原厂资料的对应关系

`../reference/tl3562-minievm-vendor.dts` 是创龙科技（Tronlong）TL3562-MiniEVM
原厂资料包里内核 5.10.209 的板级设备树原文，仅供核对引脚/外设用，不参与编译。
本目录的 `.dts`/`.dtsi` 是把其中的板级差异（调试串口 UART2、4 个 LED、ADC 按键、
双网口 gmac0 RGMII + gmac1 RMII、USB2.0/3.0 OTG 供电 GPIO 等）移植到 Armbian
主线内核（SoC 级 include 链已经是主线自带版本）后的结果。

当前暂未移植的原厂外设（如 MIPI 双摄 OV13850、LT8912B MIPI-to-HDMI、AMP
rpmsg/M0 核），主线驱动支持程度存在不确定性，先不纳入，后续可按需补充。
