--[==========================================================================[--
    L3BUILD FILE FOR LUACJK                       Copyright (C) by Mingyu Xia
--]==========================================================================]--

--[==========================================================================[--
    Basic Information: Do Check Before Push
--]==========================================================================]--
module              = "LuaCJK"
local pkg           = string.lower(module)
version             = "v0.2.0"
date                = "2026-12-11"
maintainer          = "Mingyu Xia"
uploader            = "Mingyu Xia"
maintainid          = "myhsia"
email               = "myhsia@outlook.com"
repository          = "https://github.com/" .. maintainid .. "/" .. module
summary             = "A LuaTeX CJK typesetting package"
description         = "LuaCJK is a package for typesetting documents in " ..
                      "Chinese, Japanese or Korean with LuaTeX. It provides " ..
                      "separate font families for CJK and Latin scripts, " ..
                      "CJK-specific glue, punctuation compression and " ..
                      "line-breaking prohibitions, and tagged-PDF output."

--[==========================================================================[--
    Configuration: Check, Tag, Pack, Upload      Do NOT Modify if Unnecessary
--]==========================================================================]--
packtdszip          = false
ctanpkg             = pkg
sourcefiles         = {module .. ".dtx", module .. ".ins"}
unpackfiles         = {module .. ".ins"}
installfiles        = {"*.sty", "*.lua", "*.def"}
typesetfiles        = {module .. ".dtx"}
testfiledir         = "./testfiles"
testsuppdir         = "./testsupport"
testdir             = "./build/check"
checkengines        = {"luatex"}
stdengine           = "luatex"
checkruns           = 2
typesetexe          = "latexmk -pdflua"
typesetruns         = 1
typesetwarnings     = false
cleanfiles          = {
  "*.log", "*.pdf", "*.zip", "*.curlopt", "*.codemo.vrb", "*.out",
  "*.aux", "*.toc", "*.idx", "*.ind", "*.glo", "*.gls", "*.glg",
  "*.hd",  "*.fls", "*.fdb_latexmk",  "*.synctex.gz"
}
excludefiles        = {"*~"}
textfiles           = {"README.md", "LICENSE"}
local tdsname = pkg
tdslocations        = {
  "tex/latex/"  .. tdsname .. "/" .. module .. ".sty",
  "tex/latex/"  .. tdsname .. "/" .. module .. "fntef.sty",
  "tex/latex/"  .. tdsname .. "/" .. module .. "-listings.sty",
  "tex/latex/"  .. tdsname .. "/ctex-engine-luacjk.def",
  "tex/luatex/" .. tdsname .. "/" .. module .. ".lua",
  "tex/luatex/" .. tdsname .. "/" .. module .. "-core.lua",
  "tex/luatex/" .. tdsname .. "/" .. module .. "fntef.lua"
}

--[================== "Hacks" to `l3build` | Do not Modify ==================]--
function update_tag(file, content, tagname, tagdate)
  tagname = version
  tagdate = date
  if string.match(file, "%.dtx$") then
    content = string.gsub(content,
      "(\\GetIdInfo%s+%$Id:%s+[^%s]+%.dtx%s+)[^%$]*(%$)",
      "%1" .. tagname .. " " .. tagdate .. " " ..
        maintainid .. "<" .. email .. ">%2")
  end
  return content
end

function docinit_hook()
  cp(ctanreadme, unpackdir, currentdir)
  local path = currentdir .. "/" .. ctanreadme
  local file = assert(io.open(path, "r"))
  local content = file:read("*a")
  file:close()
  file = assert(io.open(path, "w"))
  file:write((content:gsub("%s+$", "")) .. "\n")
  file:close()
  return 0
end

