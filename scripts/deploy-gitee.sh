#!/bin/bash
# 自动构建并推送到 Gitee Pages

# 配置
GITEE_REPO="https://gitee.com/whuk/my-wiki.git"
BRANCH="main"

echo "🚀 开始构建 TiddlyWiki..."

# 构建
npm run build

# 检查构建结果
if [ ! -d "public-dist" ]; then
    echo "❌ 构建失败，public-dist 目录不存在"
    exit 1
fi

echo "✅ 构建完成"

# 进入构建目录
cd public-dist

# 初始化 git（如果是第一次）
if [ ! -d ".git" ]; then
    git init
    git remote add origin $GITEE_REPO
fi

# 提交并推送
git add .
git commit -m "Update wiki: $(date '+%Y-%m-%d %H:%M:%S')"
git push -f origin $BRANCH

echo "✅ 已推送到 Gitee Pages"
echo "🌐 访问地址: https://whuk.gitee.io/my-wiki"
