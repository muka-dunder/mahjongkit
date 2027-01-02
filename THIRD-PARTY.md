# Third-party assets and licences

The `mahjongkit` source code and documentation are distributed under the LaTeX
Project Public License (LPPL) 1.3 or later.  `LICENSE` contains the full LPPL
1.3c text.  The test suite under `tests/`, maintainer tooling under `tools/`,
and showcase sources/scripts under `showcase/` are also provided under LPPL
1.3 or later, except for any third-party assets they reference or contain.
These directories are included in the source distribution
(`mahjongkit.zip`), but not in the CTAN upload or TDS bundle
(`mahjongkit.tds.zip`).

The bundled tile artwork is derived from third-party fonts whose licence terms
are described below.  They permit use, copying, modification, and
redistribution, including commercial use; the fonts are provided "as is"
without warranty.  The tile sheets `mahjongkit-tiles-jp.pdf` and
`mahjongkit-tiles-cn.pdf` — including the red pages and joker page derived
from them — are distributed under their respective upstream font licence terms
described below and are not part of the LPPL-licensed work.

## Japanese tile sheet

`mahjongkit-tiles-jp.pdf` — including the red pages and joker page derived from it — is adapted
from **GL-MahjongTile** by Gutenberg Labo:

- https://github.com/Gutenberg-Labo/DingbatFonts
- Copyright (C) 2007–2023 Gutenberg Labo.  All rights reserved.

The upstream `LICENSE.txt`
(<https://github.com/Gutenberg-Labo/DingbatFonts/blob/master/LICENSE.txt>)
grants unlimited permission to use, copy, and distribute the fonts, with or
without modification, commercially or non-commercially; its English and
Japanese text is reproduced verbatim below.  These permissions are equivalent
to the M+ font licence, but the GL-MahjongTile terms are the upstream licence
for this sheet; the M+ text reproduced below is I.Mahjong's verbatim licence
and applies to the Chinese sheet.

## GL-MahjongTile licence

Reproduced verbatim from the upstream `LICENSE.txt`:

```text
Copyright (C) 2007-2023 Gutenberg Labo (https://github.com/Gutenberg-Labo), All rights reserved.

These fonts are free softwares.
Unlimited permission is granted to use, copy, and distribute it, with or without modification, either commercially and noncommercially.
THESE FONTS ARE PROVIDED "AS IS" WITHOUT WARRANTY.

これらのフォントはフリー（自由な）ソフトウエアです。
あらゆる改変の有無に関わらず、また商業的な利用であっても、自由にご利用、複製、再配布することができますが、全て無保証とさせていただきます。
```

## Chinese tile sheet

`mahjongkit-tiles-cn.pdf` — including the red pages and joker page derived from it — is adapted
from the **I.Mahjong** font family by 內木一郎 (SyaoranHinata):

- https://github.com/SyaoranHinata/I.Mahjong
- I.Mahjong is itself based on GL-MahjongTile by Gutenberg Labo.

The I.Mahjong repository distributes the fonts under the M+ font licence,
reproduced below.

## Other artwork

`mahjongkit-tile-bodies.pdf`, `mahjongkit-face-overlays.pdf`,
`mahjongkit-sticks.pdf`, and `mahjongkit-auxiliary-symbols.pdf` are original
package artwork or generated from the bundled background artwork, and are
distributed under LPPL 1.3 or later.

The documentation images `mahjongkit-banner.png` and the
`mahjongkit-gallery-*.png` files are original documentation artwork under LPPL
1.3 or later and are distributed with the package.
`mahjongkit-social-preview.png` is original repository documentation artwork
under LPPL 1.3 or later; it is included in the source distribution but not in
the CTAN or TDS bundles. The editable SVG sources `mahjongkit-banner.svg` and
`mahjongkit-social-preview.svg` are original repository-only artwork under LPPL
1.3 or later and are not included in any distribution bundle.

The banner uses two third-party fonts to render the artwork; the font files
themselves are not bundled:

- **TeX Gyre Schola Bold** for the `mahjongkit` wordmark, by Bogusław Jackowski
  and Janusz M. Nowacki (TeX Gyre project), based on URW Century Schoolbook L.
  Distributed under the GUST Font License (GFL), an instance of LPPL 1.3c or
  later. Upstream:
  <https://www.gust.org.pl/projects/e-foundry/tex-gyre/schola>.
- **QIJI (齊伋體)** for the faint 「麻雀」 watermark, by Lingdong Huang.
  Copyright (c) 2020, Lingdong Huang <i@lingdong.works>, with Reserved Font
  Name QIJI. Distributed under the SIL Open Font License, Version 1.1.
  Upstream: <https://github.com/LingDong-/qiji-font>.

## TeX Gyre Schola licence

The TeX Gyre Schola fonts are distributed under the GUST Font License (GFL),
an instance of the LaTeX Project Public License:

```text
Copyright 2007--2009 for TeX Gyre extensions by B. Jackowski
and J.M. Nowacki (on behalf of TeX Users Groups).
Vietnamese characters were added by Han The Thanh.

This work can be freely used and distributed under
the GUST Font License (GFL -- see GUST-FONT-LICENSE.txt)
which is actually an instance of the LaTeX Project Public License
(LPPL -- see http://www.latex-project.org/lppl.txt).

This work has the maintenance status "maintained". The Current Maintainer
of this work is Bogusław Jackowski and Janusz M. Nowacki.
```

The GFL requests, but does not legally require, that derived font works be
distributed under different font and file names. The full LPPL 1.3c text is
in `LICENSE`.

## QIJI (齊伋體) licence

QIJI is distributed under the SIL Open Font License, Version 1.1:

```text
Copyright (c) 2020, Lingdong Huang i@lingdong.works,
with Reserved Font Name QIJI.

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
http://scripts.sil.org/OFL

-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded,
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

The showcase seal `showcase/classical/assets/seal-riichi.pdf` and its TikZ
source `showcase/classical/assets/_seal-riichi.tex` are original artwork under
LPPL 1.3 or later and are included in the source distribution only; the fonts
used to build the seal are not bundled.

For PDF-only artwork, the distributed PDFs and PNGs are the preferred form for
modification and serve as the Source Files for LPPL purposes.

## M+ font licence

These fonts are free software.  Unlimited permission is granted to use,
copy, and distribute them, with or without modification, either
commercially or non-commercially.  THESE FONTS ARE PROVIDED "AS IS"
WITHOUT WARRANTY.

這些字型爲自由軟件，您可以自由使用、複製和分發它。不論是否修改過它，
不論作爲商業使用還是作爲非商業性使用，都是許可的。我們按照這些字型的
「現狀」釋出它們，然而我們並無責任確保這一點。

これらのフォントはフリー（自由な）ソフトウエアです。あらゆる改変の
有無に関わらず、また商業的な利用であっても、自由にご利用、複製、再配布
することができますが、全て無保証とさせていただきます。
