@echo off
setlocal
pushd "%~dp0" || exit /b 1

set "MSYS2_BASH=.tmpbuild\msys64\usr\bin\bash.exe"
set "RGBDS_DIR=.tmpbuild/rgbds-win64-0.5.2/"
if not exist "%MSYS2_BASH%" (
    echo Portable MSYS2 is missing from .tmpbuild\msys64. 1>&2
    popd
    exit /b 1
)
if not exist ".tmpbuild\rgbds-win64-0.5.2\rgbasm.exe" (
    echo Windows RGBDS 0.5.2 is missing from .tmpbuild\rgbds-win64-0.5.2. 1>&2
    popd
    exit /b 1
)

set "MSYSTEM=UCRT64"
set "CHERE_INVOKING=1"
set "PYTHONUTF8=1"
"%MSYS2_BASH%" --login -c "exec make \"$@\"" build-windows -j4 OS=Windows_NT RGBDS=%RGBDS_DIR% %*
set "BUILD_EXIT_CODE=%ERRORLEVEL%"
popd
exit /b %BUILD_EXIT_CODE%
