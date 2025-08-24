#!/usr/bin/env node
const { execSync } = require('child_process');

const issueNumber = process.argv[2];

if (!issueNumber) {
  console.log('使用方法: npm run claude <Issue番号>');
  console.log('例: npm run claude 5');
  process.exit(1);
}

try {
  console.log(`🔍 Issue #${issueNumber} の情報を取得中...`);
  
  const issueJson = execSync(`gh issue view ${issueNumber} --json title,body`, { encoding: 'utf8' });
  const issue = JSON.parse(issueJson);
  
  const prompt = `以下のIssueの要求を実装してください：

**やりたいこと**: ${issue.title}

**詳細**:
${issue.body}

現在のプロジェクト構造を確認して、適切な実装を行ってください。
必要に応じてファイルの作成・編集を行い、動作確認も含めてください。`;

  console.log('🤖 AI（Claude）がコードを書いています...');
  console.log(`Issue: ${issue.title}`);
  console.log('---');
  
  execSync(`claude-code "${prompt}"`, { stdio: 'inherit' });
  
} catch (error) {
  if (error.message.includes('not found')) {
    console.error(`❌ Issue #${issueNumber} が見つかりません`);
  } else {
    console.error('❌ エラー:', error.message);
  }
  process.exit(1);
}
