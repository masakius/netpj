# Corporate Hub Site — SharePoint Online

モダンデザインの SharePoint ハブサイト一式。PnP PowerShell で自動プロビジョニングします。

## 構成内容

| ページ           | 主なウェブパーツ                                  |
|-----------------|--------------------------------------------------|
| ホーム           | Hero、ニュース×2、クイックリンク、イベント、People |
| ニュース         | ニュース（カード・全ハブ集約）                    |
| プロジェクト     | Sites、イベント（マイルストーン）                |
| お問い合わせ     | Microsoft Forms 埋め込み、ContactDetails         |

### テーマ

| ファイル                    | 説明                  |
|----------------------------|-----------------------|
| `theme/corporate-dark.json`  | ダークテーマ（推奨）  |
| `theme/corporate-light.json` | ライトテーマ          |

---

## 前提条件

- PowerShell 7+
- [PnP.PowerShell](https://pnp.github.io/powershell/) モジュール
- SharePoint 管理者権限

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
```

---

## デプロイ手順

### 1. ハブサイト作成・設定

```powershell
.\scripts\Deploy-HubSite.ps1 `
    -TenantUrl    "https://contoso-admin.sharepoint.com" `
    -HubSiteUrl   "https://contoso.sharepoint.com/sites/hub" `
    -SiteTitle    "Corporate Hub"
```

スクリプトが行うこと:

1. コミュニケーションサイトを作成
2. ハブサイトとして登録
3. `Corporate Dark` テーマを適用
4. サイトデザイン・スクリプトを登録・適用
5. PnP テンプレート（ページ・ナビ・リスト）を適用
6. ハブナビゲーションを設定

### 2. サイトをハブに関連付け

```powershell
.\scripts\Register-AssociateSite.ps1 `
    -HubSiteUrl "https://contoso.sharepoint.com/sites/hub" `
    -AssociateSiteUrls @(
        "https://contoso.sharepoint.com/sites/hr",
        "https://contoso.sharepoint.com/sites/marketing",
        "https://contoso.sharepoint.com/sites/it"
    )
```

---

## ファイル構成

```
netpj/
├── scripts/
│   ├── Deploy-HubSite.ps1          # メインデプロイスクリプト
│   └── Register-AssociateSite.ps1  # ハブ関連付けスクリプト
├── templates/
│   └── hub-site-template.xml       # PnP プロビジョニングテンプレート
├── site-design/
│   └── hub-site-script.json        # サイトデザインスクリプト
├── theme/
│   ├── corporate-dark.json         # ダークテーマ
│   └── corporate-light.json        # ライトテーマ
└── README.md
```

---

## カスタマイズ

### テーマカラー変更

`theme/corporate-dark.json` の `themePrimary` などを編集し、
再デプロイ時に `Add-PnPTenantTheme -Overwrite` で上書きします。

### ページ追加

`templates/hub-site-template.xml` に `<pnp:ClientSidePage>` ブロックを追加し、
`Invoke-PnPSiteTemplate` を再実行します。

### ナビゲーション変更

`site-design/hub-site-script.json` の `addNavLink` アクションを編集するか、
`scripts/Deploy-HubSite.ps1` 内の `$navItems` 配列を更新します。
