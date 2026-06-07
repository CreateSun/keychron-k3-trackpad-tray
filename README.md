# MacBook-Style Keyboard + Trackpad Tray

京东京造 K3 Max + Apple Magic Trackpad 2 的 MacBook Pro 风格一体化托盘，使用拓竹 A1 Mini 打印。

## 设备信息

| 设备 | 尺寸 |
|------|------|
| 京东京造 K3 Max (Keychron K3 Max) | 306 × 116mm, 84键矮轴 |
| Apple Magic Trackpad 2 | 160 × 115mm, 4.9~10.9mm 楔形 |

## 设计特点

- **高度差 5mm** — 键帽表面比触摸板表面高 5mm，模拟 MacBook 打字体验
- **坡度消除** — 反向楔形支撑抵消 Trackpad 2 的 3° 坡度，使触摸板水平
- **MacBook 布局** — 触摸板仅暴露 160×99mm（MacBook Pro 16" 尺寸）
- **参数化设计** — 所有尺寸在 `dimensions.scad` 中定义，修改一个数字全局生效

## 打印方案

使用拓竹 A1 Mini（180×180×180mm）分 3 块打印：

| 件 | 文件 | 尺寸 |
|----|------|------|
| Piece KL | `piece_kl.stl` | 156 × 122mm |
| Piece KR | `piece_kr.stl` | 156 × 122mm |
| Piece TP | `piece_tp.stl` | 166 × 136mm |

拼接方式：燕尾榫（KL↔KR）+ 定位销钉 + 胶水（KB↔TP）

## 打印参数

| 参数 | 建议值 |
|------|--------|
| 层高 | 0.2mm |
| 填充 | 20-30% |
| 壁线 | 3-4 |
| 支撑 | 不需要 |
| Brim | 5mm |
| 材料 | PLA / PETG |

## 快速开始

1. 打开 `tolerance_test_B.scad`，导出 STL，打印验证燕尾榫公差
2. 用卡尺实测键盘和触摸板尺寸，更新 `dimensions.scad`
3. 导出 3 个 STL，在 Bambu Studio 中切片打印
4. 燕尾榫拼接 KL + KR，定位销钉连接 KB + TP，胶水固定

## 文件说明

| 文件 | 用途 |
|------|------|
| `dimensions.scad` | 所有参数常量（修改此文件调整尺寸） |
| `shapes.scad` | 基础几何模块 |
| `dovetail.scad` | 燕尾榫模块 |
| `keyboard_section.scad` | 键盘区域 Piece KL/KR |
| `trackpad_section.scad` | 触摸板+掌托 Piece TP |
| `macbook_tray.scad` | 主入口（组装/爆炸/分件视图） |
| `piece_kl.scad` / `piece_kr.scad` / `piece_tp.scad` | 各件单独渲染 |
| `tolerance_test.scad` | 燕尾榫公差测试件 |

## 许可

MIT License
