# 联想小新 Air 14ITL 2021 · macOS Tahoe 26.7.1 黑苹果 EFI

> **备份时间**：2026-12-27（升级后）、2026-12-28（亮度补丁，已脱敏）
> **备份来源**：内置 ESP（`disk0s1`，卷标 `SYSTEM_DRV`）→ 本仓库 `EFI/`
> **驱动版本**：WhateverXe **0.9.0（本机 TGL 冷启动 PWM 修复版）** · WhateverXe-Graphics **0.4.6** · AMFIAnchor **0.1.2** · AMFIPass **1.4.1（OCLP 官方）** · BrightnessKeys **1.0.3**
> **状态**：显卡 / 电池 / 声音 / Wi-Fi / 蓝牙 / 触摸板 / 亮度快捷键 / 合盖 / 主动关屏全部可用（整机深度睡眠仍由电源守护禁用）

## 机器

| 项目 | 内容 |
| --- | --- |
| 机型 | Lenovo XiaoXinAir 14ITL 2021（82FF0009CD） |
| CPU / 核显 | i5-1155G7 / Iris Xe 80EU |
| 内存 / 硬盘 | 16GB / WD SN730 512G |
| SMBIOS | MacBookPro16,1 |
| Serial / MLB | 已清空（使用前请用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成自己的） |
| 网卡 | Intel AX201（Wi-Fi + 蓝牙） |

> ⚠️ **本 EFI 已清空三码**（`SystemSerialNumber` / `MLB` / `SystemUUID` / `ROM`）。
> 直接使用可以正常开机，但 iMessage、App Store 等依赖设备身份的功能需要你
> 自己生成一套三码后填入 `PlatformInfo > Generic`，否则多台机器会共用同一身份。

## 系统

- macOS Tahoe **26.7.1 (25G241)**
- OpenCore **1.0.0**
- WEX 组合：WhateverXe **0.9.0（本机 TGL PWM 修复版）** + WhateverXe-Graphics **0.4.6** + AMFIAnchor **0.1.2** + BrightnessKeys **1.0.3**
- 引导：内置 ESP（`disk0s1`，卷标 `SYSTEM_DRV`）；保留 `EFI/Microsoft` Windows 引导，OC 菜单默认停在 Windows、超时 10 秒
- 时区：`Asia/Shanghai`

## 功能状态

| 状态 | 功能 | 说明 |
| --- | --- | --- |
| ✅ | 显卡 | Iris Xe / Metal 2 / 1536MB（WhateverXe 0.9.0 + Graphics 0.4.6 + `-allow3d`） |
| ✅ | 电池 | 正常（已关闭 `_BIF`/`_BST` 重命名） |
| ✅ | 声音 | 外放 + 耳机麦（OCLP Modern Audio 根补丁 + AppleALC `layout-id=11`） |
| ❌ | 内置麦克风 | DMIC，硬件无解 |
| ✅ | Wi-Fi | itlwm 2.3.0 + HeliPort 1.5.0 |
| ✅ | 蓝牙 | AX201，`THIRD_PARTY_DONGLE`，可配对连接 |
| ✅ | 触摸板 | I2C `0x2C`，polling 模式 |
| ✅ | 亮度快捷键 | F5/F6，`BrightnessKeys.kext` 1.0.3，每次 1/16 步进；修复版 WhateverXe 解除冷启动最大亮度 18.5% 限制（见改动 5） |
| ✅ | 合盖 | 合盖不睡眠、硬件关屏、开盖即亮（常驻守护钉住 `SleepDisabled=1`，重启自动生效；0.9.0 仍未合并整机深睡 CSB 修复） |
| ❌ | 外接显示 | 板载 HDMI 与 USB-C DP 均不可用（WEX 0.9.0 / Graphics 0.4.6 限制，见文末） |
| ✅ | 主动关屏 | 显示休眠唤醒黑屏已修复（WEX 0.9.0 实测 `pmset displaysleepnow` 可唤醒，见文末） |
| ✅ | 充电状态 | 满电后反复响提示音已修复（`SSDT-PSRDBG` 去抖） |
| ✅ | 引导键盘 | `KeySupportMode=V1`（冷启动可用；热重启后可能失灵，彻底关机再开） |
| ❌ | 引导触摸板 | 触摸板仅 I2C，固件无 PS/2 鼠标接口，OpenCanopy 不支持 |