function tex(file,dir,cmd)
  dir = dir or "."
  cmd = cmd or typesetexe
  local glossary_dep =
    "add_cus_dep(q/glo/,q/gls/,0,q/luacjk_glossary/);" ..
    " sub luacjk_glossary" ..
    " { system(qq{makeindex -s " .. glossarystyle ..
    " -o $_[0].gls $_[0].glo}) }"
  if os.getenv("WINDIR") ~= nil or os.getenv("COMSPEC") ~= nil then
    upretex_aux = "-usepretex=\"" .. typesetcmds .. "\""
    makeidx_aux = "-e \"$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\""
    glossary_aux= "-e \"" .. glossary_dep .. "\""
    sandbox_aux = "set \"TEXINPUTS=../unpacked;%TEXINPUTS%;\" && " ..
                  "set \"LUAINPUTS=../unpacked;%LUAINPUTS%;\" &&"
  else
    upretex_aux = "-usepretex=\'" .. typesetcmds .. "\'"
    makeidx_aux = "-e \'$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\'"
    glossary_aux= "-e \'" .. glossary_dep .. "\'"
    sandbox_aux = "TEXINPUTS=\"../unpacked:$(kpsewhich -var-value=TEXINPUTS):\" " ..
                  "LUAINPUTS=\"../unpacked:$(kpsewhich -var-value=LUAINPUTS):\""
  end
  return run(dir, sandbox_aux .. " " .. cmd         .. " " ..
                  upretex_aux .. " " .. makeidx_aux .. " " ..
                  glossary_aux .. " " .. file)
end

--[==========================================================================[--
    CHANGELOG: Regenerated from the dtx `\changes` entries
--]==========================================================================]--
changelog_repo = maintainid .. "/" .. module

local extract_changes
local function changelog_module()
  if extract_changes then return extract_changes end
  local ok, changes_module = pcall(dofile, "scripts/docext-extract-changes.lua")
  if not ok then
    print("cannot load scripts/docext-extract-changes.lua; "
      .. "run scripts/get-extract-changes.sh")
    return nil
  end
  extract_changes = changes_module
  return extract_changes
end

local function readfile(path)
  local handle = assert(io.open(path, "rb"))
  local content = handle:read("*a")
  handle:close()
  return content
end

local function changelog(names)
  local changes_module = changelog_module()
  if not changes_module then return 1 end
  local errorlevel = changes_module.main{
    typesetfiles[1], "all", "--repo", changelog_repo, "-o", "CHANGELOG.md" }
  if errorlevel ~= 0 then return errorlevel end
  local content = readfile("CHANGELOG.md")
  for byte = 0, 5 do
    if content:find(string.char(byte), 1, true) then
      print("CHANGELOG.md still contains an extractor placeholder")
      return 1
    end
  end
  if not content:match("^## %[" .. module .. "%-v%d+%.%d+%.%d+%]%(") then
    print("CHANGELOG.md does not start with the release heading")
    return 1
  end
  print("Wrote CHANGELOG.md")
  return 0
end

target_list.changelog =
  {
    desc = "Regenerates CHANGELOG.md from the \\changes entries",
    func = changelog
  }

--[==========================================================================[--
    CTEX MANUAL: the ctex manual typeset by the LuaCJK engine
--]==========================================================================]--
-- The ctex manual is the broadest document this package can be asked to set:
-- prose, tables, examples, a code index and a change history, written without
-- LuaCJK in mind.  The six source files are fetched from ctex-kit master and
-- only read; the engine is selected through the same `engine` option a
-- document uses.  The one xeCJK command the driver runs,
-- `\xeCJKsetup{PoZheHaoLigature}`, has no LuaCJK counterpart (the faces join
-- the two em dashes themselves), so the shim ignores it.  A failure caused by
-- the LuaCJK/xeCJK difference is a decision point, and the ctex sources are
-- never patched.
local ctex_manual_repo   = "CTeX-org/ctex-kit"
local ctex_manual_branch = "master"
local ctex_manual_files  = {
  "ctex.dtx", "ctex-kernel.dtx", "ctex-engine.dtx",
  "ctex-auxpkg.dtx", "ctex-scheme.dtx", "ctex-fontset.dtx"
}
local ctex_manual_srcdir = "build/ctex-manual-src"
local ctex_manual_dir    = "build/ctex-manual"

-- A missing file is data here: the first pass has no .aux, .glo or .idx yet.
local function ctex_manual_read(path)
  local handle = io.open(path, "rb")
  if not handle then return nil end
  local content = handle:read("*a")
  handle:close()
  return content
