@echo off
chcp 65001
echo ==========================================
echo   推送代码到 GitHub
echo ==========================================
echo.

cd /d C:\Users\lin\Desktop\1_0\memory_app

echo 配置 Git 仓库...
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/a15278512050-star/memory_app.git
echo.

echo 推送代码到 GitHub...
git push -u origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   推送成功！
    echo ==========================================
    echo.
    echo 接下来创建标签触发构建：
    echo   git tag v1.0.0
    echo   git push origin v1.0.0
) else (
    echo ==========================================
    echo   推送失败
    echo ==========================================
    echo.
    echo 可能需要输入 GitHub 用户名和密码/Token
)

echo.
pause
