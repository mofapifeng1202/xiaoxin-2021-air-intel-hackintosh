# 本机补丁：WhateverXe 0.9.0 Tiger Lake 冷启动 PWM duty 缩放

## 问题

Tiger Lake 冷启动时，BIOS 可能把 PCH PWM 周期寄存器 `0xC8254` 留在
`0x17700`（96000），而 WhateverXe 按 `controller+0xE60 = 0x4571`（17777）
计算 duty 并直接写入 `0xC8258`。最大占空比因此只有约
`17777 / 96000 ≈ 18.5%`，表现为 F5/F6 能调亮度但到顶时仍远低于面板最大亮度。

上游问题：[b00t0x/WhateverXe#325](https://github.com/b00t0x/WhateverXe/issues/325)。
官方 0.9.0 未包含该修复。

## 补丁内容

补丁文件：[WhateverXe-0.9.0-tgl-pwm-duty-scale.patch](WhateverXe-0.9.0-tgl-pwm-duty-scale.patch)

基于官方 WhateverXe tag `0.9.0`，仅修改 `WhateverXe/kern_xe.cpp` 的
`wrapTGLRegisterWrite`：在写入 `0xC8258` 前，通过 `orgTGLRegisterRead`
读取实际周期 `0xC8254`，把 duty 从目标周期 `controller+0xE60` 等比缩放到
实际周期（四舍五入并 clamp 到实际周期）。

- 不修改 `0xC8250/0xC8254` 周期寄存器本身；`curPeriod == targetPeriod` 时自动跳过
  （睡眠唤醒后周期一致则无需缩放）。
- 生效条件：`tglActive`、`reg == 0xC8258`、`orgTGLRegisterRead` 可用、
  `ctl+0xC40 == access`（控制器匹配）、周期范围 `100..0x100000`、
  `value <= targetPeriod`。
- 未加 `panel.valid && pwmPresent` 前置判断：本机 VBT 解析为 `Conflict`，
  `firmwarePorts.panel.valid = 0`，加上会直接失效。

## 应用与构建

在官方 `0.9.0` 源码根目录执行：

```bash
patch -p1 < /path/to/WhateverXe-0.9.0-tgl-pwm-duty-scale.patch
python3 tools/build.py --release --output <build-dir>
```

产物为 `WhateverXe.kext`（`CFBundleVersion` 保持 `0.9.0`）。本仓库 `EFI/` 中
发布的即为此构建产出的二进制。

## 校验值（SHA-256）

| 文件 | 官方 0.9.0 | 本机修复版 |
| --- | --- | --- |
| `WhateverXe/kern_xe.cpp` | `a8202d2f6a330344bce3c959ea279829c550d6076ee20513b2c7bb235ff2a536` | `3a975e67a61b77e6b27a0d842ba3575e122ead680f49fb629c3b307f1285770e` |
| `WhateverXe.kext/Contents/MacOS/WhateverXe` | `3f5af800b8dab5b435e56da0bfdce9f4dcf39cc117ddb330107904f715948989` | `9942278f9ed0f9b5b5bb3df49d401652f68c69550a56f9476d9bbca57a435917` |

## 实测（2026-12-28 重启后）

- 加载的 WhateverXe UUID：`D4AB1E21-4C21-3DA9-AEAA-D8C88ED8AE59`
- `TGLBacklightPWM`：duty `0x1763E`（95806）/ period `0x17700`（96000），约 99.8%
- DisplayServices：`brightness=1.0`、`linear=1.0`
- ioreg：`brightness=1024/1024`、`linear-brightness=65403/65403`

## 回滚

把 `EFI/OC/Kexts/WhateverXe.kext` 换回官方 0.9.0 二进制（`3f5af800...`）即可；
`BrightnessKeys.kext` 可保留，但冷启动最大亮度会回到约 18.5%。
本修复不涉及电源策略，整机深度睡眠仍由电源守护禁用。