end

local function manual_master(repo, branch)
  local pipe = io.popen("git ls-remote https://github.com/" .. repo
    .. ".git refs/heads/" .. branch .. " 2>/dev/null")
  if not pipe then return nil end
  local line = pipe:read("*l")
  pipe:close()
  return line and line:match("^(%x+)") or nil
end

-- The branch is resolved once per run, so the six files belong to one commit
-- even when master moves between two downloads, and the commit is printed.
local function ctex_manual_source()
  local explicit = os.getenv("CTEX_SRC")
  if explicit and explicit ~= "" then
    return explicit, "CTEX_SRC"
  end
  if os.type == "windows" then
    print("ctex-manual: set CTEX_SRC on Windows; the fetch needs a POSIX shell")
    return nil
  end
  local sha = manual_master(ctex_manual_repo, ctex_manual_branch)
  if not sha then
    print("ctex-manual: cannot resolve ctex-kit " .. ctex_manual_branch
      .. "; set CTEX_SRC to a ctex source directory")
    return nil
  end
  local dir = ctex_manual_srcdir .. "/" .. sha
  mkdir(dir)
  for _, name in ipairs(ctex_manual_files) do
    local target = dir .. "/" .. name
    if not fileexists(target) then
      local url = "https://raw.githubusercontent.com/" .. ctex_manual_repo
        .. "/" .. sha .. "/ctex/" .. name
      print("ctex-manual: fetching " .. name)
      if runcmd("curl -fsSL -o \"" .. target .. "\" \"" .. url .. "\"", ".") ~= 0 then
        print("ctex-manual: download failed: " .. url)
        return nil
      end
    end
  end
  return dir, ctex_manual_branch .. " " .. sha
end

-- The shim is only honest while the driver uses exactly this one xeCJK key.
local function ctex_manual_driver_ok(dir)
  local content = ctex_manual_read(dir .. "/ctex.dtx")
  local driver = content and content:match("%%<%*driver%>(.-)%%</driver>")
  if not driver then
    print("ctex-manual: ctex.dtx carries no driver block")
    return false
  end
  local _, calls = driver:gsub("\\xeCJKsetup", "")
  if calls ~= 1 or not driver:find("\\xeCJKsetup%s*{PoZheHaoLigature}") then
    print("ctex-manual: the driver's \\xeCJKsetup call changed; "
      .. "review the shim before running")
    return false
  end
  return true
end

