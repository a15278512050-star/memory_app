@echo off
chcp 65001
echo ==========================================
echo   修复部署配置
echo ==========================================
echo.

cd /d C:\Users\lin\Desktop\1_0\memory_app

echo 删除旧的 workflow 文件...
del .github\workflows\deploy-web.yml 2>nul
del .github\workflows\build.yml 2>nul
echo.

echo 添加新配置...
git add .
echo.

echo 提交更改...
git commit -m "Fix GitHub Pages deployment"
echo.

echo 推送到 GitHub...
git push origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   推送成功！
    echo ==========================================
    echo.
    echo 正在重新部署...
    echo 请等待 3-5 分钟
    echo.
    echo 查看部署状态：
    echo https://github.com/a15278512050-star/memory_app/actions
    echo.
    echo 部署完成后访问：
    echo https://a15278512050-star.github.io/memory_app/
) else (
    echo ==========================================
    echo   推送失败
    echo ==========================================
)

echo.
pause
