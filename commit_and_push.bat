@echo off
chcp 65001
echo ==========================================
echo   提交并推送代码到 GitHub
echo ==========================================
echo.

cd /d C:\Users\lin\Desktop\1_0\memory_app

echo 添加所有文件...
git add .
echo.

echo 提交更改...
git commit -m "Add CI CD config and scripts"
echo.

echo 推送到 main 分支...
git push origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   推送成功！
    echo ==========================================
    echo.
    echo 请访问：https://github.com/a15278512050-star/memory_app
    echo 查看代码是否已上传
) else (
    echo ==========================================
    echo   推送失败
    echo ==========================================
)

echo.
pause
