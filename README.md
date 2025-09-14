# Next.js Lambda Blog

AWS Lambda上で動作するNext.jsブログアプリケーションです。Server ActionsとTerraformを使用したインフラストラクチャ管理を含む完全なフルスタック構成となっています。

## 注意点
- `package.json`内のdeploy scriptのs3とlambda function nameの差し替えしてください。
- terraform実行する前に必要な引数を設定してください。