---

## 关键改动 0：WEX 0.9.0 + Graphics 0.4.6 + AMFIAnchor（2026-12-27）

从旧组合 WhateverXe 0.6.1 + Graphics 0.3.2 升级到官方最新配套组合：

| 组件 | 版本 | 位置 / 说明 |
| --- | --- | --- |
| `WhateverXe.kext` | 0.9.0 | EFI 注入；2026-12-28 起为本机 TGL 冷启动 PWM 修复版，见改动 5 |
| `BrightnessKeys.kext` | 1.0.3 | EFI 注入，位于 `WhateverXe` 之后，见改动 5 |
| `AMFIAnchor.kext` | 0.1.2 | EFI 注入，`MinKernel 20.0.0` / `MaxKernel 25.99.99` |
| `AMFIAnchorInjector.kext` | 1.0.0（随 AMFIAnchor 0.1.2 源码树） | codeless，`ExecutablePath = ""`，提供 b00t0x CA anchor |
| `AMFIPass.kext` | 1.4.1（OCLP 官方） | 替换旧 `V1.4.1 Mod`；保留 OCLP Modern Audio 根补丁时使用 |
| `AppleIntelTGLCompat.kext` | 0.8.1 | `/Library/Extensions`，由 Graphics 0.4.6 pkg 安装 |
| `AppleIntelTGLGraphics.kext` / `Framebuffer.kext` | 16.0.32 | `/Library/Extensions`，由 Graphics 0.4.6 pkg 安装 |

`Kernel > Add` 顺序：`Lilu` → `VirtualSMC` → `AMFIAnchor` → `AMFIAnchorInjector` → `AMFIPass` → `WhateverXe` → `BrightnessKeys` → 其余保持原顺序。boot-args 追加 `-amfipassbeta`。

Graphics 0.4.6 安装包会重建 `/Library/KernelCollections/AuxiliaryKernelExtensions.kc`，并在 macOS 26 把 `/Library/Preferences/FeatureFlags/Domain/CoreMedia.plist` 的 `AllowOnePassMetalScaling` 设为 `false`。

**2026-12-27 实测：**

- `AMFIAnchor`：`InstallStatus = 1`，`LoadedAnchors` 包含 `Provider = org.b00t0x.AMFIAnchorInjector`
- 加载版本：WhateverXe 0.9.0 / AMFIAnchor 0.1.2 / AMFIPass 1.4.1 / Compat 0.8.1 / Framebuffer & Graphics 16.0.32
- 图形：Iris Xe 9A49，Metal 2，VRAM 1536MB，内屏 1920×1080，内置音频正常
- 主动关屏：`pmset displaysleepnow` 后背光 `3→0`、显示管理 `4→1`，触发唤醒后恢复 `3/4`

> ⚠️ 0.9.0 与 0.6.1、0.4.6 与 0.3.2 不能混搭。回滚旧组合时必须同时还原 EFI（旧 WEX + 旧带 `V1.4.1 Mod` 的 AMFIPass）并重装 Graphics 0.3.2。
> ⚠️ WEX 0.9.0 官方仍未合并 Tiger Lake 系统深睡 CSB 修复；电源守护必须保留。

---

## 关键改动 1：触摸板（ACPI Patch，必须保留）

`TableSignature = DSDT`，`Count = 1`

```text
a. Comment: TPAD _CRS skip OSYS<0x07DC early return
   Find:    95 4F 53 59 53 0B DC 07 A4 53 42 46 49
   Replace: 95 4F 53 59 53 0B 00 00 A4 53 42 46 49

b. Comment: TPAD _CRS: return SBFB+SBFG (I2C + GPIO int)
   Find:    A0 0D 00 A4 84 53 42 46 42 53 42 46 47
   Replace: A0 0D 01 A4 84 53 42 46 42 53 42 46 47
```

**原理**：本机 `TPAD._CRS` 是

```asl
If (OSYS < 0x07DC) Return (SBFI)      // 只有中断，没有 I2C 描述符
If (Zero)          Return (SBFB+SBFG) // 死代码
Return (SBFB + SBFI)
```

macOS 下 `OSYS` 恒为 `0x03E8`（因为没有 `_OSI→XOSI` 补丁），只返回 `SBFI`，
VoodooI2C 找不到 `0x8E` I2C 描述符 → nub 初始化失败 → `VoodooI2CHID` 不加载。

