# Quick setup of Git, GitHub CLI, VS Code, Node.js and Claude Code CLI on Windows
$ErrorActionPreference = "Continue"

function Update-SessionPath {
    $machine = [System.Environment]::GetEnvironmentVariable("Path","Machine")
    $user    = [System.Environment]::GetEnvironmentVariable("Path","User")
    $env:Path = "$machine;$user;$env:APPDATA\npm"
}

function Install-Winget($id) {
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

Write-Host "=== 1. Git, GitHub CLI, VS Code ===" -ForegroundColor Cyan
if ($hasWinget) {
    Install-Winget "Git.Git"
    Install-Winget "GitHub.cli"
    Install-Winget "Microsoft.VisualStudioCode"
} else {
    Write-Host "winget not found. Install Git, GitHub CLI and VS Code manually." -ForegroundColor Yellow
}
Update-SessionPath

Write-Host "=== 2. Node.js LTS (required for Claude CLI) ===" -ForegroundColor Cyan
if (-not (Get-Command node -ErrorAction SilentlyContinue) -and $hasWinget) {
    Install-Winget "OpenJS.NodeJS.LTS"
    Update-SessionPath
}

Write-Host "=== 3. Claude Code CLI ===" -ForegroundColor Cyan
if (Get-Command npm -ErrorAction SilentlyContinue) {
    npm install -g @anthropic-ai/claude-code
    # Make sure npm's global bin folder is on the permanent user PATH
    $npmBin = Join-Path $env:APPDATA "npm"
    $userPath = [System.Environment]::GetEnvironmentVariable("Path","User")
    if (($userPath -split ";") -notcontains $npmBin) {
        [System.Environment]::SetEnvironmentVariable("Path", "$userPath;$npmBin", "User")
    }
    Update-SessionPath
} else {
    Write-Host "npm not found. Reopen PowerShell, then run: npm install -g @anthropic-ai/claude-code" -ForegroundColor Yellow
}

Write-Host "=== 4. Versions ===" -ForegroundColor Green
git --version
gh --version
code --version
node -v
claude --version

Write-Host "=== 5. Sign in ===" -ForegroundColor Cyan
if (Get-Command gh -ErrorAction SilentlyContinue) {
    gh auth status 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Logging in to GitHub..." -ForegroundColor Yellow
        gh auth login -h github.com -p https -w
    }
    gh auth setup-git
}
if (Get-Command claude -ErrorAction SilentlyContinue) {
    Write-Host "Starting Claude Code - complete the login prompt, then exit with /exit." -ForegroundColor Yellow
    claude
}
