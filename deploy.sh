#!/bin/bash
# TiddlyWiki 自动部署脚本

# 配置变量
BUCKET_NAME="tiddlywiki-1257287440"
REGION="ap-guangzhou"
SECRET_ID="YOUR_SECRET_ID"
SECRET_KEY="YOUR_SECRET_KEY"

echo "🚀 开始构建 TiddlyWiki..."

# 构建网站
npx tiddlywiki . --rendertiddler '$:/core/save/all' 'output/index.html' text/plain

if [ $? -eq 0 ]; then
    echo "✅ 构建成功"
else
    echo "❌ 构建失败"
    exit 1
fi

echo "📤 开始上传到腾讯云 COS..."

# 上传并设置正确头信息
node -e "
const COS = require('cos-nodejs-sdk-v5');
const fs = require('fs');
const cos = new COS({
  SecretId: '${SECRET_ID}',
  SecretKey: '${SECRET_KEY}',
});
cos.putObject({
  Bucket: '${BUCKET_NAME}',
  Region: '${REGION}',
  Key: 'index.html',
  Body: fs.createReadStream('output/index.html'),
  ContentType: 'text/html; charset=utf-8',
  ContentDisposition: 'inline',
  CacheControl: 'no-cache, no-store, must-revalidate',
  Expires: '0'
}, (err, data) => {
  if (err) {
    console.error('❌ 上传失败:', err.message);
    process.exit(1);
  } else {
    console.log('✅ 上传成功！');
    console.log('🌐 访问地址: https://${BUCKET_NAME}.cos.${REGION}.myqcloud.com/index.html');
  }
});
"

echo "🎉 部署完成！"