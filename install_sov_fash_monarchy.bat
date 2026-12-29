@echo off
chcp 65001 >nul
setlocal
set "SCRIPT_DIR=%~dp0"
set "BUNDLE=%SCRIPT_DIR%sov_fash_monarchy_bundle.zip"
if not exist "%BUNDLE%" (
  echo ОШИБКА: рядом с .bat не найден файл sov_fash_monarchy_bundle.zip
  pause
  exit /b 1
)
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('MyDocuments')"`) do set "DOCS=%%I"
set "HOI4_DIR=%DOCS%\Paradox Interactive\Hearts of Iron IV"
set "MOD_ROOT=%HOI4_DIR%\mod"
set "MOD_DIR=%MOD_ROOT%\sov_fash_monarchy"
if not exist "%MOD_ROOT%" mkdir "%MOD_ROOT%"
if exist "%MOD_DIR%" rmdir /s /q "%MOD_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath $env:BUNDLE -DestinationPath $env:MOD_ROOT -Force"
(
  echo version="2.0.0"
  echo tags={
  echo 	"Alternative History"
  echo 	"National Focuses"
  echo 	"Events"
  echo 	"Gameplay"
  echo }
  echo name="Всероссийская Фашистская Империя"
  echo supported_version="1.15.*"
  echo path="mod/sov_fash_monarchy"
) > "%MOD_ROOT%\sov_fash_monarchy.mod"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = Join-Path $env:HOI4_DIR 'dlc_load.json'; if (Test-Path $p) { try { $j = Get-Content -Raw -Encoding UTF8 $p | ConvertFrom-Json } catch { $j = [pscustomobject]@{ disabled_dlcs = @(); enabled_mods = @() } } } else { $j = [pscustomobject]@{ disabled_dlcs = @(); enabled_mods = @() } }; $mods = [System.Collections.ArrayList]@($j.enabled_mods); if ($mods -notcontains 'mod/sov_fash_monarchy.mod') { [void]$mods.Add('mod/sov_fash_monarchy.mod') }; $j.enabled_mods = @($mods); [IO.File]::WriteAllText($p, ($j | ConvertTo-Json -Depth 5), [Text.UTF8Encoding]::new($false))"
echo ГОТОВО! Мод установлен и включён в: %HOI4_DIR%
pause
