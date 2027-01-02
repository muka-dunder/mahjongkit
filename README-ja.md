# mahjongkit — LaTeX で麻雀を組版する

[![Licence: LPPL 1.3 or later](https://img.shields.io/badge/licence-LPPL%201.3%20or%20later-blue.svg)](https://www.latex-project.org/lppl/lppl-1-3/)
[![LaTeX3](https://img.shields.io/badge/LaTeX3-expl3-008080.svg)](https://www.latex-project.org/latex3/)
[![CTAN: mahjongkit](https://img.shields.io/badge/CTAN-mahjongkit-blue.svg)](https://ctan.org/pkg/mahjongkit)
![Version: 1.1.2](https://img.shields.io/badge/version-1.1.2-blue.svg)

**バージョン 1.1.2（2027-01-02）：**MCR の前方副露行、`table.meld-placement=auto|hand|front|left`、宣言の重なりに関する記述。

[English](README.md) · [简体中文](README-zh.md) · [日本語](README-ja.md)

[クイックスタート](#クイックスタート) · [使用例](#使用例) · [インストール](#インストール) · [機能](#機能) · [コマンド](#コマンド) · [ドキュメント](#ドキュメント) · [ライセンスとクレジット](#ライセンスとクレジット)

![mahjongkit — LaTeX で麻雀を組版する：日本式牌の四行対局記録と四人俯瞰牌卓、上部に絵柄入り牌二枚、淡い「麻雀」の透かし](mahjongkit-banner.png)

**mahjongkit** は、日本式・中国式麻雀の手牌、河、対局記録、牌卓の図を、簡潔な拡張 MPSZ 記法で組版します。インラインの牌から四人／三人の俯瞰牌卓まで、同じ記法で扱えます。

## クイックスタート

```latex
\documentclass{article}
\usepackage[inter-tile-skip=1pt]{mahjongkit} % 牌間スキップの既定値は 0pt
\begin{document}
% インラインの牌と灰色マスクのグループ
\mjtiles{123m456p789s\quad<123p>}
% チーを 1 組含む完全な手牌（2s が鳴いた牌）
\mjhand{123m456p789s11z; -234s}
% 重ね置き（加槓と任意の重ね置き）
\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}
% 対局記録
\begin{mjrecord}
  deal    = 245788m259p169s3z5z,
  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},
  discard = {9s, 5z, 3z, 2p, 9s, 2m},
  final   = 34578m456p68s/-678m
\end{mjrecord}
\end{document}
```

カスタム牌は `c[name]` と書き、カスタム牌 PDF のページまたは既存の牌に対応付けます：

```latex
% カスタム牌セットにジョーカーのページを追加し、記法で使う
\mjdeftileset{mytiles}{
  tile-pdf = my-tiles.pdf,
  page-map = {1m=12, 5p=5, 9p=27, X=40, c[joker]=17}
}
\mjsetup{tile-set=mytiles}
\mjtiles{1m c[joker] 9p; -c[joker]; Cqc[joker]; 5[c[joker]]5p}

% 既存の牌に別名を付けるだけでもよい
\mjdeftile{myjoker}{alias=Wh}
\mjtiles{c[myjoker]}
```

組み込みのジョーカー牌は `Jok` で、日本式・中国式のどちらの牌セットにも牌面があります。上の `c[joker]` はあくまでカスタム牌の例です。

## 使用例

下の各画像は、となりに示した記法を 1 回描画したものです。完全な作例は[マニュアル](https://ctan.org/pkg/mahjongkit)にあります。

### 牌セットと牌面

| 例 | 描画結果 |
| --- | --- |
| **日本式の数牌（`jp`）**<br>`\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![日本式の数牌](mahjongkit-gallery-tiles-jp-suits.png) |
| **日本式の字牌（`jp`）**<br>`\mjtiles{E S W N Wh G R}` | ![日本式の字牌](mahjongkit-gallery-tiles-jp-honours.png) |
| **中国式の数牌（`cn`）**<br>`\mjsetup{tile-set=cn}\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![中国式の数牌](mahjongkit-gallery-tiles-cn-suits.png) |
| **中国式の字牌（`cn`）**<br>`\mjsetup{tile-set=cn}\mjtiles{E S W N Wh G R}` | ![中国式の字牌](mahjongkit-gallery-tiles-cn-honours.png) |
| **赤牌**<br>`\mjtiles{r5m r5p r5s rE rWh}` | ![赤牌のバリエーション](mahjongkit-gallery-tiles-red.png) |
| **花牌 `1f`–`8f`**<br>`\mjtiles{1f2f3f4f5f6f7f8f}` | ![8 枚の花牌](mahjongkit-gallery-tiles-flowers.png) |
| **牌の背 `X`**<br>`\mjtiles{X}` | ![牌の背](mahjongkit-gallery-tiles-back.png) |

### 記法と副露

| 例 | 描画結果 |
| --- | --- |
| **インラインの牌と灰色マスクのグループ**<br>`\mjtiles{123m456p789s\quad<123p>}` | ![インラインの牌と灰色マスクのグループ](mahjongkit-gallery-notation-inline.png) |
| **チーした牌を含む手牌**<br>`\mjhand{123m456p789s11z; -234s}` | ![チーした牌を含む手牌](mahjongkit-gallery-notation-hand.png) |
| **重ね置き（加槓）**<br>`\mjhand{5[r5p]55p}` | ![重ね置きの牌](mahjongkit-gallery-notation-stacked.png) |
| **大明槓と任意の重ね置き**<br>`\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}` | ![大明槓と任意の重ね置き](mahjongkit-gallery-notation-custom-stack.png) |
| **注記付きの牌**<br>`\mjhand{"A"1m}` | ![注記付きの牌](mahjongkit-gallery-notation-annotation.png) |
| **灰色マスクの牌グループ**<br>`\mjhand{<4r56p>}` | ![灰色マスクの牌グループ](mahjongkit-gallery-notation-veil.png) |
| **暗槓**<br>`\mjhand{Cq9p}` | ![暗槓](mahjongkit-gallery-notation-quad.png) |

### 俯瞰牌卓

| 例 | 描画結果 |
| --- | --- |
| **四人リーチ牌卓（南二局）**<br>`mjtable` で公開した手牌、副露、河、ドラ表示牌、供託棒、`rest`、中央パネルを表示 | ![四人リーチ牌卓](mahjongkit-gallery-tabletop-4p.png) |
| **三人打ち（三麻）の牌卓**<br>`mjtable` に `players=3` と `preset=riichi` を指定 | ![三人打ちの牌卓](mahjongkit-gallery-tabletop-3p.png) |

### 対局記録と河

| 例 | 描画結果 |
| --- | --- |
| **四行式の対局記録**<br><pre><code>\begin{mjrecord}<br>  tiles   = {height = 3.6ex},<br>  layout  = {columns = 13},<br>  deal    = 245788m259p169s3z5z,<br>  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},<br>  discard = {9s, 5z, 3z, 2p, 9s, 2m},<br>  final   = 34578m456p68s/-678m,<br>\end{mjrecord}</code></pre> | ![四行式の対局記録](mahjongkit-gallery-record.png) |
| **単独の河**<br>`\mjriver[cols=6]{1m,9p,-r5s,1z,3z,<4s>,2m,6p,8s,4z,7m,1p}` | ![単独の河](mahjongkit-gallery-river.png) |

### 記号

| 例 | 描画結果 |
| --- | --- |
| **日本式の点棒**<br>`\mjstick{10k}`, `\mjstick{5k}`, `\mjstick{1k}`, `\mjstick{500}`, `\mjstick{100}` | ![日本式の点棒](mahjongkit-gallery-symbols-jp-sticks.png) |
| **中国式の点棒**<br>`\mjstick{heaven}`, `\mjstick{earth}`, `\mjstick{human}`, `\mjstick{goose}` | ![中国式の点棒](mahjongkit-gallery-symbols-cn-sticks.png) |
| **場風板**<br>`\mjwind{E}`, `\mjwind{S}`, `\mjwind{W}`, `\mjwind{N}` | ![場風板](mahjongkit-gallery-symbols-winds.png) |
| **サイコロ**<br>`\mjdice{1,2,3,4,5,6}` | ![サイコロの各面](mahjongkit-gallery-symbols-dice.png) |
| **丸数字とマイナス**<br><code>\mjcircnum{1}\mjcircnum{2}\mjcircnum{3}</code><br><code>\mjcircnum{4}\mjcircnum{5}\mjcircnum{6}</code><br><code>\mjcircnum{7}\mjcircnum{8}\mjcircnum{9}</code><br><code>\qquad\mjminus</code> | ![丸数字とマイナス](mahjongkit-gallery-symbols-circles.png) |

## インストール

**TeX ディストリビューションまたは CTAN から。** `mahjongkit` は
[CTAN](https://ctan.org/pkg/mahjongkit) で公開されています。TeX Live では次のようにインストールします：

```bash
tlmgr install mahjongkit
```

ほかの TeX ディストリビューション（MiKTeX、TeX Live Manager、OS のパッケージ管理システムなど）のパッケージマネージャーからもインストールできます。インストール後、マニュアルは次のコマンドで開けます：

```bash
texdoc mahjongkit
```

**TDS バンドルから。** `mahjongkit.tds.zip` がある場合は、`texmf`、
`TEXMFLOCAL`、`TEXMFHOME` のいずれかのツリーに展開し、ファイルデータベースを更新します：

```bash
unzip mahjongkit.tds.zip -d "$(kpsewhich -var-value TEXMFHOME)"
mktexlsr
```

**手動インストール。** `latex mahjongkit.ins` を実行して `mahjongkit.sty` を生成し、
ファイルを TDS ツリーに置きます：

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

必要に応じて `mktexlsr` を実行します。

## 機能

- **共通の記法。** 拡張 MPSZ はインラインの牌、手牌、河、対局記録、牌卓を駆動します。
  数牌、字牌、花牌、赤牌、牌の背、ジョーカー（`Jok`）、表向きの未知の牌（`?`）は
  どこでも使えます。`<...>` は灰色マスク、`(...)` は牌間スキップの制御、注記は牌の上に
  置かれ、`Cq` で暗槓を書きます。インラインの手牌と対局記録では `//` で副露を区切れます。
  牌卓の座席では `melds` キーを使います。
- **俯瞰牌卓。** `mjtable` は四人／三人の牌卓を、伏せた手牌、表向き・伏せた副露、
  河、ドラ表示牌と裏ドラ表示牌、供託棒、残り枚数、中央パネルとともに描画します。
  グループ化されたキーは `players`、風牌、`round`、`counters`、`dice`、`stick-stack`、
  `rest`、`tiles`、`table`、`panel`。座席ごとのキーは `hand`、`melds`、`river`、
  `flowers`、`score`、`hand-state`、`riichi`、`declare` です。`preset` キー
  （`riichi` または `mcr`）が表示の既定値を与え、`rest={base=auto}` が残り枚数を
  計算します。
- **対局記録と河。** `mjrecord` は `deal`、`draw`、`discard`、`final` から四行式の表を
  組み立て、チー・ポン・カン・ロン・ツモ・リーチのマーク、花牌と北抜きの項目、任意の
  `notes` に対応します。`\mjriver` は単独の河を描画します。
- **Unicode の牌文字。** XeLaTeX と LuaLaTeX では、Unicode 麻雀牌ブロック
  （`U+1F000`–`U+1F02B`）の文字をそのまま牌として書けます。変換時に
  `\mjtilelist`/`\mjmarkedtilelist` と分類子向けの正規の ASCII 名を生成し、
  末尾の `U+FE0F` 異体字セレクタは自動的に取り除かれます。pdfLaTeX と DVI では
  従来の ASCII 記法を使います。
- **カスタム牌セットとカスタム牌。** `\mjdeftileset` で複数ページの PDF 牌セットを
  登録します。`c[name]` は別名、ページ、または `page-map` の項目に対応付けられ、
  `kind`、`suit`、`rank` のメタデータも任意で付けられます。`\mjsuitof`、`\mjrankof`、
  `\mjtypeof` は展開可能な牌の問い合わせです。
- **記号と設定。** `\mjstick`/`\mjsticks`、`\mjwind`、`\mjdie`/`\mjdice`、`\mjcircnum`、
  `\mjminus` で牌卓の各種記号を描けます。高さ、配置、牌間スキップ、背景、牌セット、
  牌の背のスタイルは `\mjsetup` またはパッケージオプションで設定します。

## コマンド

| コマンド | 用途 |
| --- | --- |
| `\mjtiles[height]{mpsz}` / `\mjhand[height]{mpsz}` | インラインの牌／中央揃えの表示。既定は `3ex` と `5ex` |
| `\mjesc{tex}` | MPSZ 内に生の TeX を埋め込む |
| `\mjsetup{key=value,...}` | 実行時の設定とパッケージオプション |
| `\mjget{key}` | `inline-height`、`inline-align`、`inline-drop`、`inline-raise`、`display-height`、`inter-tile-skip`、`stack-gap`、`tile-set`、`preset`、`stick-style` を展開可能に読み出す |
| `\mjdeftileset{name}{opts}` | カスタム PDF 牌セットを登録（`tile-pdf`、`bg-pdf`、`aspect-ratio`、`page-map`。`page-map` のカスタム名は `c[name]` として使う） |
| `\mjdeftile{name}{opts}` | カスタム牌 `c[name]` を別名（`alias=...`）またはページ（`page=...`、任意で `tile-set=...`、`kind`/`suit`/`rank` メタデータ）に対応付ける |
| `\mjsuitof{tile}`, `\mjrankof{tile}`, `\mjtypeof{tile}` | 1 枚の牌の花色・ランク・種類を展開可能に問い合わせる（別名、赤牌、カスタム牌メタデータに対応） |
| `\mjtilelist{mpsz}`, `\mjmarkedtilelist{mpsz}` | 拡張 MPSZ 記法から、組版せずに素の牌名／修飾付きの自己完結な牌項目を取り出す |
| `mjrecord` 環境 | 四行式の対局記録表（`deal`、`draw`、`discard`、`final`、`notes`、`tiles`・`layout`・`labels`・`marks` グループ） |
| `\mjrecordmark{code}` | 対局記録のマークや特殊項目を 1 つ描画 |
| `\mjriver[opts]{tiles}` | 単独の河 |
| `mjtable` 環境 | 四人／三人の俯瞰牌卓 |
| `\mjgetcontext{key}` | `format/round`、`panel.round-text`、`panel.text` で局データを読み出す。カウンタのデータは `format/table/*` のみ |
| `\mjsetlocale{k=v,...}` | ローカライズ用のラベル、マーク、書式テンプレート（`label/*`、`mark/*`、`format/*`） |
| `\mjgetlocale{key}` | 保存されたローカライズ値（`label/*`、`mark/*`、`format/*`）を読み出す |
| `\mjsettablenames{k=v,...}` | 俯瞰牌卓パネルのラベルの互換ラッパー |
| `\mjstick`, `\mjsticks`, `\mjwind`, `\mjcircnum`, `\mjminus` | 点棒、場風板、丸数字、マイナス |
| `\mjdie[height]{face}`, `\mjdice[height]{faces}` | サイコロの目（1–6）／カンマ区切りのサイコロを並べて描く |

よく使う設定キー（パッケージオプションとしても使用可）：`inline-height`（`3ex`）、
`inline-align`（`auto` または `math`）、`inline-drop`（`0.1em`）、`inline-raise`
（`0pt`）、`display-height`（`5ex`）、`inter-tile-skip`（`0pt`）、`stack-gap`
（`0pt`）、`tile-bg`（`false`）、`tile-set`（`jp`）、`stick-style`（`center` または
`ends`）、`veil-pdf`、`veil-face-pdf`、`back-color`（`none`）、`back-bg`（`none`）。
`auto` モードでは牌の下端がベースラインから `inline-drop` だけ下に置かれます。`math` は
従来の中央揃えを保ち、`inline-drop` を無視します。`em` や `ex` などの相対単位は現在の
フォントに従います。コマンドの完全な一覧、俯瞰牌卓のキー一覧、形式文法は
`mahjongkit.pdf` を参照してください（[ドキュメント](#ドキュメント)）。

## ほかのパッケージとの比較

牌卓全体を扱うパッケージでは [`mahjonggame`](https://ctan.org/pkg/mahjonggame) が最も近く、
[`mahjong`](https://ctan.org/pkg/mahjong) と
[`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) は記法レベルの選択肢です。
`mahjongkit` はその重なりを狙った設計で、インラインの文章から完成した牌卓まで、
ひとつの MPSZ 記法とひとつの牌アセットセットで扱え、TikZ や `ctex` を必要としません。

| 機能 | **mahjongkit** | [`mahjonggame`](https://ctan.org/pkg/mahjonggame) | [`mahjong`](https://ctan.org/pkg/mahjong) / [`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) |
| --- | --- | --- | --- |
| インライン記法 | 拡張 MPSZ | 独自記法 | MPSZ |
| 牌卓全体の図 | `mjtable` 環境 | あり | — |
| 対局記録の表 | `mjrecord` 環境 | — | — |
| 単独の河 | `\mjriver` | — | `\mahjongriver`（`mahjong-tiles`） |
| 牌ごとの `<...>` マスク | あり | 牌ごとの重ね | — |
| 牌卓描画の依存 | 標準 LaTeX の `picture` と graphics | TikZ、`ctex` | PDF アセット／`stackengine` |

## 動作環境

対応エンジン：pdfLaTeX、XeLaTeX、LuaLaTeX、または DVI モードの `latex`。最低
LaTeX カーネル：2022-06-01（`\NeedsTeXFormat{LaTeX2e}[2022-06-01]`）。必要な
パッケージ：`expl3`、`xparse`、`array`、`amssymb`、`graphicx`、`stackengine`、
`xcolor`。

pdfTeX の DVI モードでは、mahjongkit が `graphicx` と `xcolor` より先に読み込まれた
場合に限り、両パッケージへ `dvipdfmx` を自動で渡します。ほかの DVI エンジンを使う
場合や、`graphicx`・`xcolor` を先に読み込む場合は、それらの前に次の行を置いてください：

```latex
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
```

これらのオプションより前に `graphicx` や `xcolor` を読み込むと、同様に失敗します。

## ドキュメント

`mahjongkit.pdf` が権威ある英語マニュアルで、パッケージに同梱されています。
`texdoc mahjongkit` で開けます。簡体字中国語訳は `mahjongkit-zh.pdf`（ソース
`mahjongkit-zh.tex`）、日本語訳は `mahjongkit-ja.pdf`（ソース
`mahjongkit-ja.tex`）です。中国語と日本語のローカライズガイド
`mahjongkit-i18n-zh.pdf` と `mahjongkit-i18n-ja.pdf`（`.tex` ソース付き）では、
ローカライズ API（`\mjsetlocale`、`\mjgetlocale`、`\mjgetcontext`、ラベル、書式
テンプレート）を説明し、ローカライズした牌卓と対局記録の完全な作例を組版しています。

## 貢献とフィードバック

不具合報告、機能要望、ドキュメントの修正は、CTAN のパッケージページ
<https://ctan.org/pkg/mahjongkit> に記載のプロジェクトまたはメンテナの連絡先まで
お寄せください。報告には、エンジンと TeX Live のバージョン、
パッケージのバージョン（1.1.2）、最小再現例を添えてください。このパッケージは
Muka Ngae がメンテナンスしています。

## ライセンスとクレジット

mahjongkit は LaTeX Project Public License 1.3 以降で配布されています。LPPL 1.3c の
全文は [LICENSE](LICENSE) にあります。Copyright (C) 2025–2027 Muka Ngae。この作品の
LPPL メンテナンス状態は `maintained` で、現在のメンテナは Muka Ngae です。

日本式の牌面シート `mahjongkit-tiles-jp.pdf`（赤牌ページを含む）は、Gutenberg Labo の
[**GL-MahjongTile**](https://github.com/Gutenberg-Labo/DingbatFonts) を改変したもので、
GL-MahjongTile の上流条件に従って配布されます。すなわち、改変の有無や商用・非商用を
問わず、使用・複製・配布を無制限に許可する条件で、M+ フォントライセンスと同等です。
中国式の牌面シート `mahjongkit-tiles-cn.pdf`（赤牌ページを含む）は、內木一郎
（SyaoranHinata）による
[**I.Mahjong**](https://github.com/SyaoranHinata/I.Mahjong) フォントファミリー
（GL-MahjongTile を基にしたもの）を改変したもので、M+ フォントライセンスの下で
配布されます。どちらの牌面シートも LPPL ライセンス作品には**含まれません**。
完全なクレジットと上流のライセンス条件は [THIRD-PARTY.md](THIRD-PARTY.md) を参照して
ください。

牌の背景、その他の記号 PDF、マスク、色を変えた牌の背、疑問符牌の牌面、バナーと作例
画像と編集用 SVG ソース（`mahjongkit-banner.svg`、`mahjongkit-social-preview.svg`）、
および `mahjongkit-social-preview.png` は、LPPL 1.3 以降で配布されるオリジナルの
パッケージ／ドキュメント用アートワークです。バナーは、ワードマークに
[**TeX Gyre Schola**](https://www.gust.org.pl/projects/e-foundry/tex-gyre/schola)
（GUST Font License、LPPL 1.3c 以降と同等）、「麻雀」の透かしに Lingdong Huang による
[**QIJI（齊伋體）**](https://github.com/LingDong-/qiji-font)（SIL Open Font
License 1.1）を使用しています。著作権表示とライセンス全文は
[THIRD-PARTY.md](THIRD-PARTY.md) を参照してください。編集用 SVG ソースはリポジトリ内のみに
置き、どの配布バンドルにも含めません。ソーシャルプレビュー PNG はソース配布にのみ含まれます。`tests/`、`tools/`、`showcase/` 配下の
ソースとスクリプト（`showcase/classical/assets/seal-riichi.pdf` と
`_seal-riichi.tex` を含む）も、参照している第三者アセットを除き LPPL 1.3 以降です。
これらはソース配布には含まれますが、CTAN や TDS のバンドルには含まれません。
クレジットは [THIRD-PARTY.md](THIRD-PARTY.md)、LPPL の全文は [LICENSE](LICENSE) を
参照してください。
