#Requires -Modules PnP.PowerShell
<#
.SYNOPSIS
    かっこいい SharePoint ハブサイトを展開するスクリプト

.DESCRIPTION
    PnP.PowerShell を使用して SharePoint Online にモダンなハブサイトを
    プロビジョニングします。テーマ・ナビゲーション・ページを一括構成します。

.PARAMETER TenantUrl
    テナントの管理 URL (例: https://contoso-admin.sharepoint.com)

.PARAMETER HubSiteUrl
    ハブサイトとして登録するサイトの URL

.PARAMETER SiteTitle
    サイトのタイトル

.EXAMPLE
    .\Deploy-HubSite.ps1 `
        -TenantUrl "https://contoso-admin.sharepoint.com" `
        -HubSiteUrl "https://contoso.sharepoint.com/sites/hub" `
        -SiteTitle "Corporate Hub"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$TenantUrl,

    [Parameter(Mandatory)]
    [string]$HubSiteUrl,

    [Parameter(Mandatory)]
    [string]$SiteTitle,

    [string]$SiteAlias = "hub",

    [string]$TemplatePath = "$PSScriptRoot\..\templates\hub-site-template.xml",

    [string]$ThemePath = "$PSScriptRoot\..\theme\corporate-dark.json",

    [string]$SiteDesignPath = "$PSScriptRoot\..\site-design\hub-site-script.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host "`n▶ $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "  ✔ $Message" -ForegroundColor Green
}

# ─────────────────────────────────────────────
# 1. 接続
# ─────────────────────────────────────────────
Write-Step "SharePoint Online に接続中..."
Connect-PnPOnline -Url $TenantUrl -Interactive
Write-Success "テナント管理センターに接続しました"

# ─────────────────────────────────────────────
# 2. コミュニケーションサイト作成
# ─────────────────────────────────────────────
Write-Step "コミュニケーションサイトを作成中..."

$existingSite = Get-PnPTenantSite -Url $HubSiteUrl -ErrorAction SilentlyContinue
if ($null -eq $existingSite) {
    New-PnPSite -Type CommunicationSite `
        -Title $SiteTitle `
        -Url $HubSiteUrl `
        -Lcid 1041 `
        -Wait
    Write-Success "サイトを作成しました: $HubSiteUrl"
} else {
    Write-Success "既存のサイトを使用します: $HubSiteUrl"
}

# ─────────────────────────────────────────────
# 3. ハブサイトとして登録
# ─────────────────────────────────────────────
Write-Step "ハブサイトとして登録中..."
Connect-PnPOnline -Url $HubSiteUrl -Interactive

$hubInfo = Get-PnPHubSite -Identity $HubSiteUrl -ErrorAction SilentlyContinue
if ($null -eq $hubInfo) {
    Register-PnPHubSite -Site $HubSiteUrl
    Write-Success "ハブサイトとして登録しました"
} else {
    Write-Success "既にハブサイトとして登録済みです"
}

# ─────────────────────────────────────────────
# 4. テーマ適用
# ─────────────────────────────────────────────
Write-Step "カスタムテーマを適用中..."
$theme = Get-Content $ThemePath -Raw | ConvertFrom-Json

# テーマをテナントに追加
Connect-PnPOnline -Url $TenantUrl -Interactive
Add-PnPTenantTheme -Name "Corporate Dark" -Palette $theme -IsInverted $true -Overwrite

# サイトにテーマを適用
Connect-PnPOnline -Url $HubSiteUrl -Interactive
Set-PnPWebTheme -Theme "Corporate Dark"
Write-Success "テーマを適用しました"

# ─────────────────────────────────────────────
# 5. サイトデザイン・スクリプト適用
# ─────────────────────────────────────────────
Write-Step "サイトデザインを適用中..."
$scriptContent = Get-Content $SiteDesignPath -Raw

Connect-PnPOnline -Url $TenantUrl -Interactive
$existingScript = Get-PnPSiteScript | Where-Object { $_.Title -eq "Hub Site Script" }
if ($existingScript) {
    $siteScript = Set-PnPSiteScript -Identity $existingScript.Id -Content $scriptContent
} else {
    $siteScript = Add-PnPSiteScript -Title "Hub Site Script" -Content $scriptContent
}

$existingDesign = Get-PnPSiteDesign | Where-Object { $_.Title -eq "Corporate Hub Design" }
if ($existingDesign) {
    $siteDesign = Set-PnPSiteDesign -Identity $existingDesign.Id -SiteScriptIds $siteScript.Id
} else {
    $siteDesign = Add-PnPSiteDesign `
        -Title "Corporate Hub Design" `
        -SiteScriptIds $siteScript.Id `
        -WebTemplate CommunicationSite
}

Connect-PnPOnline -Url $HubSiteUrl -Interactive
Invoke-PnPSiteDesign -Identity $siteDesign.Id -WebUrl $HubSiteUrl
Write-Success "サイトデザインを適用しました"

# ─────────────────────────────────────────────
# 6. PnP テンプレート適用（ページ・ナビ・コンテンツ）
# ─────────────────────────────────────────────
Write-Step "PnP テンプレートを適用中（ページ・ナビゲーション・コンテンツ）..."
Invoke-PnPSiteTemplate -Path $TemplatePath -ClearNavigation
Write-Success "テンプレートを適用しました"

# ─────────────────────────────────────────────
# 7. ハブナビゲーション設定
# ─────────────────────────────────────────────
Write-Step "ハブナビゲーションを設定中..."

$navItems = @(
    @{ Name = "ホーム";         Url = "$HubSiteUrl/SitePages/Home.aspx" }
    @{ Name = "ニュース";       Url = "$HubSiteUrl/SitePages/News.aspx" }
    @{ Name = "ドキュメント";   Url = "$HubSiteUrl/Shared%20Documents" }
    @{ Name = "プロジェクト";   Url = "$HubSiteUrl/SitePages/Projects.aspx" }
    @{ Name = "お問い合わせ";   Url = "$HubSiteUrl/SitePages/Contact.aspx" }
)

# 既存ハブナビをクリア
$hubNav = Get-PnPHubSiteChild -Identity $HubSiteUrl
Set-PnPHubSite -Identity $HubSiteUrl -HideNameInNavigation $false

foreach ($item in $navItems) {
    Add-PnPNavigationNode `
        -Location TopNavigationBar `
        -Title $item.Name `
        -Url $item.Url
}
Write-Success "ハブナビゲーションを設定しました"

# ─────────────────────────────────────────────
# 8. 完了
# ─────────────────────────────────────────────
Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Magenta
Write-Host " ✅ ハブサイトの展開が完了しました！" -ForegroundColor Magenta
Write-Host " 🌐 URL: $HubSiteUrl" -ForegroundColor Magenta
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━`n" -ForegroundColor Magenta
