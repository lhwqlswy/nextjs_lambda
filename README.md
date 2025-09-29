# Next.js Lambda Blog

AWS Lambda上で動作するNext.jsブログアプリケーションです。Server ActionsとTerraformを使用したインフラストラクチャ管理を含む完全なフルスタック構成となっています。

## 🏗️ アーキテクチャ

このプロジェクトは以下のAWSサービスを使用したサーバーレス構成です：

- **AWS Lambda**: Next.jsアプリケーションの実行環境（主にserver actions）
- **CloudFront**: CDNとして静的アセットの配信
- **S3**: 静的ファイル（CSS、JS、画像等）の保存
- **Route53**: DNS管理とドメインルーティング
- **ACM**: SSL/TLS証明書の管理

## 📦 技術スタック

### フロントエンド
- Next.js
- React
- TypeScript
- Tailwind CSS
- Biome

### パッケージマネージャ
- Bun: monorepo + standaloneアプリならpnpmよりbunのほうが良いです

## 🚀 セットアップ

### 前提条件
- Node.js
- Bun
- Terraform

### 1. 依存関係のインストール
```bash
bun install
```

### 2. 環境変数の設定
`terraform/terraform.tfvars`を編集して、あなたの環境に合わせて設定してください：

```hcl
project_name = "nextjs-lambda"  # プロジェクト名
environment  = "dev"            # 環境（dev/staging/prod）
service_name = "web"            # サービス名
domain_name  = "your-domain.com" # 登録済みのドメイン名
```

### 3. 開発環境での実行
```bash
bun run dev
```

## 🏗️ ビルド・デプロイ

### 1. アプリケーションのビルド
```bash
bun run build
```

このコマンドは以下を実行します：
- Next.jsアプリケーションのビルド（standalone出力）
- Lambda用のデプロイメントパッケージ（`dist/admin.zip`）の作成
- 実行スクリプト（`run.sh`）の生成

### 2. インフラストラクチャのデプロイ
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. アプリケーションのデプロイ
デプロイ前に`package.json`内のスクリプトを編集して、実際のリソース名に置き換えてください：

```json
{
  "dev:deploy:next": "aws s3 cp --recursive .next/static s3://{実際のS3バケット名}/_next/static",
  "dev:deploy:static": "aws s3 cp --recursive ./public s3://{実際のS3バケット名}/static",
  "dev:deploy:lambda": "aws lambda update-function-code --function-name {実際のLambda関数名} --zip-file fileb://dist/admin.zip"
}
```

その後、以下のコマンドでデプロイします：

```bash
# 静的アセットのアップロード
bun run dev:deploy:next
bun run dev:deploy:static

# Lambda関数の更新
bun run dev:deploy:lambda
```

## 🛠️ 開発コマンド

```bash
# 開発サーバー起動（Turbopack使用）
bun run dev

# リントチェック
bun run lint

# コードフォーマット
bun run format

# プロダクションビルド
bun run build

# 静的ファイルデプロイ
bun run dev:deploy:next
bun run dev:deploy:static

# Lambda関数更新
bun run dev:deploy:lambda
```

## 📝 Server Actions

プロジェクトにはServer Actionsの実装例が含まれています：

- `src/app/user/actions.ts`: 外部APIからユーザー情報を取得
- `src/app/user/page.tsx`: Server Actionsを使用したクライアントコンポーネント

## 注意点

### デプロイ前の必須作業
1. **`package.json`内のデプロイスクリプト**: `{s3}`と`{lambda}`を実際のリソース名に置き換え
2. **`terraform.tfvars`**: あなたの環境に合わせて値を設定
3. **Route53**: 指定したドメインがAWSで管理されていることを確認
