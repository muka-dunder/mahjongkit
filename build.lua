-- l3build configuration for mahjongkit (hybrid build).
--
-- l3build handles DocStrip unpacking, documentation typesetting and CTAN/TDS
-- packaging.  The Makefile remains the source of truth for the custom
-- shell/PDF/pixel tests (`make test`, `make check-visual`, `make tabletop-cjk`).

module = "mahjongkit"
ctanzip = "mahjongkit-ctan"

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
  "mahjongkit-bg.pdf",
  "mahjongkit-symbols.pdf",
  "mahjongkit-sticks.pdf",
  "mahjongkit-wind-markers.pdf",
  "mahjongkit-veil.pdf",
  "mahjongkit-veil-face.pdf",
  "mahjongkit-back.pdf",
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

-- Documentation files copied into doc/latex/mahjongkit.  The README image
-- links are flat, so the same image files sit beside README.md there and in
-- the CTAN root.
docfiles = {
  "README.md",
  "THIRD-PARTY.md",
  "LICENSE",
  "mahjongkit-zh.tex",
  "mahjongkit-zh.pdf",
  "mahjongkit-banner.png",
  "mahjongkit-gallery-tiles.png",
  "mahjongkit-gallery-notation.png",
  "mahjongkit-gallery-tabletop.png",
  "mahjongkit-gallery-record.png",
  "mahjongkit-gallery-symbols.png",
}

-- Files copied to the CTAN root.  The archive is a flat package tree.
textfiles = {
  "README.md",
  "THIRD-PARTY.md",
  "LICENSE",
}

-- Keep test/visual output out of a CTAN archive.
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
  "*.zip",
}

-- Only generated artefacts: never match the tracked tile/symbol PDFs.
cleanfiles = {
  "mahjongkit.sty",
  "mahjongkit.pdf",
  "mahjongkit-zh.pdf",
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
}

-- The custom test/visual harness stays in the Makefile.  Expose it as an
-- l3build target for a possible future fully-native migration.
target_list["test-legacy"] = {
  desc = "Run the Makefile test/visual harness",
  func = function()
    return run(".", "make test")
  end,
}

-- l3build's CTAN source copy omits generated installfiles.  The runtime PDFs
-- are already copied flat from sourcefiles; add only the generated .sty.
local __base_copyctan = copyctan
function copyctan()
  local errorlevel = __base_copyctan()
  if errorlevel ~= nil and errorlevel ~= 0 then return errorlevel end
  local pkgdir = ctandir .. "/" .. ctanpkg
  return cp("mahjongkit.sty", unpackdir, pkgdir)
end
