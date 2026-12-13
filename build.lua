module = "slidemint"

sourcefiledir = "tex/latex/slidemint"
sourcefiles = { "*.sty" }
installfiles = { "*.sty" }
unpackfiles = { }

-- The tests are l3build regression tests: each testfiles/<name>.lvt writes what
-- it checks to its log, which l3build compares with testfiles/<name>.tlg. The
-- theme needs LuaLaTeX.
checkengines = { "luatex" }
stdengine = "luatex"
checkformat = "latex"

-- Frame counts and the positions of overlay pictures settle on the second run,
-- and biblatex needs biber between the first two. A test stops early once its
-- log matches its reference.
checkruns = 3

-- minted runs latexminted from the environment of this repository, and the
-- font caches of the engines stay inside build/.
local here = lfs.currentdir()
os.setenv("PATH", here .. "/.venv/bin:" .. os.getenv("PATH"))
os.setenv("TEXMFVAR", here .. "/build/texmf-var")
os.setenv("TEXMFCACHE", here .. "/build/texmf-var")

-- The tests load macromint and figmint from checkouts next to this repository,
-- never from an installed copy.
function checkinit_hook()
  for _, name in ipairs({ "macromint", "figmint" }) do
    local directory = "../" .. name .. "/tex/latex/" .. name
    if not direxists(directory) then
      print(directory .. " is missing: the tests need a checkout of " .. name
        .. " next to this repository")
      return 1
    end
    local errorlevel = cp("*.sty", directory, testdir)
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

-- biber runs after the first compile of a test that writes a biblatex control
-- file.
function runtest_tasks(name, run)
  if run == 1 and fileexists(testdir .. "/" .. name .. ".bcf") then
    return "biber " .. name
  end
  return ""
end
