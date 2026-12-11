@echo off
rem Cria na Area de Trabalho o atalho "Planner", que abre o index.html desta pasta em janela propria.
rem Nao instala nada. Se mudar a pasta de lugar, rode de novo.
set "PASTA=%~dp0"
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $nav='Microsoft\Edge\Application\msedge.exe','Google\Chrome\Application\chrome.exe' | ForEach-Object { $e=$_; ${env:ProgramFiles(x86)},$env:ProgramFiles,$env:LOCALAPPDATA | ForEach-Object { Join-Path $_ $e } } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1; if (-not $nav) { throw 'Edge ou Chrome nao encontrado.' }; $a=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Planner.lnk')); $a.TargetPath=$nav; $a.Arguments='--app='+([uri]($env:PASTA+'index.html')).AbsoluteUri; $a.IconLocation=$env:PASTA+'planner.ico'; $a.WorkingDirectory=$env:PASTA; $a.Save(); 'Atalho criado na Area de Trabalho.'"
if not defined SEM_PAUSA pause
