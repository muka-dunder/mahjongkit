-- l3build configuration for mjtex (hybrid build).
--
-- l3build handles DocStrip unpacking, documentation typesetting and CTAN/TDS
-- packaging.  The Makefile remains the source of truth for the custom
-- shell/PDF/pixel tests (`make test`, `make check-visual`, `make tabletop-cjk`).

module = "mjtex"
ctanzip = "mjtex-ctan"

-- Keep the version in sync with the single source of truth (mjtex.dtx).
local dtx = assert(io.open("mjtex.dtx", "r"), "cannot open mjtex.dtx")
local dtxbody = dtx:read("*a")
dtx:close()
pkgversion = assert(
  dtxbody:match("\\ProvidesExplPackage%s*{mjtex}%s*{[^}]*}%s*{([^}]+)}"),
  "cannot parse package version from mjtex.dtx"
)

-- One module, one package: keep the source tree flat.
maindir = "."
sourcefiledir = "."
docfiledir = "."
supportdir = "."

-- Documentation: mjtex.dtx is a four-pass XeLaTeX manual with an index.
typesetfiles = {"mjtex.dtx"}
typesetexe = "xelatex"
typesetopts = "-interaction=nonstopmode -halt-on-error"
typesetruns = 4
indexstyle = "gind.ist"
glossarystyle = "gglo.ist"

-- Second index: user-facing keys and commands (mjtex-keys.idx -> .ind).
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

-- Assets needed while typesetting in l3build's sandbox.  l3build copies
-- these flat into build/doc; the symbols tree is restored separately by
-- docinit_hook() because the manual refers to symbols/*.pdf.
typesetsuppfiles = {
  "mjtex-tiles-jp.pdf",
  "mjtex-tiles-cn.pdf",
}

-- Keep the symbols/ directory name in the typesetting sandbox so a clean
-- checkout does not need mjtex installed in TEXMFHOME for manual figures.
function docinit_hook()
  local errorlevel = mkdir(typesetdir .. "/symbols")
  if errorlevel ~= 0 then return errorlevel end
  return cp("*.pdf", "symbols", typesetdir .. "/symbols")
end

-- Source files copied into the unpacked tree.  The binary tile assets are
-- included so that installfiles can place them in the TDS tex tree; the
-- current Makefile does the same via explicit cp commands.
sourcefiles = {
  "mjtex.dtx",
  "mjtex.ins",
  "mjtexdoc.sty",
  "mjtex-tiles-jp.pdf",
  "mjtex-tiles-cn.pdf",
}

unpackfiles = {"mjtex.ins"}

-- Runtime files: package and tile/symbol PDFs.
installfiles = {
  "mjtex.sty",
  "mjtex-tiles-jp.pdf",
  "mjtex-tiles-cn.pdf",
}

-- Documentation files copied into doc/latex/mjtex.
docfiles = {
  "README",
  "README.md",
  "THIRD-PARTY.md",
  "LICENSE",
}

-- Files copied to the CTAN root.  The image tree is included so the
-- relative links in README.md resolve inside the CTAN archive.
textfiles = {
  "README",
  "README.md",
  "THIRD-PARTY.md",
  "LICENSE",
  "imgs",
}

-- Preformed asset trees that must keep their directory names.
tdsdirs = {
  ["symbols"] = "tex/latex/mjtex/symbols",
  ["imgs"] = "doc/latex/mjtex/imgs",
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
  "mjtex.sty",
  "mjtex.pdf",
  "mjtex-implementation.pdf",
  "mjtex.cmds",
  "mjtex-ctan.zip",
  "mjtex.zip",
  "mjtex.tds.zip",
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

-- l3build's CTAN source copy includes sourcefiles/docfiles/textfiles and
-- tdsdirs but not generated installfiles.  Add the generated package and
-- tile sheets under the TDS runtime path so the CTAN archive is
-- self-consistent and can be installed as-is.
local __base_copyctan = copyctan
function copyctan()
  local errorlevel = __base_copyctan()
  if errorlevel ~= nil and errorlevel ~= 0 then return errorlevel end
  local pkgdir = ctandir .. "/" .. ctanpkg
  local texdir = pkgdir .. "/tex/latex/mjtex"
  mkdir(texdir)
  cp("mjtex.sty", unpackdir, texdir)
  cp("mjtex-tiles-jp.pdf", unpackdir, texdir)
  cp("mjtex-tiles-cn.pdf", unpackdir, texdir)
  os.remove(pkgdir .. "/mjtex-tiles-jp.pdf")
  os.remove(pkgdir .. "/mjtex-tiles-cn.pdf")
  return 0
end