这两条只改 `TPAD` 自身，不动全局 `OSYS`（避免影响电池/散热等 39 处分支）。
地址 `0x2C` 是运行时由 `CreateWordField(SBFB, 0x10, ADR0)` 写入的。

配合 boot-args：`-vi2c-force-polling`（原因见改动 3）。

---

## 关键改动 2：蓝牙（Tahoe 专用）

官方 IntelBTPatcher 2.4.0（2024-02）内置内核版本上限是 Sequoia，
在 Tahoe 上直接失效 → `bluetoothd` 崩溃循环（`EXC_GUARD`）→ 蓝牙永远 Off / `BCM_4350C2`。

**修复：**

| Kext | 版本 | 备注 |
| --- | --- | --- |
| `IntelBluetoothFirmware.kext` | 2.5.3 | lshbluesky 的 Tahoe build |
| `IntelBTPatcher.kext` | 2.5.3 | 同上 |
| `BlueToolFixup.kext` | 2.7.2 | 保持官方版本 |

> ✗ 不要装 `IntelBluetoothInjector.kext`（与 BlueToolFixup 冲突）

**NVRAM**（`Add` 和 `Delete` 都要加）：

```text
GUID 7C436110-AB2A-4BBB-A880-FE41995C9F82
  bluetoothExternalDongleFailed   = 00
  bluetoothInternalControllerInfo = 0000000000000000000000000000（14 字节）
```

> ⚠️ OpenCore 的 `NVRAM > Delete` 是 `{GUID: [变量名...]}` 的字典，不是数组。

**实测结果**：`Address F0:9E:4A:61:C0:19` / `State On` / `Firmware v8787` / 崩溃报告 0

**来源：**

- <https://github.com/OpenIntelWireless/IntelBluetoothFirmware/issues/505>
- <https://github.com/lshbluesky/IntelBluetoothFirmware/releases>（v2.5.3）

---

## 关键改动 3：触摸板为什么用 polling

`GPI0`（`_HID = INT34C5`）需要 `VoodooGPIOTigerLakeLP` 类，但 VoodooGPIO 1.1 的
二进制里没有这个类（所谓"魔改版"只改了 `Info.plist` 的匹配列表，
所以日志里出现 `Could not find GPIO controller, exiting`）。

加 `-vi2c-force-polling` 让 nub 跳过 GPIO，HID 驱动改走轮询。

---

## 关键改动 4：充电状态去抖（SSDT-PSRDBG）

满电后系统会反复以为电源被拔插、不停播放"充电"音效。原因是 EC 查询 `_Q37`
触发 `Notify(ACAD, 0x80)` 后，macOS 立刻读 `ACAD._PSR`，而 EC 状态字节在
改写瞬间会把 `ADPT`（AC 在位）读成 0，1 秒后又读回 1。

处理方式：

```text
ACPI > Patch（仅 DSDT，Count = 1）:
  Find:    5F 50 53 52   ("_PSR")
  Replace: 58 50 53 52   ("XPSR")

ACPI > Add: SSDT-PSRDBG.aml
```

