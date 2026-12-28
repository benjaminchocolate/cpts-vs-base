local vs = _ACTION and _ACTION:startswith "vs"

-- Each scope (workspace, filter, project) sits in a do ... end block. It changes
-- nothing for premake, but it lets stylua keep the indentation that shows scope.

workspace "school-project" -- names the Visual Studio solution
do
  location(vs and "vs" or "build")
  configurations { "Debug", "Release" }
  if vs then
    platforms { "x64" }
  end
  startproject "app"
  targetdir "bin/%{cfg.buildcfg}"
  objdir "obj/%{prj.name}"

  filter "platforms:x64"
  do
    architecture "x86_64"
  end
  filter "configurations:Debug"
  do
    symbols "On"
    runtime "Debug"
  end
  filter "configurations:Release"
  do
    optimize "Speed"
    runtime "Release"
    defines "NDEBUG"
  end
  filter {}
end

local function app()
  kind "ConsoleApp"
  language "C++"
  cppdialect "C++23"
  warnings "Extra"
  debugdir "."
  includedirs { "include" }
end

project "app"
do
  app()
  files { "src/**.cpp", "include/**.h" }
  vpaths {
    ["Header Files"] = "include/**.h",
    ["Source Files"] = "src/**.cpp",
  }
end

project "tests"
do
  app()
  files { "tests/**.cpp", "tests/**.h", "src/**.cpp", "include/**.h" }
  removefiles { "src/main.cpp" }
end
