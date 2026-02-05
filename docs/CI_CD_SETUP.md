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

### 2. 推送代码到