# mahjongkit — LaTeX 中的麻将排版

[![Licence: LPPL 1.3 or later](https://img.shields.io/badge/licence-LPPL%201.3%20or%20later-blue.svg)](https://www.latex-project.org/lppl/lppl-1-3/)
[![LaTeX3](https://img.shields.io/badge/LaTeX3-expl3-008080.svg)](https://www.latex-project.org/latex3/)
[![CTAN: mahjongkit](https://img.shields.io/badge/CTAN-mahjongkit-blue.svg)](https://ctan.org/pkg/mahjongkit)
![Version: 1.1.2](https://img.shields.io/badge/version-1.1.2-blue.svg)

**版本 1.1.2（2027-01-02）：**新增 MCR 前方副露行与 `table.meld-placement=auto|hand|front|left`，补充宣言遮挡说明。

[English](README.md) · [简体中文](README-zh.md) · [日本語](README-ja.md)

[快速开始](#快速开始) · [示例](#示例) · [安装](#安装) · [功能](#功能) · [命令](#命令) · [文档](#文档) · [许可与署名](#许可与署名)

![mahjongkit — LaTeX 中的麻将排版：日式牌面的四行牌谱与四人俯视牌桌，上方两枚插画牌，背景为淡金色「麻雀」水印](mahjongkit-banner.png)

**mahjongkit** 用一套紧凑的扩展 MPSZ 记号，排版日式与中式麻将的手牌、牌河、
牌谱和牌桌图，从行内牌张一直到四人或三人的俯视牌桌。

## 快速开始

```latex
\documentclass{article}
\usepackage[inter-tile-skip=1pt]{mahjongkit} % 牌间距默认为 0pt
\begin{document}
% 行内牌张与暗牌组
\mjtiles{123m456p789s\quad<123p>}
% 带一处吃牌的完整手牌（2s 为被鸣的牌）
\mjhand{123m456p789s11z; -234s}
% 叠放牌张（加杠 / 自定义叠放）
\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}
% 牌谱
\begin{mjrecord}
  deal    = 245788m259p169s3z5z,
  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},
  discard = {9s, 5z, 3z, 2p, 9s, 2m},
  final   = 34578m456p68s/-678m
\end{mjrecord}
\end{document}
```

自定义牌写作 `c[name]`，可映射到自定义牌 PDF 的某一页，或映射到已有的牌：

```latex
% 向自定义牌组添加一张百搭牌页，并在记号中使用
\mjdeftileset{mytiles}{
  tile-pdf = my-tiles.pdf,
  page-map = {1m=12, 5p=5, 9p=27, X=40, c[joker]=17}
}
\mjsetup{tile-set=mytiles}
\mjtiles{1m c[joker] 9p; -c[joker]; Cqc[joker]; 5[c[joker]]5p}

% 或者直接把自定义名称设为已有牌的别名
\mjdeftile{myjoker}{alias=Wh}
\mjtiles{c[myjoker]}
```

内置的百搭牌为 `Jok`（日式与中式牌组均有其牌面）；上面的 `c[joker]` 只是自定义牌的示例。

## 示例

下面每幅图都是其旁记号的一次渲染结果。[手册](https://ctan.org/pkg/mahjongkit)
中有完整的示例。

### 牌组与牌面

| 示例 | 渲染结果 |
| --- | --- |
| **日式数牌（`jp`）**<br>`\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![日式数牌](mahjongkit-gallery-tiles-jp-suits.png) |
| **日式字牌（`jp`）**<br>`\mjtiles{E S W N Wh G R}` | ![日式字牌](mahjongkit-gallery-tiles-jp-honours.png) |
| **中式数牌（`cn`）**<br>`\mjsetup{tile-set=cn}\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![中式数牌](mahjongkit-gallery-tiles-cn-suits.png) |
| **中式字牌（`cn`）**<br>`\mjsetup{tile-set=cn}\mjtiles{E S W N Wh G R}` | ![中式字牌](mahjongkit-gallery-tiles-cn-honours.png) |
| **赤牌变体**<br>`\mjtiles{r5m r5p r5s rE rWh}` | ![赤牌变体](mahjongkit-gallery-tiles-red.png) |
| **花牌 `1f`–`8f`**<br>`\mjtiles{1f2f3f4f5f6f7f8f}` | ![八张花牌](mahjongkit-gallery-tiles-flowers.png) |
| **牌背 `X`**<br>`\mjtiles{X}` | ![牌背](mahjongkit-gallery-tiles-back.png) |

### 记号与副露

| 示例 | 渲染结果 |
| --- | --- |
| **行内牌张与暗牌组**<br>`\mjtiles{123m456p789s\quad<123p>}` | ![行内牌张与暗牌组](mahjongkit-gallery-notation-inline.png) |
| **带吃牌的手牌**<br>`\mjhand{123m456p789s11z; -234s}` | ![带吃牌的手牌](mahjongkit-gallery-notation-hand.png) |
| **叠放牌张（加杠）**<br>`\mjhand{5[r5p]55p}` | ![叠放牌张](mahjongkit-gallery-notation-stacked.png) |
| **加杠与自定义叠放**<br>`\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}` | ![加杠与自定义叠放](mahjongkit-gallery-notation-custom-stack.png) |
| **带标注的牌**<br>`\mjhand{"A"1m}` | ![带标注的牌](mahjongkit-gallery-notation-annotation.png) |
| **暗牌组**<br>`\mjhand{<4r56p>}` | ![暗牌组](mahjongkit-gallery-notation-veil.png) |
| **暗杠**<br>`\mjhand{Cq9p}` | ![暗杠](mahjongkit-gallery-notation-quad.png) |

### 俯视牌桌

| 示例 | 渲染结果 |
| --- | --- |
| **四人立直麻将牌桌（南二局）**<br>`mjtable`，含明示手牌、副露、牌河、宝牌指示牌、立直棒、`rest` 与中央面板 | ![四人立直麻将牌桌](mahjongkit-gallery-tabletop-4p.png) |
| **三人麻将牌桌**<br>`mjtable`，使用 `players=3` 与 `preset=riichi` | ![三人麻将牌桌](mahjongkit-gallery-tabletop-3p.png) |

### 牌谱与牌河

| 示例 | 渲染结果 |
| --- | --- |
| **四行牌谱**<br><pre><code>\begin{mjrecord}<br>  tiles   = {height = 3.6ex},<br>  layout  = {columns = 13},<br>  deal    = 245788m259p169s3z5z,<br>  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},<br>  discard = {9s, 5z, 3z, 2p, 9s, 2m},<br>  final   = 34578m456p68s/-678m,<br>\end{mjrecord}</code></pre> | ![四行牌谱](mahjongkit-gallery-record.png) |
| **独立牌河**<br>`\mjriver[cols=6]{1m,9p,-r5s,1z,3z,<4s>,2m,6p,8s,4z,7m,1p}` | ![独立牌河](mahjongkit-gallery-river.png) |

### 符号

| 示例 | 渲染结果 |
| --- | --- |
| **日式点棒**<br>`\mjstick{10k}`, `\mjstick{5k}`, `\mjstick{1k}`, `\mjstick{500}`, `\mjstick{100}` | ![日式点棒](mahjongkit-gallery-symbols-jp-sticks.png) |
| **中式点棒**<br>`\mjstick{heaven}`, `\mjstick{earth}`, `\mjstick{human}`, `\mjstick{goose}` | ![中式点棒](mahjongkit-gallery-symbols-cn-sticks.png) |
| **场风板**<br>`\mjwind{E}`, `\mjwind{S}`, `\mjwind{W}`, `\mjwind{N}` | ![场风板](mahjongkit-gallery-symbols-winds.png) |
| **骰子**<br>`\mjdice{1,2,3,4,5,6}` | ![骰子各面](mahjongkit-gallery-symbols-dice.png) |
| **带圈数字与减号**<br><code>\mjcircnum{1}\mjcircnum{2}\mjcircnum{3}</code><br><code>\mjcircnum{4}\mjcircnum{5}\mjcircnum{6}</code><br><code>\mjcircnum{7}\mjcircnum{8}\mjcircnum{9}</code><br><code>\qquad\mjminus</code> | ![带圈数字与减号](mahjongkit-gallery-symbols-circles.png) |

## 安装

**通过 TeX 发行版或 CTAN 安装。** `mahjongkit` 已在
[CTAN](https://ctan.org/pkg/mahjongkit) 上发布。TeX Live 用户可执行：

```bash
tlmgr install mahjongkit
```

也可以使用所用 TeX 发行版的包管理器（MiKTeX、TeX Live Manager 或系统包管理器）
安装。安装后，用以下命令打开手册：

```bash
texdoc mahjongkit
```

**通过 TDS 包安装。** 如果已有 `mahjongkit.tds.zip`，将其解压到
`texmf`、`TEXMFLOCAL` 或 `TEXMFHOME` 目录树中，并刷新文件数据库：

```bash
unzip mahjongkit.tds.zip -d "$(kpsewhich -var-value TEXMFHOME)"
mktexlsr
```

**手动安装。** 运行 `latex mahjongkit.ins` 生成 `mahjongkit.sty`，
然后将文件放入 TDS 目录树：

```text
tex/latex/mahjongkit/:     mahjongkit.sty,
                           mahjongkit-tiles-jp.pdf, mahjongkit-tiles-cn.pdf,
                           mahjongkit-tile-bodies.pdf,
                           mahjongkit-face-overlays.pdf,
                           mahjongkit-sticks.pdf,
                           mahjongkit-auxiliary-symbols.pdf
doc/latex/mahjongkit/:     mahjongkit.pdf, mahjongkit-zh.pdf, mahjongkit-zh.tex,
                           mahjongkit-ja.pdf, mahjongkit-ja.tex,
                           mahjongkit-i18n-zh.tex, mahjongkit-i18n-ja.tex,
                           mahjongkit-i18n-zh.pdf, mahjongkit-i18n-ja.pdf,
                           README.md, README-zh.md, README-ja.md,
                           THIRD-PARTY.md, LICENSE,
                           mahjongkit-banner.png,
                           mahjongkit-gallery-*.png
source/latex/mahjongkit/:  mahjongkit.dtx, mahjongkit.ins, mahjongkitdoc.sty
```

如有需要，运行 `mktexlsr`。

## 功能

- **同一套记号。** 扩展 MPSZ 可驱动行内牌张、手牌、牌河、牌谱和牌桌。
  数牌、字牌、花牌、赤牌变体、牌背、百搭牌（`Jok`）以及问号牌（`?`）在任何
  位置都可使用；`<...>` 表示暗牌，`(...)` 控制间距，标注位于牌张上方，`Cq`
  排出一组暗杠。行内手牌与牌谱可用 `//` 分隔副露；牌桌座位使用 `melds` 键。
- **俯视牌桌。** `mjtable` 绘制四人或三人牌桌，包含暗手牌、明副露与暗副露、
  牌河、宝牌与里宝牌指示牌、立直棒、剩余牌数与中央面板。分组键覆盖
  `players`、风位、`round`、`counters`、`dice`、`stick-stack`、`rest`、
  `tiles`、`table` 与 `panel`；每个座位的键包括 `hand`、`melds`、`river`、
  `flowers`、`score`、`hand-state`、`riichi` 与 `declare`。`preset` 键
  （`riichi` 或 `mcr`）提供版面默认值，`rest={base=auto}` 自动计算剩余牌数。
- **牌谱与牌河。** `mjrecord` 根据 `deal`、`draw`、`discard` 和 `final`
  生成四行表格，支持吃/碰/杠/荣/自摸/立直标记、花牌与拔北条目，以及可选的
  `notes`。`\mjriver` 排出独立的牌河。
- **Unicode 牌面字符。** 在 XeLaTeX 和 LuaLaTeX 下，可直接书写 Unicode
  麻将牌区段（`U+1F000`–`U+1F02B`）的字符作为牌面字面量。映射会为
  `\mjtilelist`/`\mjmarkedtilelist` 与分类器生成规范的 ASCII 名称；末尾的
  `U+FE0F` 变体选择符会被自动吞掉。pdfLaTeX 与 DVI 模式下仍使用 ASCII 记号。
- **自定义牌组与牌。** 用 `\mjdeftileset` 注册多页 PDF 牌组；可将 `c[name]`
  映射为别名、页码或 `page-map` 条目，并可选附带 `kind`、`suit`、`rank`
  元数据。`\mjsuitof`、`\mjrankof` 和 `\mjtypeof` 是可展开的牌信息查询。
- **符号与配置。** `\mjstick`/`\mjsticks`、`\mjwind`、`\mjdie`/`\mjdice`、
  `\mjcircnum` 与 `\mjminus` 覆盖额外的牌桌标记。高度、对齐、间距、背景、
  牌组和牌背样式可通过 `\mjsetup` 或宏包选项设置。

## 命令

| 命令 | 用途 |
| --- | --- |
| `\mjtiles[height]{mpsz}` / `\mjhand[height]{mpsz}` | 行内牌张 / 居中展示；默认高度分别为 `3ex` 与 `5ex` |
| `\mjesc{tex}` | 在 MPSZ 中嵌入原始 TeX |
| `\mjsetup{key=value,...}` | 运行时配置与宏包选项 |
| `\mjget{key}` | 可展开地读取 `inline-height`、`inline-align`、`inline-drop`、`inline-raise`、`display-height`、`inter-tile-skip`、`stack-gap`、`tile-set`、`preset` 或 `stick-style` |
| `\mjdeftileset{name}{opts}` | 注册自定义 PDF 牌组（`tile-pdf`、`bg-pdf`、`aspect-ratio`、`page-map`；`page-map` 中的自定义名称以 `c[name]` 使用） |
| `\mjdeftile{name}{opts}` | 将自定义牌 `c[name]` 映射为别名（`alias=...`）或页码（`page=...`，可选 `tile-set=...`，以及可选 `kind`/`suit`/`rank` 元数据） |
| `\mjsuitof{tile}`, `\mjrankof{tile}`, `\mjtypeof{tile}` | 可展开的单张牌花色、点数与类型查询（支持别名、赤牌和自定义牌元数据） |
| `\mjtilelist{mpsz}`, `\mjmarkedtilelist{mpsz}` | 从扩展 MPSZ 记号中提取纯牌名 / 带标记的自包含牌项，只取数据，不排版 |
| `mjrecord` 环境 | 四行牌谱表（`deal`、`draw`、`discard`、`final`、`notes`；`tiles`、`layout`、`labels`、`marks` 组） |
| `\mjrecordmark{code}` | 渲染单个牌谱标记或特殊条目 |
| `\mjriver[opts]{tiles}` | 独立牌河 |
| `mjtable` 环境 | 四人或三人俯视牌桌 |
| `\mjgetcontext{key}` | 读取局数据（`format/round`、`panel.round-text`、`panel.text`）；计数数据仅限 `format/table/*` |
| `\mjsetlocale{k=v,...}` | 本地化标签、标记与格式模板（`label/*`、`mark/*`、`format/*`） |
| `\mjgetlocale{key}` | 读取已保存的本地化值（`label/*`、`mark/*`、`format/*`） |
| `\mjsettablenames{k=v,...}` | 俯视牌桌面板标签的兼容包装 |
| `\mjstick`, `\mjsticks`, `\mjwind`, `\mjcircnum`, `\mjminus` | 点棒、场风板、带圈数字、减号 |
| `\mjdie[height]{face}`, `\mjdice[height]{faces}` | 单个骰面（1–6）/ 以逗号分隔的骰子并排排列 |

常用配置键（也可作为宏包选项）：`inline-height`（`3ex`）、
`inline-align`（`auto` 或 `math`）、`inline-drop`（`0.1em`）、`inline-raise`
（`0pt`）、`display-height`（`5ex`）、`inter-tile-skip`（`0pt`）、
`stack-gap`（`0pt`）、`tile-bg`（`false`）、`tile-set`（`jp`）、
`stick-style`（`center` 或 `ends`）、`veil-pdf`、`veil-face-pdf`、
`back-color`（`none`）和 `back-bg`（`none`）。在 `auto` 模式下，牌底位于
基线下方 `inline-drop` 处；`math` 保持旧的居中对齐并忽略 `inline-drop`。
`em`、`ex` 等相对单位跟随当前字体。完整的命令参考、俯视牌桌键列表与形式
文法见 `mahjongkit.pdf`（参见[文档](#文档)）。

## 与其他宏包比较

[`mahjonggame`](https://ctan.org/pkg/mahjonggame) 是最接近的整桌排版宏包；
[`mahjong`](https://ctan.org/pkg/mahjong) 与
[`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) 则是记号层面的选择。
`mahjongkit` 面向两者的交集：从行内文字到完整牌桌，共用一套 MPSZ 记号和
一套资源，且不依赖 TikZ 或 `ctex`。

| 功能 | **mahjongkit** | [`mahjonggame`](https://ctan.org/pkg/mahjonggame) | [`mahjong`](https://ctan.org/pkg/mahjong) / [`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) |
| --- | --- | --- | --- |
| 行内记号 | 扩展 MPSZ | 自有记号 | MPSZ |
| 整桌示意图 | `mjtable` 环境 | 有 | — |
| 牌谱表 | `mjrecord` 环境 | — | — |
| 独立牌河 | `\mjriver` | — | `\mahjongriver`（`mahjong-tiles`） |
| 单牌 `<...>` 暗牌 | 有 | 单牌覆盖层 | — |
| 牌桌绘制依赖 | 标准 LaTeX `picture` 与 graphics | TikZ、`ctex` | PDF 资源 / `stackengine` |

## 运行要求

支持的引擎：pdfLaTeX、XeLaTeX、LuaLaTeX，或 DVI 模式下的 `latex`。最低
LaTeX 内核版本：2022-06-01（`\NeedsTeXFormat{LaTeX2e}[2022-06-01]`）。
必需的宏包：`expl3`、`xparse`、`array`、`amssymb`、`graphicx`、
`stackengine` 与 `xcolor`。

在 pdfTeX 的 DVI 模式下，仅当本宏包早于 `graphicx` 和 `xcolor` 加载时，
才会自动向它们传递 `dvipdfmx` 选项。若使用其他 DVI 引擎，或在 mahjongkit
之前已加载 `graphicx` 或 `xcolor`，请在加载这两个宏包之前加入以下几行：

```latex
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
```

如果先加载 `graphicx` 或 `xcolor`、再执行上面的 `\PassOptionsToPackage`，同样会失败。

## 文档

`mahjongkit.pdf` 是权威的英文手册，随宏包一起发布；`texdoc mahjongkit`
可打开它。简体中文译本为 `mahjongkit-zh.pdf`，源文件为
`mahjongkit-zh.tex`；日文译本为 `mahjongkit-ja.pdf`，源文件为
`mahjongkit-ja.tex`。中文与日文本地化指南
`mahjongkit-i18n-zh.pdf` 和 `mahjongkit-i18n-ja.pdf`（附带 `.tex` 源文件）
说明了本地化 API（`\mjsetlocale`、`\mjgetlocale`、`\mjgetcontext`、标签与
格式模板），并排版了本地化牌桌和牌谱的完整示例。

## 贡献与反馈

欢迎通过 CTAN 包页面 <https://ctan.org/pkg/mahjongkit> 上的项目与维护者
联系方式提交缺陷报告、功能请求和文档修正。报告问题时，请附上引擎与 TeX Live
版本、宏包版本（1.1.2）以及一个最小示例。本宏包由 Muka Ngae 维护。

## 许可与署名

mahjongkit 依据 LaTeX Project Public License 1.3 或更高版本发布；
完整的 LPPL 1.3c 文本见 [LICENSE](LICENSE)。版权所有 (C) 2025–2027 Muka
Ngae。本作品的 LPPL 维护状态为 `maintained`；当前维护者为 Muka Ngae。

日式牌面资源 `mahjongkit-tiles-jp.pdf`（包括其赤牌页面）改编自 Gutenberg Labo 的
[**GL-MahjongTile**](https://github.com/Gutenberg-Labo/DingbatFonts)，依据
GL-MahjongTile 的上游条款分发：允许不受限制地使用、复制和分发，无论是否修改，
商业或非商业用途均可，条件等同于 M+ 字体许可。中式牌面资源
`mahjongkit-tiles-cn.pdf`（包括其赤牌页面）改编自內木一郎（SyaoranHinata）的
[**I.Mahjong**](https://github.com/SyaoranHinata/I.Mahjong) 字体家族（基于
GL-MahjongTile），依据 M+ 字体许可分发。这两套牌面资源**不属于**
LPPL 许可的作品。完整的署名与上游许可条款见 [THIRD-PARTY.md](THIRD-PARTY.md)。

牌面背景、其他符号 PDF、暗牌覆盖层、重新着色的牌背主体、问号牌面、横幅与
示例图片及可编辑 SVG 源文件（`mahjongkit-banner.svg`、
`mahjongkit-social-preview.svg`），以及 `mahjongkit-social-preview.png`，
均为采用 LPPL 1.3 或更高版本的原创宏包/文档美术作品。横幅使用
[**TeX Gyre Schola**](https://www.gust.org.pl/projects/e-foundry/tex-gyre/schola)
（GUST 字体许可，即 LPPL 1.3c 或更高版本）排印字标，并使用 Lingdong Huang 的
[**QIJI（齊伋體）**](https://github.com/LingDong-/qiji-font)（SIL Open Font
License 1.1）排印「麻雀」水印；版权声明与完整许可条款见
[THIRD-PARTY.md](THIRD-PARTY.md)。两个可编辑 SVG 源文件只保留在仓库中，不进入任何
发行包；社交预览 PNG 仅包含在源码发行包中。`tests/`、`tools/` 和 `showcase/` 下的源码与脚本
（包括 `showcase/classical/assets/seal-riichi.pdf` 与 `_seal-riichi.tex`）
除引用的第三方资源外，同样采用 LPPL 1.3 或更高版本；它们包含在源码发行包中，
但不包含在 CTAN 或 TDS 包中。署名信息见 [THIRD-PARTY.md](THIRD-PARTY.md)，
完整的 LPPL 文本见 [LICENSE](LICENSE)。
