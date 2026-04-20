# Keyfunz 内容数据文件说明

## 文件列表

| 文件 | 说明 | 数量 |
|------|------|------|
| `invitation_codes.txt` | 10000个8位邀请码 | 10000个 |
| `keyboard_keys.json` | 入门模块完整键盘键位 | 26关 |
| `poetry.json` | 小学初中必备古诗词 | 75首 |
| `pinyin.json` | 拼音声母、韵母、音节 | 50关 |
| `english_words.json` | 小学初中必备词汇 | 7年级70关 |
| `english_essays.json` | 英语美文 | 50篇 |

## 内容详情

### keyboard_keys.json - 入门模块26关

| 关卡范围 | 内容 |
|----------|------|
| 1-15关 | 字母键（左手ASDF + 右手JKL; 对称练习） |
| 16-21关 | 数字键 1-9, 0, -, = |
| 22-25关 | 符号键 [, ], ', ., /, \\ |
| 26关 | 空格键 |

不含右侧数字小键盘。

### poetry.json - 75首古诗词

按字数排序（最短在前）：
- 8字：咏鹅
- 20字：静夜思、登鹳雀楼、春晓等
- 28字：悯农、望庐山瀑布等
- 50+字：游子吟、琵琶行等

**JSON 结构（已更新）**：每个 poem 条目包含 `text` 和 `pinyin` 字段：
```json
{
  "text": "床前明月光，疑是地上霜。举头望明月，低头思故乡。",
  "pinyin": "chuang qian ming yue guang yi shi di shang shuang ju tou wang ming yue di tou si gu xiang"
}
```
- `text`：古诗原文
- `pinyin`：**必填字段**，空格分隔的拼音（每个汉字对应一段拼音）
- 生成方式：使用 Python `pypinyin` 库预计算，不可手动编辑

### pinyin.json - 拼音50关

| 阶段 | 关卡范围 | 内容 |
|------|----------|------|
| 声母 | 1-11关 | 23个声母 |
| 单元音 | 12-13关 | a, o, e, i, u, ü |
| 复韵母 | 14-22关 | ai, ei, ui, ao, ou, iu, ie, üe, er |
| 鼻韵母 | 23-31关 | an, en, in, un, ün, ang, eng, ing, ong |
| 综合 | 32-50关 | 声母韵母组合 |

### english_words.json - 7年级70关

| 年级 | 关卡数 | 词汇量 |
|------|--------|--------|
| 三年级 | 10关 | ~100词 |
| 四年级 | 10关 | ~120词 |
| 五年级 | 10关 | ~150词 |
| 六年级 | 10关 | ~180词 |
| 初一 | 10关 | ~200词 |
| 初二 | 10关 | ~220词 |
| 初三 | 10关 | ~250词 |

### english_essays.json - 50篇英语美文

每篇约100词，包括：
- 经典诗歌（The Road Not Taken, If）
- 著名演讲（I Have a Dream）
- 文学节选（The Gift of the Magi, The Little Prince）
- 励志短文（Friendship, Courage, Success）
- 科普短文（The Sun, The Ocean, The Rainforest）

**打字模型（已更新）**：JSON `content` 字段保留原文（含空格），打字时空格被移除后逐字比对，用户不打空格键，UI 通过 `essayWordChips` 记录单词边界来渲染视觉间距。

### invitation_codes.txt

10000个唯一8位邀请码，字符集：
- 大写字母（A-Z，排除O）
- 小写字母（a-z，排除l）
- 数字（0-9，排除0、1）

## 加载方式

在 Flutter 中使用：
```dart
import 'package:flutter/services.dart';
import 'dart:convert';

Future<void> loadData() async {
  final jsonString = await rootBundle.loadString('assets/data/poetry.json');
  final data = json.decode(jsonString);
}
```
