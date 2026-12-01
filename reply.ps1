param([string]$Text = '', [string]$File = '', [string]$Channel = '', [string]$ReplyTo = '', [switch]$Mention, [string]$Ping = '')
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$token = (Get-Content (Join-Path $PSScriptRoot 'token.txt') -Raw).Trim()
$cfg = Get-Content (Join-Path $PSScriptRoot 'config.json') -Raw | ConvertFrom-Json
if (-not $Channel) { $Channel = (Get-Content (Join-Path $PSScriptRoot 'last-channel.txt') -Raw).Trim() }
if ($File) { $Text = [IO.File]::ReadAllText($File, [Text.Encoding]::UTF8) }
if (-not $Text) { throw 'nothing to send' }
$rest = $Text.Trim()
$n = 0
while ($rest) {
    $cut = if ($rest.Length -le 1900) { $rest.Length } else { $c = $rest.LastIndexOf("`n", 1900); if ($c -lt 500) { 1900 } else { $c } }
    $users = New-Object System.Collections.ArrayList
    $part = $rest.Substring(0, $cut)
    if ($Mention -and $n -eq 0) { $part = "<@$($cfg.owner)> " + $part; [void]$users.Add([string]$cfg.owner) }
    if ($Ping -and $n -eq 0) { $part = "<@$Ping> " + $part; [void]$users.Add($Ping) }
    $msg = @{ content = $part; allowed_mentions = @{ parse = New-Object System.Collections.ArrayList; users = $users } }
    if ($ReplyTo -and $n -eq 0) { $msg.message_reference = @{ message_id = $ReplyTo; fail_if_not_exists = $false } }
    $body = $msg | ConvertTo-Json -Depth 4 -Compress
    Invoke-RestMethod -Uri "https://discord.com/api/v10/channels/$Channel/messages" -Method Post -UserAgent 'DiscordBot (agent-relay, 1.0)' -Headers @{ Authorization = "Bot $token" } -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body)) | Out-Null
    $rest = $rest.Substring($cut).TrimStart("`n")
    $n++
    Start-Sleep -Milliseconds 600
}
"sent $n message(s)"
