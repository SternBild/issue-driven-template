#!/bin/bash
echo "🔧 Issue駆動開発環境をセットアップ中..."

# GitHub用のフォルダ作成
mkdir -p .github/ISSUE_TEMPLATE

# Issue作成用のテンプレートファイル作成
cat > .github/ISSUE_TEMPLATE/feature.yml << 'EOF'
name: "✨ やりたいこと"
description: "新機能の追加や修正したいこと"
title: "[TODO] "
labels: ["enhancement"]
body:
  - type: textarea
    id: summary
    attributes:
      label: "何をしたいか？"
      placeholder: "例：ユーザーがログインできる機能を作りたい"
    validations:
      required: true
  
  - type: textarea
    id: claude-instruction
    attributes:
      label: "AIへの具体的な指示"
      placeholder: |
        例：
        - HTMLとJavaScriptでログインフォームを作成
        - メールアドレスとパスワードの入力欄
        - 入力チェック機能も付ける
    validations:
      required: true
  
  - type: textarea
    id: acceptance
    attributes:
      label: "完了したと言えるのはどんな状態？"
      value: |
        - [ ] 動作確認できた
        - [ ] 必要に応じてテスト追加
        - [ ] READMEに使い方を書いた
EOF

# Pull Request作成時のテンプレート作成
cat > .github/pull_request_template.md << 'EOF'
## 何を変更したか
<!-- 実装・修正した内容を簡単に書いてください -->

## 関連するIssue
Closes #

## 確認したこと
- [ ] 動作確認済み
- [ ] 不要なコードは削除した
- [ ] READMEを更新した（必要に応じて）
EOF

# AI連携用のスクリプト作成
cat > claude-helper.js << 'EOF'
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
EOF

# package.jsonファイル作成
cat > package.json << 'EOF'
{
  "name": "issue-driven-project",
  "version": "1.0.0",
  "scripts": {
    "claude": "node claude-helper.js",
    "setup": "./setup.sh"
  }
}
EOF

chmod +x setup.sh
chmod +x claude-helper.js

echo "✅ セットアップ完了！"
echo ""
echo "📝 このファイルがテンプレートとして保存されました"
echo "今後新しいプロジェクトを作る時に使い回せます"