<#
  Global AI Development Toolkit - installer (Windows / PowerShell 5+)

  Copies the toolkit's agents, commands and skills into the Trae global config
  directory (~/.trae by default) so they are available in every workspace.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
    powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Force
    powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -TraeHome "C:\Users\me\.trae"

  Parameters:
    -TraeHome <path>  Trae global config directory. Default: $env:USERPROFILE\.trae
    -Force            Overwrite files that already exist.
#>
[CmdletBinding()]
param(
    [string]$TraeHome = (Join-Path $env:USERPROFILE ".trae"),
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$dirs = @("agents", "commands", "skills")

Write-Host ""
Write-Host "Global AI Development Toolkit - installer" -ForegroundColor Cyan
Write-Host "  Repo   : $repoRoot"
Write-Host "  Target : $TraeHome"
Write-Host ""

if (-not (Test-Path $TraeHome)) {
    Write-Host "Target directory does not exist. Create it first or point -TraeHome at your Trae config." -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path $TraeHome | Out-Null
}

$installed = 0
$skipped = 0

foreach ($dir in $dirs) {
    $src = Join-Path $repoRoot $dir
    if (-not (Test-Path $src)) {
        Write-Host "  ! missing source folder: $dir" -ForegroundColor Red
        continue
    }
    $dst = Join-Path $TraeHome $dir
    New-Item -ItemType Directory -Force -Path $dst | Out-Null

    Get-ChildItem -Path $src -Force | ForEach-Object {
        $target = Join-Path $dst $_.Name
        if ((Test-Path $target) -and (-not $Force)) {
            Write-Host "  skip  $dir/$($_.Name)  (exists - use -Force to overwrite)" -ForegroundColor Yellow
            $script:skipped++
        }
        else {
            Copy-Item -Path $_.FullName -Destination $dst -Recurse -Force
            Write-Host "  ok    $dir/$($_.Name)" -ForegroundColor Green
            $script:installed++
        }
    }
}

Write-Host ""
Write-Host "Files installed: $installed   skipped: $skipped" -ForegroundColor Cyan

# --- MCP hint -----------------------------------------------------------------
$mcpFragment = Join-Path $repoRoot "mcp\mcp.fragment.json"
$traeUserData = Join-Path $env:APPDATA "Trae\User\mcp.json"
Write-Host ""
Write-Host "MCP servers (optional):" -ForegroundColor Cyan
Write-Host "  Merge the 'mcpServers' entries from:"
Write-Host "    $mcpFragment"
Write-Host "  into your Trae MCP config:"
Write-Host "    $traeUserData"
Write-Host "  Requires 'npx' (Node.js) and 'uvx' (uv / Python). See INSTALL.md."
Write-Host ""
Write-Host "Done. Restart Trae (or reload the window), then run:  /aidt" -ForegroundColor Cyan
Write-Host ""
