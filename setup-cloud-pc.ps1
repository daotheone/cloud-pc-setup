# Setup nhanh Git, VS Code va Claude Code CLI tren Windows
$ErrorActionPreference = "Continue"

Write-Host "=== 1. Kiem tra / Cai Git & VS Code ===" -ForegroundColor Cyan
if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget install --id Git.Git -e --silent --accept-package-agreements --accept-source-agreements
    winget install --id Microsoft.VisualStudioCode -e --silent --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "Khong thay winget. Hay cai Git va VS Code thu cong tu trang chu." -ForegroundColor Yellow
}

# Refresh PATH cho session hien tai
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "=== 2. Kiem tra / Cai Node.js LTS (can cho Claude CLI) ===" -ForegroundColor Cyan
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install --id OpenJS.NodeJS.LTS -e --silent --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    }
}

Write-Host "=== 3. Cai Claude Code CLI ===" -ForegroundColor Cyan
if (Get-Command npm -ErrorAction SilentlyContinue) {
    npm install -g @anthropic-ai/claude-code
} else {
    Write-Host "Chua co npm. Hay mo lai PowerShell sau khi cai xong Node.js roi chay: npm install -g @anthropic-ai/claude-code" -ForegroundColor Yellow
}

Write-Host "=== 4. Kiem tra ket qua ===" -ForegroundColor Green
git --version
code --version
node -v
claude --version
