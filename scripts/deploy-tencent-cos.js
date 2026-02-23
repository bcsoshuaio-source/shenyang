const COS = require('cos-nodejs-sdk-v5');
const fs = require('fs');
const path = require('path');
const { promisify } = require('util');
const { exec } = require('child_process');

const readFile = promisify(fs.readFile);
const readdir = promisify(fs.readdir);
const stat = promisify(fs.stat);

// 配置 - 需要替换为实际值
const config = {
  bucket: 'tiddlywiki-1257287440',
  region: 'ap-guangzhou',
  secretId: process.env.TENCENT_SECRET_ID || 'YOUR_SECRET_ID',
  secretKey: process.env.TENCENT_SECRET_KEY || 'YOUR_SECRET_KEY',
  buildDir: 'public-dist'
};

const cos = new COS({
  SecretId: config.secretId,
  SecretKey: config.secretKey,
});

async function uploadFile(filePath, remotePath) {
  return new Promise((resolve, reject) => {
    cos.putObject({
      Bucket: config.bucket,
      Region: config.region,
      Key: remotePath,
      Body: fs.createReadStream(filePath),
    }, (err, data) => {
      if (err) reject(err);
      else resolve(data);
    });
  });
}

async function uploadDirectory(dir, prefix = '') {
  const files = await readdir(dir);
  
  for (const file of files) {
    const fullPath = path.join(dir, file);
    const stats = await stat(fullPath);
    const remotePath = prefix + file;
    
    if (stats.isDirectory()) {
      await uploadDirectory(fullPath, remotePath + '/');
    } else {
      console.log(`上传: ${remotePath}`);
      await uploadFile(fullPath, remotePath);
    }
  }
}

async function main() {
  console.log('🚀 开始上传到腾讯云 COS...');
  
  if (!fs.existsSync(config.buildDir)) {
    console.error('❌ 构建目录不存在，请先运行 npm run build');
    process.exit(1);
  }
  
  await uploadDirectory(config.buildDir);
  
  console.log('✅ 上传完成！');
  console.log(`🌐 访问地址: https://${config.bucket}.cos.${config.region}.myqcloud.com/index.html`);
}

main().catch(err => {
  console.error('❌ 上传失败:', err.message);
  process.exit(1);
});
