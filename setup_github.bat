@echo off
chcp 65001
cls

echo ==========================================
echo   浮生忆记 - GitHub CI/CD 配置脚本
echo ==========================================
echo.

REM 检查是否在正确的目录
if not exist "pubspec.yaml" (
    echo 错误：请在项目根目录运行此脚本！
    echo 当前目录：%CD%
    pause
    exit /b 1
)

echo 步骤 1/4: 初始化 Git 仓库...
git init
echo.

echo 步骤 2/4: 添加所有文件到 Git...
git add .
echo.

echo 步骤 3/4: 提交初始代码...
git commit -m "Initial commit: 浮生忆记 v1.0.0"
echo.

echo 步骤 4/4: 配置 GitHub 仓库...
echo.
echo 请先完成以下操作：
echo 1. 访问 https://github.com/new 创建新仓库
echo 2. 仓库名称建议：memory_app
echo 3. 不要勾选 "Initialize this repository with a README"
echo.
set /p GITHUB_USERNAME="请输入你的 GitHub 用户名: "
set /p REPO_NAME="请输入仓库名称 (默认: memory_app): "
if "%REPO_NAME%"=="" set REPO_NAME=memory_app

echo.
echo 配置远程仓库...
git branch -M main
git remote add origin https://github.com/%GITHUB_USERNAME%/%REPO_NAME%.git
echo.

echo 推送代码到 GitHub...
git push -u origin main
echo.

if %ERRORLEVEL% == 0 (
    echo ==========================================
    echo   ✅ 配置成功！
    echo ==========================================
    echo.
    echo 接下来：
    echo 1. 访问 https://github.com/%GITHUB_USERNAME%/%REPO_NAME%
    echo 2. 点击 Actions 标签查看构建状态
    echo 3. 创建标签 v1.0.0 触发自动发布：
    echo    git tag v1.0.0
    echo    git push origin v1.0.0
    echo.
    echo 详细说明请查看：docs/CI_CD_SETUP.md
) else (
    echo ==========================================
    echo   ❌ 配置失败
    echo ==========================================
    echo.
    echo 可能的原因：
    echo - GitHub 仓库未创建
    echo - 用户名或仓库名错误
    echo - 网络连接问题
    echo.
    echo 请检查后重试，或手动执行：
    echo git remote add origin https://github.com/你的用户名/仓库名.git
    echo git push -u origin main
)

echo.
pause
