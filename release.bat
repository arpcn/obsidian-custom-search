@echo off
chcp 65001 >nul
title Obsidian 插件一鍵發布工具

echo ==========================================
echo       Obsidian 插件 GitHub 自動發布
echo ==========================================
echo.

:: 自動確保本地腳本、個人配置與捷徑不會被 Git 追蹤
findstr /x /c:"release.bat" .gitignore >nul 2>&1 || echo release.bat>>.gitignore
findstr /x /c:"data.json" .gitignore >nul 2>&1 || echo data.json>>.gitignore
findstr /x /c:"custom-search--ob.lnk" .gitignore >nul 2>&1 || echo custom-search--ob.lnk>>.gitignore

:: 1. 檢查當前 Git 狀態
git status -s
echo.

:: 2. 詢問版本號與更新說明
set /p VERSION="請輸入新版本號 (例如 2.5.2，直接按 Enter 則僅推送代碼不打 Tag): "
set /p MSG="請輸入 Commit 更新說明 (直接按 Enter 默認為 v%VERSION%): "

if "%MSG%"=="" (
    if "%VERSION%"=="" (
        set MSG=Update plugin files
    ) else (
        set MSG=v%VERSION%
    )
)

echo.
echo [1/4] 正在暫存所有變更 (git add)...
git add .

echo [2/4] 正在提交變更 (git commit)...
git commit -m "%MSG%"

:: 如果有輸入版本號，則建立 Git Tag（Obsidian BRAT 與 GitHub Actions 識別版本用）
if not "%VERSION%"=="" (
    echo [3/4] 正在建立版本標籤 %VERSION%...
    :: 注意：Obsidian 插件規範的 Tag 通常不帶 'v'（如 2.5.2），若你習慣帶 v 可改為 v%VERSION%
    git tag -f -a %VERSION% -m "%MSG%"
) else (
    echo [3/4] 跳過建立版本標籤...
)

echo.
:: 3. 選擇推送方式
echo 請選擇推送方式：
echo   [1] 直接正常推送 (默認，直接按 Enter)
echo   [2] 先拉取遠端再推送 (git pull --rebase)
echo   [3] 強制以本機覆蓋遠端 (git push -f，謹慎使用)
set /p PUSH_MODE="請輸入選項 [1/2/3]: "

echo.
echo [4/4] 正在推送到遠端倉庫...
if "%PUSH_MODE%"=="2" (
    git pull --rebase origin main
    git push origin main
    if not "%VERSION%"=="" git push origin %VERSION%
) else if "%PUSH_MODE%"=="3" (
    git push -f origin main
    if not "%VERSION%"=="" git push -f origin %VERSION%
) else (
    git push origin main
    if not "%VERSION%"=="" git push origin %VERSION%
)

echo.
echo ==========================================
echo               🎉 發布流程完成！
echo ==========================================
pause
