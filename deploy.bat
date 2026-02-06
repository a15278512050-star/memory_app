@echo off
chcp 65001
echo ==========================================
echo   部署 Web 版到 GitHub Pages
echo ==========================================
echo.

cd /d C:\Users\lin\Desktop\1_0\memory_app

echo 添加文件...
git add .
echo.

echo 提交更改...
git commit -m "Add GitHub Pages deployment"
echo.

echo 推送到 GitHub...
git push origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   推送成功！
    echo ==========================================
    echo.
    echo 正在自动部署到 GitHub Pages...
    echo 请等待 2-3 分钟
    echo.
    echo 部署完成后访问：
    echo https://a15278512050-star.github.io/memory_app/
    echo.
    echo 查看部署状态：
    echo https://github.com/a15278512050-star/memory_app/actions
) else (
    echo ==========================================
    echo   推送失败
    echo ==========================================
)

echo.
pause
