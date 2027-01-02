-- l3build configuration for mahjongkit (hybrid build).
--
-- l3build handles DocStrip unpacking, documentation typesetting and CTAN/TDS
-- packaging.  The Makefile remains the source of truth for the custom
-- shell/PDF/pixel tests (`make test`, `make check-visual`, `make tabletop-cjk`).
--
-- CTAN upload layout: a flat package tree is used deliberately for this
-- single small package, following CTAN guidance (small packages may be
-- submitted flat rather than in a TDS directory tree).  The CTAN upload
-- archive contains only the flat files under mahjongkit/.  The TDS bundle
-- (mahjongkit.tds.zip) is a separate release artifact and is never embedded
-- inside the CTAN upload archive (`packtdszip = false`).

module = "mahjongkit"
ctanzip = "mahjongkit-ctan"
flatten = true
packtdszip = false

-- Keep the version in sync with the single source of truth (mahjongkit.dtx).
local dtx = assert(io.open("mahjongkit.dtx", "r"), "cannot open mahjongkit.dtx")
local dtxbody = dtx:read("*a")
dtx:close()
pkgversion = assert(
  dtxbody:match("\\ProvidesExplPackage%s*{mahjongkit}%s*{[^}]*}%s*{([^}]+)}"),
  "cannot parse package version from mahjongkit.dtx"
)

-- One module, one package: keep the source tree flat.
maindir = "."
sourcefiledir = "."
docfiledir = "."
supportdir = "."

-- Documentation: mahjongkit.dtx is a four-pass XeLaTeX manual with an index.
typesetfiles = {"mahjongkit.dtx"}
typesetexe = "xelatex"
typesetopts = "-interaction=nonstopmode -halt-on-error"
typesetruns = 4
indexstyle = "gind.ist"
glossarystyle = "gglo.ist"

-- Second index: user-facing keys and commands (mahjongkit-keys.idx -> .ind).
-- l3build runs makeindex once per typeset pass for the main index; wrap it so
-- the key index is regenerated at the same point.
local base_makeindex = makeindex
function makeindex(name, dir, inext, outext, logext, style)
  local errorlevel =
    base_makeindex(name, dir, inext, outext, logext, style)
  if outext == ".ind" then
    local keycmd = 'cd "' .. dir .. '" && makeindex -o "' ..
      name .. '-keys.ind" "' .. name .. '-keys.idx"'
    local keylevel = os.execute(keycmd)
    if keylevel ~= true and keylevel ~= 0 then
      errorlevel = errorlevel ~= 0 and errorlevel or keylevel
    end
  end
  return errorlevel
end

-- Runtime PDFs.  All asset names are prefixed with the package name and live
-- flat in the TeX tree so they are unique in a TeX installation.
local runtime_pdfs = {
  "mahjongkit-tiles-jp.pdf",
  "mahjongkit-tiles-cn.pdf",
  "mahjongkit-tile-bodies.pdf",
  "mahjongkit-face-overlays.pdf",
  "mahjongkit-sticks.pdf",
  "mahjongkit-auxiliary-symbols.pdf",
}

-- Assets needed while typesetting in l3build's sandbox.  l3build copies
-- these flat into build/doc; the manual refers to the flat filenames.
typesetsuppfiles = runtime_pdfs