local function ctex_manual_snapshot(dir)
  local parts = {}
  for _, ext in ipairs{".aux", ".glo", ".idx"} do
    parts[#parts + 1] = ctex_manual_read(dir .. "/ctex" .. ext) or ""
  end
  return table.concat(parts, "\0")
end

local function ctex_manual_verify(dir, how)
  local log = ctex_manual_read(dir .. "/ctex.log")
  if not log then
    print("ctex-manual: lualatex wrote no ctex.log")
    return 1
  end
  local problems = 0
  local function fail(message)
    print("ctex-manual: " .. message)
    problems = problems + 1
  end
  if not log:find("ctex-engine-luacjk.def", 1, true) then
    fail("the LuaCJK engine file was not loaded")
  end
  if log:find("luatexja", 1, true) then
    fail("LuaTeX-ja was loaded; the engine option was lost")
  end
  local patterns = {
    { "^!",                        "a TeX error" },
    { "[Rr]eference .* undefined", "an undefined reference" },
    { "Missing character",         "a missing character" },
    { "multiply defined",          "a multiply defined label" },
    { "duplicate destination",     "a duplicate destination" },
    { "No file ctex%.ind",         "the code index was not read" },
    { "No file ctex%.gls",         "the change history was not read" }
  }
  for _, item in ipairs(patterns) do
    for line in log:gmatch("[^\n]*") do
      if line:find(item[1]) then
        fail(item[2] .. ": " .. line)
        break
      end
    end
  end
  local pages = tonumber(log:match("Output written on ctex%.pdf %((%d+) pages"))
  if not pages or pages < 100 then
    fail("ctex.pdf is missing or too short")
  end
  local ind = ctex_manual_read(dir .. "/ctex.ind") or ""
  local gls = ctex_manual_read(dir .. "/ctex.gls") or ""
  local _, ind_items = ind:gsub("\\item", "")
  local _, gls_items = gls:gsub("\\item", "")
  if ind_items == 0 or gls_items == 0 then
    fail("the code index or the change history is empty")
  end
  if problems > 0 then return 1 end
  print("ctex-manual: " .. pages .. " pages, " .. ind_items
    .. " index entries, " .. gls_items .. " change-history entries ("
    .. how .. ")")
  return 0
end

local function ctex_manual()
  -- Every runcmd() resolves localdir with abspath() before running, and a
  -- clean checkout has no build/local yet; create it before the first fetch.
  mkdir(localdir)
  local src, how = ctex_manual_source()
  if not src then return 1 end
  print("ctex-manual: ctex-kit " .. how)
  if not ctex_manual_driver_ok(src) then return 1 end
  if not fileexists(unpackdir .. "/LuaCJK.sty") then
    if unpack() ~= 0 then return 1 end
  end
  cleandir(ctex_manual_dir)
  mkdir(ctex_manual_dir)
  for _, name in ipairs(ctex_manual_files) do
    if cp(name, src, ctex_manual_dir) ~= 0 then return 1 end
  end
  for _, glob in ipairs{"*.sty", "*.lua"} do
    if cp(glob, unpackdir, ctex_manual_dir) ~= 0 then return 1 end
  end
  if cp("ctex-engine-luacjk.def", unpackdir, ctex_manual_dir) ~= 0 then return 1 end
  -- The manual is not ours, so the engine and the fontset are chosen from
  -- outside it.  yinshui is explicit because the automatic fontset of ctex is
  -- the host's (macOS here, ubuntu in CI), and this repository ships yinshui.
  typesetcmds = "\\PassOptionsToPackage{engine=luacjk, fontset=yinshui}{ctex}"
             .. "\\def\\xeCJKsetup#1{}"
  makeindexexe = "makeindex"
  if os.type ~= "windows"
     and runcmd("command -v zhmakeindex > /dev/null 2>&1") == 0 then
    makeindexexe = "zhmakeindex"
  end
  makeindexopts = "-q"
  print("ctex-manual: indexing with " .. makeindexexe)
  local cmd = "lualatex -interaction=nonstopmode -halt-on-error"
  local previous
  for pass = 1, 5 do
    if pass > 1 then
      if makeindex("ctex", ctex_manual_dir, ".glo", ".gls", ".glg",
                   "gglo.ist") ~= 0
         or makeindex("ctex", ctex_manual_dir, ".idx", ".ind", ".ilg",
                      "gind.ist") ~= 0 then
        print("ctex-manual: the indexer failed on pass " .. pass)
        return 1
      end
    end
    if runcmd(cmd .. " \"" .. typesetcmds .. "\\input ctex.dtx\"",
              ctex_manual_dir) ~= 0 then
      print("ctex-manual: lualatex failed on pass " .. pass)
      return 1
    end
    local current = ctex_manual_snapshot(ctex_manual_dir)
    if pass > 2 and current == previous then break end
    previous = current
  end
  return ctex_manual_verify(ctex_manual_dir, how)
end

target_list["ctex-manual"] =
  {
    desc = "Typesets the ctex manual with the LuaCJK engine",
    func = ctex_manual
  }

--[==========================================================================[--
    INSTALL GUIDE: the install-latex-guide-zh-cn manual with the engine
--]==========================================================================]--
-- A second external document, built from its own sources without editing
-- them.  It is a ctexrep class, not a package user, so the engine option is
-- a class option; and the class hardcodes `fontset = founder`, whose Founder
-- fonts are commercial, so the run directory shadows that fontset file with
-- the yinshui one.  A `begindocument/before` hook cannot do this: ctex applies
-- the fontset while the class loads and then refuses a second one.
local install_guide_repo   = "OsbertWang/install-latex-guide-zh-cn"
local install_guide_branch = "master"
local install_guide_name   = "install-latex-guide-zh-cn"
local install_guide_srcdir = "build/install-guide-src"
local install_guide_dir    = "build/install-guide"

local function install_guide_source()
  local explicit = os.getenv("GUIDE_SRC")
  if explicit and explicit ~= "" then
    return explicit, "GUIDE_SRC"
  end
  if os.type == "windows" then
    print("install-guide: set GUIDE_SRC on Windows; the fetch needs a POSIX shell")
    return nil
  end
  local sha = manual_master(install_guide_repo, install_guide_branch)
  if not sha then
    print("install-guide: cannot resolve " .. install_guide_repo .. " "
      .. install_guide_branch .. "; set GUIDE_SRC to a source directory")
    return nil
  end
  local dir = install_guide_srcdir .. "/" .. sha
  if not (fileexists(dir .. "/" .. install_guide_name .. ".tex")
          and fileexists(dir .. "/chapter/preface.tex")) then
    mkdir(dir)
    local tarball = dir .. "/source.tar.gz"
    local url = "https://codeload.github.com/" .. install_guide_repo
      .. "/tar.gz/" .. sha
    print("install-guide: fetching " .. url)
    if runcmd("curl -fsSL -o \"" .. tarball .. "\" \"" .. url .. "\"", ".") ~= 0 then
      print("install-guide: download failed: " .. url)
      return nil
    end
    if runcmd("tar -xzf \"" .. tarball .. "\" -C \"" .. dir
              .. "\" --strip-components=1", ".") ~= 0 then
      print("install-guide: extraction failed")
      return nil
    end
    os.remove(tarball)
  end
  return dir, install_guide_branch .. " " .. sha
end

local function install_guide_snapshot(dir)
  local parts = {}
  for _, ext in ipairs{".aux", ".toc"} do
    parts[#parts + 1] = ctex_manual_read(dir .. "/" .. install_guide_name .. ext) or ""
  end
  return table.concat(parts, "\0")
end

local function install_guide_verify(dir, how)
  local log = ctex_manual_read(dir .. "/" .. install_guide_name .. ".log")
  if not log then
    print("install-guide: lualatex wrote no log")
    return 1
  end
  local problems = 0
  local function fail(message)
    print("install-guide: " .. message)
    problems = problems + 1
  end
  if not log:find("ctex-engine-luacjk.def", 1, true) then
    fail("the LuaCJK engine file was not loaded")
  end
  if log:find("luatexja", 1, true) then
    fail("LuaTeX-ja was loaded; the class option was lost")
  end
  local patterns = {
    { "^!",                        "a TeX error" },
    { "[Rr]eference .* undefined", "an undefined reference" },
    { "Missing character",         "a missing character" },
    { "multiply defined",          "a multiply defined label" }
  }
  for _, item in ipairs(patterns) do
    for line in log:gmatch("[^\n]*") do
      if line:find(item[1]) then
        fail(item[2] .. ": " .. line)
        break
      end
    end
  end
  -- LuaTeX's backend ignores a second `page.1` destination in this document;
  -- LuaTeX-ja reproduces it and XeLaTeX does not, so it is the engine, not
  -- LuaCJK.  At most one, and it must be that one.
  local duplicates = 0
  for line in log:gmatch("[^\n]*") do
    if line:find("duplicate destination") then
      duplicates = duplicates + 1
      if not line:find("page%.1") then
        fail("unexpected duplicate destination: " .. line)
      end
    end
  end
  if duplicates > 1 then
    fail("more than one duplicate destination (" .. duplicates .. ")")
  end
  local pages = tonumber(log:match(
    "Output written on install%-latex%-guide%-zh%-cn%.pdf %((%d+) pages"))
  if not pages or pages < 50 then
    fail("the PDF is missing or too short")
  end
  local toc = ctex_manual_read(dir .. "/" .. install_guide_name .. ".toc") or ""
  local _, entries = toc:gsub("\\contentsline", "")
  if entries < 10 then
    fail("the table of contents is empty")
  end
  if problems > 0 then return 1 end
  print("install-guide: " .. pages .. " pages, " .. entries
    .. " contents entries (" .. how .. ")"
    .. (duplicates == 1
        and "; tolerated the LuaTeX duplicate destination page.1" or ""))
  return 0
end

local function install_guide()
  -- Every runcmd() resolves localdir with abspath() before running, and a
  -- clean checkout has no build/local yet; create it before the first fetch.
  mkdir(localdir)
  local src, how = install_guide_source()
  if not src then return 1 end
  print("install-guide: " .. install_guide_repo .. " " .. how)
  if not fileexists(unpackdir .. "/LuaCJK.sty") then
    if unpack() ~= 0 then return 1 end
  end
  cleandir(install_guide_dir)
  mkdir(install_guide_dir .. "/chapter")
  if cp(install_guide_name .. ".tex", src, install_guide_dir) ~= 0 then return 1 end
  if cp("*.tex", src .. "/chapter", install_guide_dir .. "/chapter") ~= 0 then
    return 1
  end
  for _, glob in ipairs{"*.sty", "*.lua"} do
    if cp(glob, unpackdir, install_guide_dir) ~= 0 then return 1 end
  end
  if cp("ctex-engine-luacjk.def", unpackdir, install_guide_dir) ~= 0 then return 1 end
  -- The class hardcodes `fontset = founder` and the explicit option wins over
  -- anything passed in, so the run directory's copy of that fontset file is
  -- what the class reads.  The guide's own sources are untouched.
  local shadow = assert(io.open(
    install_guide_dir .. "/ctex-fontset-founder.def", "w"))
  shadow:write("\\ProvidesExplFile{ctex-fontset-founder.def}{}{}{yinshui substitute}\n")
  shadow:write("\\file_input:n { ctex-fontset-yinshui.def }\n")
  shadow:close()
  typesetcmds = "\\PassOptionsToClass{engine=luacjk}{ctexrep}"
  local cmd = "lualatex -interaction=nonstopmode -halt-on-error"
  local previous
  for pass = 1, 4 do
    if runcmd(cmd .. " \"" .. typesetcmds .. "\\input " .. install_guide_name
              .. ".tex\"", install_guide_dir) ~= 0 then
      print("install-guide: lualatex failed on pass " .. pass)
      return 1
    end
    local current = install_guide_snapshot(install_guide_dir)
    if pass > 2 and current == previous then break end
    previous = current
  end
  return install_guide_verify(install_guide_dir, how)
end

target_list["install-guide"] =
  {
    desc = "Typesets the install-latex-guide-zh-cn manual with the LuaCJK engine",
    func = install_guide
  }

--[==========================================================================[--
    UPLOAD: the CTAN form, one entry per field
--]==========================================================================]--
local function slurp(path)
  if not fileexists(path) then return "" end
  return (readfile(path):gsub("%s+$", ""))
end

local ctan_form = {
  pkg          = pkg,
  version      = version .. " " .. date,
  author       = maintainer,
  uploader     = uploader,
  email        = email,
  summary      = summary,
  description  = description,
  license      = "lppl1.3c",
  ctanPath     = "/macros/luatex/latex/" .. pkg,
  repository   = repository,
  bugtracker   = repository .. "/issues",
  development  = "https://github.com/" .. maintainid,
  topic        = {"chinese", "japanese", "korean", "luatex", "tagged-pdf"},
  note         = slurp("CTAN-NOTE.md"),
}

-- The announcement is built on first access, so `l3build check`, `doc` and
-- `ctan` need neither the extractor nor the network; `l3build upload` does.
setmetatable(ctan_form, {
  __index = function(form, key)
    if key ~= "announcement" then return nil end
    local changes_module = changelog_module()
    if not changes_module then return nil end
    local value = changes_module.announcement{
      changelog = readfile("CHANGELOG.md"),
      subject   = module .. " " .. version .. ": " .. summary,
      url       = repository .. "/blob/main/CHANGELOG.md",
      limit     = 8192
    }
    rawset(form, key, value)
    return value
  end
})
uploadconfig = ctan_form
