# Copies the .proto files from courier-proto into the Bruno collection.
#
#   ./scripts/courier-sync-protos.ps1                 # latest courier-proto
#   ./scripts/courier-sync-protos.ps1 -Version v0.3.0 # a tag, branch or commit
#
# Uses the Go module cache, so it works with the same access you already use
# to build the Courier services (GOPRIVATE / git credentials).
param([string]$Version = 'latest')

$ErrorActionPreference = 'Stop'
$module = "github.com/ChumelRamirez/courier-proto@$Version"
$info = go mod download -json $module | ConvertFrom-Json
if (-not $info.Dir) { throw "go mod download failed for $module" }

$dest = Join-Path $PSScriptRoot '..\courier\protos'
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse (Join-Path $info.Dir 'proto') $dest
Set-Content -Path (Join-Path $dest 'VERSION') -Value "$($info.Path)@$($info.Version)" -Encoding utf8
Write-Host "Synced protos from $($info.Path)@$($info.Version)"