-- Source files copied into the unpacked tree.  The binary assets are
-- included so installfiles can place them in the TDS tex tree and so the
-- flat CTAN archive contains them directly at its root.
sourcefiles = {
  "mahjongkit.dtx",
  "mahjongkit.ins",
  "mahjongkitdoc.sty",
}
for _, f in ipairs(runtime_pdfs) do
  sourcefiles[#sourcefiles + 1] = f
end

unpackfiles = {"mahjongkit.ins"}

-- Runtime files: package and tile/symbol PDFs, all flat in tex/latex/mahjongkit.
installfiles = {
  "mahjongkit.sty",
}
for _, f in ipairs(runtime_pdfs) do
  installfiles[#installfiles + 1] = f
end

-- Documentation files copied into doc/latex/mahjongkit and to the flat CTAN
-- root.  The README image links are flat, so the same image files sit beside
-- README.md there and in the CTAN root.  No tests, tools, showcase, social
-- preview, editable SVG sources, Makefile, or build.lua belong in the CTAN
-- archive.
docfiles = {
  "README.md",
  "README-zh.md",
  "README-ja.md",
  "THIRD-PARTY.md",
  "LICENSE",
  "mahjongkit-zh.tex",
  "mahjongkit-zh.pdf",
  "mahjongkit-ja.tex",
  "mahjongkit-ja.pdf",
  "mahjongkit-i18n-zh.tex",
  "mahjongkit-i18n-ja.tex",
  "mahjongkit-i18n-zh.pdf",
  "mahjongkit-i18n-ja.pdf",
  "mahjongkit-banner.png",
  "mahjongkit-gallery-notation-annotation.png",
  "mahjongkit-gallery-notation-custom-stack.png",
  "mahjongkit-gallery-notation-hand.png",
  "mahjongkit-gallery-notation-inline.png",
  "mahjongkit-gallery-notation-quad.png",
  "mahjongkit-gallery-notation-stacked.png",
  "mahjongkit-gallery-notation-veil.png",
  "mahjongkit-gallery-record.png",
  "mahjongkit-gallery-river.png",
  "mahjongkit-gallery-symbols-circles.png",
  "mahjongkit-gallery-symbols-cn-sticks.png",
  "mahjongkit-gallery-symbols-dice.png",
  "mahjongkit-gallery-symbols-jp-sticks.png",
  "mahjongkit-gallery-symbols-winds.png",
  "mahjongkit-gallery-tabletop-3p.png",
  "mahjongkit-gallery-tabletop-4p.png",
  "mahjongkit-gallery-tiles-back.png",
  "mahjongkit-gallery-tiles-cn-honours.png",
  "mahjongkit-gallery-tiles-cn-suits.png",
  "mahjongkit-gallery-tiles-flowers.png",
  "mahjongkit-gallery-tiles-jp-honours.png",
  "mahjongkit-gallery-tiles-jp-suits.png",
  "mahjongkit-gallery-tiles-red.png",
}

-- Documentation text files copied into the TDS documentation directory
-- (doc/latex/mahjongkit); in the flat CTAN upload they sit at archive root.
textfiles = {
  "README.md",
  "README-zh.md",
  "README-ja.md",
  "THIRD-PARTY.md",
  "LICENSE",
}

-- Binary assets (PDF tile/symbol sheets and README images) must be stored
-- uncompressed-by-text-tools in both the CTAN and TDS archives.
binaryfiles = {
  "*.pdf",
  "*.png",
  "*.zip",
}

-- Keep test/visual output and build tooling out of the archives.
excludefiles = {
  "*.aux",
  "*.log",
  "*.out",
  "*.toc",
  "*.idx",
  "*.ind",
  "*.ilg",
  "*.lpz",
  "*.cmds",
  "*.hd",
  "*.glo",
  "*.gls",
  "*.fls",
  "*.fdb_latexmk",
  "*.synctex*",
  "*.nav",
  "*.snm",
  "*.vrb",
  "*.lof",
  "*.lot",
  "*.dvi",
  "*.xdv",
  "*.zip",
  "build.lua",
  "Makefile",
}

-- Only generated artefacts: never match the tracked tile/symbol PDFs or
-- other source/doc assets (sourcefiles are protected by l3build as well).
cleanfiles = {
  "mahjongkit.sty",
  "mahjongkit.pdf",
  "mahjongkit-zh.pdf",
  "mahjongkit-ja.pdf",
  "mahjongkit-implementation.pdf",
  "mahjongkit.cmds",
  "mahjongkit-ctan.zip",
  "mahjongkit.zip",
  "mahjongkit.tds.zip",
  "tests/*.aux",
  "tests/*.log",
  "tests/*.pdf",
  "tests/*-actual.txt",
  "tests/*.dvi",
  "tests/*.xdv",
  "tests/*.hd",
  "tests/*.out",
  "tests/*.toc",
  "tests/*.idx",
  "tests/*.ilg",
  "tests/*.ind",
  "tests/*.lof",
  "tests/*.lot",
  "tests/*.fls",
  "tests/*.fdb_latexmk",
  "tests/*.synctex*",
  "tests/i18n-zh.*",
  "tests/i18n-ja.*",
  "*.aux",
  "*.log",
  "*.out",
  "*.toc",
  "*.idx",
  "*.ind",
  "*.ilg",
  "*.glo",
  "*.gls",
  "*.hd",
  "*.fls",
  "*.fdb_latexmk",
  "*.synctex*",
  "*.nav",
  "*.snm",
  "*.vrb",
  "*.lof",
  "*.lot",
  "*.cmds",
  "*.lpz",
}

-- The custom test/visual harness stays in the Makefile.  Expose it as an
-- l3build target for a possible future fully-native migration.
target_list["test-legacy"] = {
  desc = "Run the Makefile test/visual harness",
  func = function()
    return run(".", "make test")
  end,
}

-- CTAN does not accept generated files (CTAN upload addendum, "Low
-- redundancy"): mahjongkit.sty is generated from mahjongkit.dtx by
-- mahjongkit.ins, so it belongs in installfiles for the TDS bundle only.
-- The flat CTAN archive is populated from sourcefiles/docfiles/textfiles
-- (copyctan does not copy installfiles), so the generated mahjongkit.sty is
-- never present in the CTAN upload archive.
--
-- Flat CTAN allowlist (mahjongkit/):
--   source:    mahjongkit.dtx, mahjongkit.ins, mahjongkitdoc.sty
--   docs:      mahjongkit.pdf, mahjongkit-zh.tex, mahjongkit-zh.pdf,
--              mahjongkit-ja.tex, mahjongkit-ja.pdf,
--              mahjongkit-i18n-{zh,ja}.tex, mahjongkit-i18n-{zh,ja}.pdf,
--              mahjongkit-banner.png, mahjongkit-gallery-*.png
--   metadata:  README.md, README-zh.md, README-ja.md, THIRD-PARTY.md, LICENSE
--   runtime:   runtime_pdfs (tiles-jp, tiles-cn, tile-bodies,
--              face-overlays, sticks, auxiliary-symbols)
