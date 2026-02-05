# CI/CD 自动构建配置指南

## 概述

本项目已配置 GitHub Actions 自动构建，支持以下平台：
- ✅ Web（自动部署到 GitHub Pages）
- ✅ Windows（生成 .exe 安装包）
- ✅ Android（生成 .apk 和 .aab）

## 配置步骤

### 1. 创建 GitHub 仓库

1. 访问 https://github.com/new
2. 创建新仓库（建议名称：`memory_app`）
3. 记录仓库地址：`https://github.com/你的用户名/memory_app`

### 2. 推送代码到 GitHub

```bash
cd C:\Users\lin\Desktop\1_0\memory_app
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/你的用户名/memory_app.git
git push -u origin main
```

### 3. 配置 Android 签名（可选）

如果要发布到 Google Play，需要配置签名：

1. 生成签名密钥：
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. 创建 `android/key.properties`：
```properties
storePassword=你的密码
keyPassword=你的密码
keyAlias=upload
storeFile=upload-keystore.jks
```

3. 在 GitHub 仓库设置中添加 Secrets：
   - 进入 Settings -> Secrets and variables -> Actions
   - 添加 `KEYSTORE_BASE64`：将 upload-keystore.jks 转为 base64
   - 添加 `KEY_PASSWORD`：密钥密码
   - 添加 `STORE_PASSWORD`：存储密码

### 4. 触发构建

#### 自动构建
- 每次推送到 `main` 分支会自动构建
- 每次创建标签 `v*`（如 v1.0.0）会自动构建并发布 Release

#### 手动触发构建
1. 进入 GitHub 仓库
2. 点击 Actions 标签
3. 选择 "Build and Release" 工作流
4. 点击 "Run workflow"

### 5. 下载构建产物

构建完成后，可以在以下位置下载：

1. **Actions 页面**：
   - 进入 Actions 标签
   - 点击最新的工作流运行
   - 在 Artifacts 部分下载

2. **Release 页面**（仅标签触发）：
   - 进入 Releases 页面
   - 下载对应版本的构建产物

## 构建产物说明

| 平台 | 产物 | 用途 |
|------|------|------|
| Web | `web-build/` | 部署到 Web 服务器 |
| Windows | `windows-build/` | 运行 `memory_app.exe` |
| Android | `app-release.apk` | 直接安装到手机 |
| Android | `app-release.aab` | 上传到 Google Play |

## 部署 Web 版本

### 方案1：GitHub Pages（推荐）

1. 在仓库设置中启用 GitHub Pages
2. 选择 Source 为 "GitHub Actions"
3. 创建 `.github/workflows/deploy-web.yml`：

```yaml
name: Deploy Web

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
    
    - name: Build Web
      run: |
        flutter pub get
        flutter build web --release --base-href /memory_app/
    
    - name: Deploy to GitHub Pages
      uses: peaceiris/actions-gh-pages@v3
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: build/web
```

### 方案2：自己的服务器

1. 下载 `web-build` 产物
2. 解压到 Web 服务器目录
3. 配置 Nginx/Apache 指向该目录

## 发布到应用商店

### Google Play

1. 创建 Google Play 开发者账号（$25）
2. 下载 `app-release.aab`
3. 上传到 Google Play Console
4. 填写应用信息并发布

### 国内应用商店

1. 下载 `app-release.apk`
2. 注册各应用商店开发者账号
3. 上传 APK 并填写信息
4. 等待审核通过

## 常见问题

### Q: 构建失败怎么办？

1. 查看 Actions 日志，定位错误
2. 常见原因：
   - Flutter 版本不兼容
   - 依赖包下载失败
   - 代码语法错误

### Q: 如何更新 Flutter 版本？

修改 `.github/workflows/build.yml` 中的 `flutter-version`：
```yaml
with:
  flutter-version: '3.16.0'  # 修改为你需要的版本
```

### Q: 如何添加 macOS/iOS 构建？

在 `build.yml` 中添加：
```yaml
build-macos:
  runs-on: macos-latest
  steps:
  - uses: actions/checkout@v3
  - uses: subosito/flutter-action@v2
  - run: flutter pub get
  - run: flutter build macos --release
```

## 费用说明

- **GitHub Actions**：免费（公开仓库无限制，私有仓库每月 2000 分钟）
- **存储空间**：免费（500MB）
- **Artifacts**：免费（每月 500MB 存储，90 天保留期）

## 联系支持

如有问题，请查看：
- GitHub Actions 文档：https://docs.github.com/cn/actions
- Flutter 构建文档：https://docs.flutter.dev/deployment/cd
