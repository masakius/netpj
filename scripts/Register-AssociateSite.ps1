#Requires -Modules PnP.PowerShell
<#
.SYNOPSIS
    既存のチームサイト / コミュニケーションサイトをハブに関連付けるスクリプト

.PARAMETER HubSiteUrl
    関連付け先のハブサイト URL

.PARAMETER AssociateSiteUrls
    関連付けるサイトの URL 配列（カンマ区切りで複数指定可）

.EXAMPLE
    .\Register-AssociateSite.ps1 `
        -HubSiteUrl "https://contoso.sharepoint.com/sites/hub" `
        -AssociateSiteUrls @(
            "https://contoso.sharepoint.com/sites/hr",
            "https://contoso.sharepoint.com/sites/marketing"
        )
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$HubSiteUrl,

    [Parameter(Mandatory)]
    [string[]]$AssociateSiteUrls
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Connect-PnPOnline -Url $HubSiteUrl -Interactive

foreach ($siteUrl in $AssociateSiteUrls) {
    Write-Host "▶ 関連付け中: $siteUrl" -ForegroundColor Cyan
    try {
        Add-PnPHubSiteAssociation -Site $siteUrl -HubSite $HubSiteUrl
        Write-Host "  ✔ 完了" -ForegroundColor Green
    } catch {
        Write-Warning "  ✘ 失敗: $_"
    }
}

Write-Host "`n✅ すべての関連付けが完了しました" -ForegroundColor Magenta
