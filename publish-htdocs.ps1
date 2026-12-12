# Mirrors the public website into C:\xampp\htdocs so Apache serves it at http://localhost/
# The Node app in this folder stays the source of truth and runs the API.
# Run: powershell -ExecutionPolicy Bypass -File .\publish-htdocs.ps1

$ErrorActionPreference = "Stop"
$source = $PSScriptRoot
$target = Split-Path -Parent $source

$pages = @(
  "index.html",
  "book.html",
  "admin.html",
  "login.html",
  "signup.html",
  "account.html",
  "track.html",
  "review.html"
)

foreach ($page in $pages) {
  Copy-Item -LiteralPath (Join-Path $source $page) -Destination (Join-Path $target $page) -Force
}

Copy-Item -LiteralPath (Join-Path $source "assets") -Destination $target -Recurse -Force

# Keep the original XAMPP dashboard redirect the first time we take over the root entry point.
$entry = Join-Path $target "index.php"
$backup = Join-Path $target "index.php.xampp-backup"
if ((Test-Path -LiteralPath $entry) -and -not (Test-Path -LiteralPath $backup)) {
  Copy-Item -LiteralPath $entry -Destination $backup -Force
}

$entryPhp = @'
<?php
// Bennie Cruzz Handyman Services - Apache entry point.
// The original XAMPP dashboard redirect is kept as index.php.xampp-backup.
readfile(__DIR__ . '/index.html');
'@
Set-Content -LiteralPath $entry -Value $entryPhp -Encoding UTF8

Write-Host ""
Write-Host "Published Bennie Cruzz to $target"
Write-Host "Site:            http://localhost/"
Write-Host "Owner login:     http://localhost/admin.html"
Write-Host "Node API:        http://127.0.0.1:4180 (must be running for booking, payments and admin)"
Write-Host "XAMPP dashboard: http://localhost/dashboard/"
