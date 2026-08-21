$ErrorActionPreference = "Stop"

$RepoName = "GMGearWrath-WoW335"
$Description = "Addon GM para WoW 3.3.5a (WotLK): kits Wrathful por classe/spec, historico permanente, anti-duplicacao e desfazer."
$Tag = "v9.0"
$ReleaseZip = "releases/GMGearWrath_WoW335_V9.zip"

function Banner {
    Clear-Host
    Write-Host "==============================================================" -ForegroundColor Yellow
    Write-Host " GM GEAR WRATH - PUBLICADOR GITHUB CORRIGIDO" -ForegroundColor Yellow
    Write-Host "==============================================================" -ForegroundColor Yellow
    Write-Host " Repo padrao: $RepoName"
    Write-Host " Versao: $Tag"
    Write-Host ""
}

function Require-Command($name, $wingetId) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
        Write-Host "$name nao encontrado." -ForegroundColor Yellow

        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            throw "winget nao foi encontrado. Instale $name manualmente e rode novamente."
        }

        $answer = Read-Host "Deseja instalar $name agora pelo winget? (S/N)"
        if ($answer -notmatch '^[SsYy]$') {
            throw "$name e necessario para continuar."
        }

        winget install --id $wingetId -e --accept-package-agreements --accept-source-agreements

        if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
            throw "A instalacao terminou, mas $name ainda nao foi encontrado neste terminal. Feche e abra o terminal novamente."
        }
    }
}

# Executa um comando GH esperado poder falhar sem derrubar o PowerShell 5.1.
function Test-GhCommand {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Arguments
    )

    $oldErrorAction = $ErrorActionPreference
    $ErrorActionPreference = "Continue"

    try {
        $cmd = "gh $Arguments 1>NUL 2>NUL"
        cmd.exe /d /c $cmd | Out-Null
        return ($LASTEXITCODE -eq 0)
    }
    finally {
        $ErrorActionPreference = $oldErrorAction
    }
}

Banner

Require-Command "git" "Git.Git"
Require-Command "gh" "GitHub.cli"

Banner
Write-Host "[1/8] Verificando login do GitHub..." -ForegroundColor Cyan

if (-not (Test-GhCommand "auth status")) {
    Write-Host "Abrindo login oficial do GitHub..." -ForegroundColor Yellow
    gh auth login -w
}

$Owner = (& gh api user --jq ".login").Trim()
if (-not $Owner) {
    throw "Nao foi possivel identificar sua conta GitHub."
}

Write-Host "Conta conectada: $Owner" -ForegroundColor Green

Set-Location $PSScriptRoot

Write-Host "[2/8] Verificando repositorio local..." -ForegroundColor Cyan
if (-not (Test-Path ".git")) {
    git init
}
git branch -M main

if (-not (git config user.name)) {
    git config user.name $Owner
}

if (-not (git config user.email)) {
    $gitEmail = Read-Host "Digite o email usado no GitHub para registrar o commit"
    if ($gitEmail) {
        git config user.email $gitEmail
    }
}

Write-Host "[3/8] Salvando alteracoes locais..." -ForegroundColor Cyan
git add .

$hasChanges = git status --porcelain
if ($hasChanges) {
    git commit -m "Atualiza GM Gear Wrath V9"
} else {
    Write-Host "Commit local ja existe. Nenhuma alteracao nova." -ForegroundColor DarkGray
}

$FullRepo = "$Owner/$RepoName"

Write-Host "[4/8] Verificando se $FullRepo ja existe..." -ForegroundColor Cyan
$repoExists = Test-GhCommand "repo view `"$FullRepo`""

if (-not $repoExists) {
    Write-Host "Repositorio ainda nao existe. Criando agora..." -ForegroundColor Yellow

    gh repo create $RepoName `
        --public `
        --description $Description `
        --source "." `
        --remote origin `
        --push

    if ($LASTEXITCODE -ne 0) {
        throw "O GitHub CLI nao conseguiu criar o repositorio."
    }

    Write-Host "Repositorio criado e arquivos enviados." -ForegroundColor Green
}
else {
    Write-Host "Repositorio ja existe. Atualizando..." -ForegroundColor Yellow

    $origin = git remote get-url origin 2>$null
    if (-not $origin) {
        git remote add origin "https://github.com/$FullRepo.git"
    }

    git push -u origin main

    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao enviar a branch main para o GitHub."
    }
}

Write-Host "[5/8] Atualizando descricao..." -ForegroundColor Cyan
gh repo edit $FullRepo --description $Description

Write-Host "[6/8] Adicionando topicos..." -ForegroundColor Cyan
$topics = @(
    "wow",
    "wotlk",
    "wow-335a",
    "addon",
    "lua",
    "gamemaster",
    "azerothcore"
)

foreach ($topic in $topics) {
    try {
        gh repo edit $FullRepo --add-topic $topic 2>$null
    }
    catch {
        Write-Host "Aviso: nao foi possivel adicionar o topico $topic. Continuando..." -ForegroundColor DarkYellow
    }
}

Write-Host "[7/8] Criando/atualizando Release $Tag..." -ForegroundColor Cyan

if (-not (Test-Path $ReleaseZip)) {
    throw "Arquivo da release nao encontrado: $ReleaseZip"
}

$releaseExists = Test-GhCommand "release view `"$Tag`" --repo `"$FullRepo`""

if ($releaseExists) {
    Write-Host "Release ja existe. Atualizando ZIP..." -ForegroundColor Yellow
    gh release upload $Tag $ReleaseZip --repo $FullRepo --clobber
}
else {
    Write-Host "Criando nova Release..." -ForegroundColor Yellow

    if (Test-Path "RELEASE_NOTES_V9.md") {
        gh release create $Tag $ReleaseZip `
            --repo $FullRepo `
            --title "GM Gear Wrath V9 - WoW 3.3.5a" `
            --notes-file "RELEASE_NOTES_V9.md"
    }
    else {
        gh release create $Tag $ReleaseZip `
            --repo $FullRepo `
            --title "GM Gear Wrath V9 - WoW 3.3.5a" `
            --notes "GM Gear Wrath V9 para WoW 3.3.5a."
    }
}

if ($LASTEXITCODE -ne 0) {
    throw "Falha ao criar ou atualizar a Release."
}

Write-Host "[8/8] Verificando publicacao..." -ForegroundColor Cyan

$repoUrl = "https://github.com/$FullRepo"
$releaseUrl = "https://github.com/$FullRepo/releases/tag/$Tag"

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Green
Write-Host " PUBLICACAO CONCLUIDA" -ForegroundColor Green
Write-Host "==============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Repositorio:" -ForegroundColor Yellow
Write-Host $repoUrl
Write-Host ""
Write-Host "Download / Release:" -ForegroundColor Yellow
Write-Host $releaseUrl
Write-Host ""
Write-Host "Seu commit anterior foi aproveitado. Nada precisou ser apagado." -ForegroundColor Green
Write-Host ""

$open = Read-Host "Deseja abrir o repositorio no navegador agora? (S/N)"
if ($open -match '^[SsYy]$') {
    Start-Process $repoUrl
}

Write-Host ""
Read-Host "Pressione ENTER para fechar"
