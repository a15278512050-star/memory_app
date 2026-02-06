@echo off
chcp 65001
echo ==========================================
echo   推送代码到 GitHub
echo ==========================================
echo.

cd /d C:\Users\lin\Desktop\1_0\memory_app

echo 提交更改...
git commit -m "Add deployment docs"
echo.

echo 推送到 main 分支...
git push origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   推送成功！
    echo ==========================================
    echo.
    echo 接下来部署到 Vercel：
    echo 1. 访问 https://vercel.com
    echo 2. 用 GitHub 账号登录
    echo 3. 导入 memory_app 仓库
    echo 4. 自动部署完成！
) else (
    echo ==========================================
    echo   推送失败
    echo ==========================================
)

echo.
pause
