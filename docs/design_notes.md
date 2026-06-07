# MacBook-Style Keyboard + Trackpad Tray — Design Notes

## 项目概述
为京东京造 K3 Max (Keychron K3 Max) 84键矮轴键盘 + Apple Magic Trackpad 2 设计3D打印托盘，模拟 MacBook Pro 16" 的键盘+触摸板一体化布局。

## 核心设计目标
1. **高度对齐** — 键帽表面与触摸板表面齐平（22mm from tray bottom）
2. **坡度消除** — 反向楔形支撑抵消Trackpad 2的3°坡度，使触摸板表面水平
3. **尺寸适配** — 触摸板仅暴露 160×99mm（MacBook尺寸），后方16mm被覆盖

## 关键数学推导

### 高度对齐
```
H_target = tray_floor(3mm) + keyboard_body_front(11mm) + keycap(8mm) = 22mm
触摸板前缘支撑高度 = 22 - 4.9 = 17.1mm
触摸板后缘支撑高度 = 22 - 10.9 = 11.1mm
验证: 17.1 + 4.9 = 22 ✓ / 11.1 + 10.9 = 22 ✓
```

### 坡度补偿
- Trackpad 2楔形: 前4.9mm→后10.9mm（115mm深度，约3°坡度）
- 补偿楔形（托盘内部支撑）: 前17.1mm→后11.1mm（反向6mm落差）
- 结果: 触摸板表面完全水平

### 深度处理
- 触摸板口袋: 160×115mm（完整容纳设备）
- 用户可接触区域: 160×99mm
- 后方16mm: 被托盘后墙覆盖

## 打印方案
- **打印机**: 拓竹 A1 Mini (180×180×180mm)
- **分块**: 3块
  - Piece KL: 156×122mm（键盘左半）
  - Piece KR: 156×122mm（键盘右半）
  - Piece TP: 166×136mm（触摸板+掌托）
- **拼接**: 燕尾榫（KL↔KR）+ 定位销钉+胶水槽（KB↔TP）

## 设备尺寸参考

| 参数 | K3 Max | Magic Trackpad 2 |
|------|--------|------------------|
| 宽度 | 306mm | 160mm |
| 深度 | 116mm | 115mm |
| 前高(薄边) | 11mm | 4.9mm |
| 后高(厚边) | 15mm | 10.9mm |
| 含键帽高度 | ~17mm(前)/~22mm(后) | — |
| USB-C位置 | 左侧，距后缘23mm | — |

## 打印建议
- 先打印燕尾榫公差测试件
- Piece KL/KR: 0.2mm层高, 20%填充, 3壁线, PLA, Brim 5mm
- Piece TP: 0.16mm层高, 30%填充, 4壁线, PLA/PETG, Brim 5mm
- 组装用CA胶（PLA）或环氧树脂（PETG）

## 文件说明
- `dimensions.scad` — 所有参数常量（修改此文件即可调整所有尺寸）
- `shapes.scad` — 基础几何模块
- `dovetail.scad` — 燕尾榫和连接器
- `keyboard_section.scad` — 键盘区域
- `trackpad_section.scad` — 触摸板区域
- `macbook_tray.scad` — 主入口（组装/分件视图切换）
- `piece_kl/kr/tp.scad` — 各件单独渲染（导出STL）
- `tolerance_test.scad` — 公差测试件