新的 `_PSR` 只在"从 AC 掉下来"时多等 2500ms 再确认一次，
电池模式下不引入任何延时。源码与说明见
[acpi-psr/](../acpi-psr/)，完整分析见 [FAQ 第 11 条](../FAQ.md#11-充满电后反复响充电提示音)。

> 代价：真实拔掉电源后，状态栏约 2.5 秒才切到电池；插回是立即的。

---

## 关键改动 5：亮度快捷键与 Tiger Lake 冷启动 PWM 修复（2026-12-28）

### 5.1 BrightnessKeys

| 项目 | 内容 |
| --- | --- |
| Kext | `BrightnessKeys.kext` 1.0.3（acidanthera/BrightnessKeys） |
| 位置 | `Kernel > Add` 中 `WhateverXe` 之后，`Enabled = true` |
| 作用 | 把 ACPI 亮度键事件（`0x86`/`0x87`）转成 NX 亮度上调/下调事件 |

本机 F5（降低）/ F6（提高）调节亮度实测正常，每次 1/16 步进。

### 5.2 问题：冷启动最大亮度只有约 18.5%

- Tiger Lake 冷启动时 BIOS 把 PCH PWM 周期 `0xC8254` 留在 `0x17700`（96000）。
- WhateverXe 按 `controller+0xE60 = 0x4571`（17777）计算 duty 并直接写入 `0xC8258`，最大 duty 只有 `17777/96000 ≈ 18.5%`。
- 因此 F5/F6 看起来能调，但到顶时背光远未达到面板最大亮度；对应上游 `b00t0x/WhateverXe` issue #325，官方 0.9.0 未包含修复。

### 5.3 本机补丁

基于官方 WhateverXe 0.9.0 源码（tag `0.9.0`），仅修改 `WhateverXe/kern_xe.cpp` 的 `wrapTGLRegisterWrite`：写 `0xC8258` 前，用 `orgTGLRegisterRead` 读取实际 `0xC8254`，把 duty 从目标周期等比缩放到实际周期（四舍五入并 clamp 到 `curPeriod`）。

- 不改 `0xC8250/0xC8254` 周期寄存器；`curPeriod == targetPeriod` 时自动跳过（睡眠唤醒后周期一致）。
- 生效条件：`tglActive`、`reg == 0xC8258`、`orgTGLRegisterRead` 可用、`ctl+0xC40 == access`（控制器匹配）、周期范围 `100..0x100000`、`value <= targetPeriod`。
- 没有加 `panel.valid && pwmPresent` 前置判断：本机 VBT 解析为 `Conflict`，`firmwarePorts.panel.valid = 0`，加上会直接失效。
- 补丁文件与构建说明见 [`../patches/`](../patches/)。

### 5.4 二进制与校验

```text
官方 WhateverXe 0.9.0  SHA-256: 3f5af800b8dab5b435e56da0bfdce9f4dcf39cc117ddb330107904f715948989
本机修复版           SHA-256: 9942278f9ed0f9b5b5bb3df49d401652f68c69550a56f9476d9bbca57a435917
```

构建使用官方 `tools/build.py --release`，`CFBundleVersion` 保持 `0.9.0`；补丁前后 `kern_xe.cpp` 的 SHA-256 记录在 `patches/README.md`。

### 5.5 重启后实测（2026-12-28）

- 加载的 WhateverXe UUID：`D4AB1E21-4C21-3DA9-AEAA-D8C88ED8AE59`
- `TGLBacklightPWM`：duty `0x1763E`（95806）/ period `0x17700`（96000），占空比约 99.8%
- DisplayServices：`brightness=1.0`、`linear=1.0`
- ioreg：`brightness=1024/1024`、`linear-brightness=65403/65403`（`bklt` 固定显示 65403，不作为亮度依据）
- 电源策略未改动：`SleepDisabled=1`、`displaysleep=0`、`lowpowermode=0`

> F5/F6 长按到顶时 HUD 白条会停在略短于点按到顶的位置（约 3px / 1.4%），但实际亮度已到顶；原因与逐帧数据见 [FAQ 第 15 条](../FAQ.md#15-f5f6-亮度键与最大亮度长按后亮度条为什么比点按短一点)。
> 回滚：换回官方 0.9.0 `WhateverXe` 二进制即可（BrightnessKeys 可保留），但冷启动最大亮度会回到约 18.5%。

---

## ⚠️ 重要：只恢复 EFI 不够

触摸板依赖系统盘：

```text
/Library/Extensions/
  VoodooI2C.kext 2.9.1（已打 Tiger Lake PCI ID 0xA0E8 补丁）
  VoodooGPIO.kext 1.1
  VoodooI2CServices.kext
  VoodooInput.kext 1.1.7
  VoodooI2CHID.kext
  AppleIntelTGLCompat.kext（0.8.1）/ AppleIntelTGLGraphics.kext（16.0.32）/
  AppleIntelTGLGraphicsFramebuffer.kext（16.0.32）（WEX Graphics 0.4.6）

/Library/KernelCollections/AuxiliaryKernelExtensions.kc
  （Graphics 0.4.6 安装包会自动 kmutil 重建；OC 里 VoodooI2C 注入已全部禁用）

声音依赖 OCLP 的 Modern Audio 根补丁（AppleHDA）
```

蓝牙完全在 EFI 里（kext + NVRAM），恢复 EFI 即可。

**重装系统后：**

1. 把 5 个 Voodoo kext 拷到 `/Library/Extensions`
2. 重建 AuxKC（配方见仓库根目录 [命令.md](../命令.md)）
3. 装 WEX Graphics pkg（**0.4.6**，配套 WhateverXe **0.9.0**）
4. 装 OCLP Modern Audio 根补丁
5. 重启

---

## 恢复 / 部署

**覆盖外置盘 ESP：**

```bash
sudo diskutil mount disk2s1
sudo ditto EFI /Volumes/EFI/EFI
diskutil unmount disk2s1
```

**写内置盘 ESP（脱离 U 盘，与 Windows 共存）：**

```bash
sudo diskutil mount disk0s1        # 当前是 SYSTEM_DRV
# 保留 /Volumes/SYSTEM_DRV 里的 EFI/Microsoft，
# 把本 EFI 的 BOOT/OC 合并进去，再用 BIOS 指向该 ESP
```

---

## 关键配置摘要

**boot-args：**

```text
-v keepsyms=1 -no_compat_check -allow3d -disablegfxfirmware \
-btlfxallowanyaddr -igfxdvmt debug=0x100 alcid=11 -vi2c-force-polling \
-amfipassbeta
```

**DeviceProperties：**

```text
PciRoot(0x0)/Pci(0x2,0x0):
  framebuffer-patch-enable = 01000000
  framebuffer-stolenmem    = 0000c003
  hda-gfx                  = onboard-1

PciRoot(0x0)/Pci(0x1f,0x3):
  layout-id = 0b000000 (11)
```

**NVRAM：**

```text
boot-args（同上）
bluetoothExternalDongleFailed   = 00
bluetoothInternalControllerInfo = 14 字节 0
csr-active-config = 03080000
prev-lang:kbd     = en-US:0
```

**ACPI 启用：**

```text
SSDT-AWAC / SSDT-EC-USBX-LAPTOP / SSDT-HPET / SSDT-PNLF-CFL /
SSDT-RHUB / SSDT-UIAC / SSDT-NameS3-disable / SSDT-PLUG-_SB.PR00 /
SSDT-OCGPI0-GPHD / SSDT-OC-XOSI / SSDT-PSRDBG
```

**ACPI 禁用：**

```text
SSDT-PLUG / SSDT-OCBAT1-YOGA14S2021 / SSDT-BATS-YOGA14S2021 /
SSDT-OCI2C-TPXX-YOGA14S2021 / SSDT-TPD0-GPIO-YOGA14S2021
```

**ACPI Patch 共 10 条：**

- 禁用：`_BIF→XBIF`、`_BST→XBST`
- 启用：HPET `_CRS→XCRS`、RTC IRQ8、TIMR IRQ0、`PNLF→XNLF`、`_S3_→XS3_`、
  `TPAD skip OSYS`、`TPAD return SBFB+SBFG`（后两条是本机新增）、
  `ACAD _PSR→XPSR`（配合 `SSDT-PSRDBG` 做充电状态去抖）

**UEFI / Input / Tools：**

```text
UEFI > Input:
  KeySupport        = true
  KeySupportMode    = V1
  PointerSupport    = false

Misc > Tools:
  Reset NVRAM (CleanNvram.efi) = 启用
  OpenShell                    = 隐藏（Enabled = false）

Misc > Security:
  AllowSetDefault       = true
  RequestBootVarRouting = true
  LauncherOption        = Full
```

> `LauncherOption = Full` 适合把 OpenCore 装进内置 ESP 的用法；
> 如果直接从 U 盘引导，建议改为 `Disabled`（个别固件会把 OpenCore
> 启动项当成唯一可见项）。详见 [FAQ 第 13 条](../FAQ.md#13-f12-里没有-opencore--怎么让-windows-成为默认启动项)。

`OC/Kexts` 里 VoodooI2C 相关条目全部禁用（走 `/Library/Extensions` + AuxKC）。

---

## ⚠️ 系统电源策略（不在 EFI 里，重装后必须重设）

```bash
sudo pmset -a sleep 0 displaysleep 0 disksleep 0 \
              hibernatemode 0 standby 0 autopoweroff 0 powernap 0 \
              disablesleep 1
```

`SleepDisabled = 1`（持久化于 `/Library/Preferences/com.apple.PowerManagement.plist`）

### 重要（2026-11-05 发现并修复）

上面这条 `pmset` 虽然立即生效，但 **每次开机 `powerd` 初始化时都会把
`SleepDisabled` 清回 0**（plist 也写回 `false`）→ 合盖就会真的睡眠 → 唤醒黑屏。

一次性脚本 / 延迟脚本都追不上（实测 `00:37:20` 设置，`00:37:29` 被清回）。
所以改成**常驻循环守护**（`KeepAlive`，每 2 秒校验一次）：

```text
/usr/local/bin/xiaoxin-power-policy.sh
/Library/LaunchDaemons/local.xiaoxin.powerpolicy.plist
日志：/var/log/xiaoxin-powerpolicy.log
```

**安装**（重装系统后必须重做，文件副本在仓库根目录的 [`power-policy/`](../power-policy/) 里）：

```bash
sudo cp xiaoxin-power-policy.sh /usr/local/bin/
sudo chmod 755 /usr/local/bin/xiaoxin-power-policy.sh
sudo xattr -c /usr/local/bin/xiaoxin-power-policy.sh

sudo cp local.xiaoxin.powerpolicy.plist /Library/LaunchDaemons/
sudo chown root:wheel /Library/LaunchDaemons/local.xiaoxin.powerpolicy.plist
sudo chmod 644 /Library/LaunchDaemons/local.xiaoxin.powerpolicy.plist

sudo launchctl load -w /Library/LaunchDaemons/local.xiaoxin.powerpolicy.plist
```

> 新版 `launchctl bootstrap system` 在本机报 `Input/output error`，用旧式 `load -w` 正常。

**验证**（2026-11-05 00:45 重启后实测）：

```text
pmset -g | grep SleepDisabled    → 1          ✅
launchctl list | grep xiaoxin    → 有 PID      ✅
手动改 0 → 2~4 秒内自动回到 1                  ✅
开机后 launchd 自动拉起（runs = 1，KeepAlive）  ✅
```

### 原因与 2026-12-27 状态更新（整机深睡仍禁用）

WEX 0.6.1 时代主动关屏后唤醒，驱动日志：

```text
[IGFB][ERROR][AUX] ddi = 0 Time out: 0x5d40023f
[IGFB][ERROR][LINK_TRAINING] Phase 1 of link training failed
[IGFB][ERROR][DISPLAY] FB0: Hardware mode set failed / FB0 is not enabled
```

即 AUX 通道未恢复 → 链路训练失败 → 显示器被标记 offline。

已排除：背光（`bklt` 恒 65403）、PSR（`-nopsr` 无效）、DVMT（60MB + `-igfxdvmt` 正确）。
WEX README 明确：*full system sleep/wake unverified*。

**2026-12-27 升级 WEX 0.9.0 + Graphics 0.4.6 后：**

- 主动关屏/显示休眠已在本机实测通过：`pmset displaysleepnow` 后 `AppleBacklightDisplay` 电源状态 `3→0`、`IODisplayWrangler` `4→1`，触发用户活动后恢复到 `3/4`，未再出现 AUX 超时黑屏。
- 但官方 0.9.0 源码仍没有 Tiger Lake 系统深睡 CSB/S0ix 修复（社区 `-wex-tgl-s0-csb-resync` 分支未合并），**整机深度睡眠/合盖睡眠的唤醒风险依然存在**。
- 因此 `SleepDisabled=1` 的电源守护继续保留，取消任何整机睡眠；显示休眠可由系统正常处理。

**合盖实测通过（2026-11-04 23:19）：**

```text
合盖全程 framebuffer CurrentPowerState=2，pmset 无 "Display is turned off"
→ macOS 不走显示休眠，面板由 EC 断电，开盖即亮。
```

### 使用限制

- 合盖可用，但系统继续运行（发热/耗电），别长时间合盖收纳
- 主动关屏/显示休眠在 0.9.0 已实测可唤醒；但仍保持 `displaysleep 0`，不要依赖系统自动进入整机深睡
- 长时间收纳先关机；万一黑屏长按电源键

---

## 引导方式（内置 ESP / U 盘 / 默认启动项）

本机最终方案：OpenCore 装在**内置 ESP**（`disk0s1`，卷标 `SYSTEM_DRV`），
固件里的 `Windows Boot Manager` 条目通过 bcdedit 指向 `\EFI\OC\OpenCore.efi`：

- `EFI/OC` + `EFI/Boot/bootx64.efi` 来自本仓库的 `EFI/` 目录；
- `EFI/Microsoft` 保持原样，Windows 仍可从 OC 菜单启动；
- `LauncherOption = Full`：OC 首次启动后会在 NVRAM 生成最高优先级的
  `OpenCore` 启动项；
- `Timeout = 10`：默认停在 Windows，10 秒无操作自动进入。

**设置默认启动项**：在 OC 菜单里高亮 Windows → `CTRL + Enter`；
V1 键盘模式下修饰键可能无效，改为**按住 `=` 再按 Enter**。

**从 U 盘使用**：把 `EFI/` 复制到 U 盘 ESP 即可；建议把 `LauncherOption`
改为 `Disabled`，避免个别固件（如 Intel Visual BIOS）只显示 OpenCore 条目。

**恢复 Windows 直接启动**（管理员 CMD）：

```cmd
bcdedit /set {bootmgr} path \EFI\Microsoft\Boot\bootmgfw.efi
```

**引导界面键盘**：`KeySupportMode = V1`；若热重启后键盘失灵，彻底关机再开机。
**触摸板**在引导界面不可用（仅 I2C，固件无 PS/2 鼠标接口）。

---

## 目录内容

| 路径 | 说明 |
| --- | --- |
| `EFI/` | 完整可用 EFI（源自内置 ESP，2026-12-27 升级后并已脱敏） |
| [`../power-policy/`](../power-policy/) | 电源守护脚本 + LaunchDaemon + README（重装后手动安装） |
| `README.md` | 本文件 |
| [`../checksums.txt`](../checksums.txt) | `EFI/` 内全部文件的 SHA-256 |

## 历史备份

| 备份 | 说明 |
| --- | --- |
| ~~EFI-Tahoe26.7.1-触摸板OK-20261104-0018~~ | 已删；触摸板可用、蓝牙未修 |
| ~~EFI-Tahoe26.7.1-全功能-20261104-0040~~ | 已删；蓝牙可用、无合盖结论 |
| `EFI-26.7.1-加速可用-20261101`（旧机器） | 显卡加速刚打通 |
| `/Volumes/EFI/config.plist.bak-20261103-072537` | 本轮改动前的 config |
| `/Volumes/EFI/kexts-backup-20261104-003238` | 官方 2.4.0 蓝牙 kext |

---

## 附加（2026-11-04 23:30~23:59）：外接显示实测不可用

### 板载 HDMI（DDI 1）

```text
[IGFB][ERROR][AUX] ddi = 1 Time out: 0x5d40023f（每 4ms 重试，循环）
sinkCount = 0；sinkCountChanged = 0
```

拔掉 HDMI 线后日志照旧刷、HPD 0/1 抖动 → 与线/显示器无关，DDI 1 的 AUX 驱动层未起来。

### USB-C → HDMI 转接头（DDI 3）热插拔

```text
ddi 3 isHPDLow = 0 sinkCount = 1 sinkCountChanged = 1
AGDP VendorEventHandler Port: 4 Event:Insert
```

之后只有每 30 秒一次的 `BRINGUP` 重试，不生成 `display0`，无画面。

### USB-C 冷启动（插着转接头开机）

全程没有出现过 `ddi 3` / `sinkCount = 1` → 开机时识别不到。

### 已排除

HDMI 线、显示器、接口（换线 / 换口 / 换显示器都试过，同一套设备在别的电脑正常）。

### 尝试过且无效的 boot-args（已全部回滚）

| 参数 | 作用 |
| --- | --- |
| `-nopsr` | 关 PSR |
| `-noDC9` | 禁止显示引擎进 DC9 |
| `-noAUXDelay` | 去掉 AUX 延迟 |

### 驱动自身未实现的部分（日志原文）

```text
[IGFB][WARN][BRINGUP] Bringup TODO: implement link rate determination from HW values
[IGFB][WARN][BRINGUP] Bringup TODO: implement drive strength determination from HW values
```

WEX changelog 中 Tiger Lake 的外部输出只写了 *USB-C DisplayPort Alt Mode output*；
README 里的 "HDMI" 来自其他测试机型（那些机型 HDMI 直连 DDI）。

**结论：外接显示器在这台机器上不可用。需要多屏只能用其它设备。**

### 2026-12-27 升级后更新

升级到 WhateverXe 0.9.0 + Graphics 0.4.6 后，Tiger Lake 的 HDMI / USB-C 外接显示仍属于上游未解决项（TGL HDMI 相关 issue 仍为 open）。本次升级未在本机重新接外接屏实测；按上游状态与既有实测，外接显示预期仍不可用。
