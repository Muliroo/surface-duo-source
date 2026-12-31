param(
    [Parameter(Mandatory = $false)]
    [string]$GitHubUser,

    [Parameter(Mandatory = $false)]
    [string]$RepoName = "surface-duo-source",

    [Parameter(Mandatory = $false)]
    [ValidateSet("public", "private")]
    [string]$Visibility = "public"
)

$ErrorActionPreference = "Stop"

# 1. Resolve source folder
$SourceDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "Pasta da Source: $SourceDir"

# 2. Ask for GitHub username if not provided
if ([string]::IsNullOrWhiteSpace($GitHubUser)) {
    $GitHubUser = Read-Host "Digite seu usuario (ou organizacao) do GitHub"
}
if ([string]::IsNullOrWhiteSpace($GitHubUser)) {
    throw "Usuario do GitHub obrigatorio."
}
if ([string]::IsNullOrWhiteSpace($RepoName)) {
    throw "Nome do repositorio obrigatorio."
}

# 3. Verify repo.json and manifest exist
if (-not (Test-Path (Join-Path $SourceDir "repo.json"))) {
    throw "repo.json nao encontrado em $SourceDir"
}

# 4. Run Source validator if Python and script are available
$Validator = Join-Path (Split-Path -Parent $SourceDir) "deliverables\surface-duo-one-shot\scripts\verify_source.py"
if ((Get-Command python -ErrorAction SilentlyContinue) -and (Test-Path $Validator)) {
    Write-Host "Validando Source..."
    python $Validator $SourceDir
    if ($LASTEXITCODE -ne 0) {
        throw "Falha na validacao da Source."
    }
}

# 5. Initialize Git repo safely (no destructive commands)
Set-Location $SourceDir
if (-not (Test-Path ".git")) {
    git init
    git branch -M main
} else {
    git branch -M main
}

# 6. Ensure local Git identity exists, then stage and commit
if (-not (git config user.name)) {
    git config user.name $GitHubUser
}
if (-not (git config user.email)) {
    git config user.email "$GitHubUser@users.noreply.github.com"
}
git add .
$status = git status --porcelain
if ($status) {
    git commit -m "Publish Surface Duo 1.0.0 builtin Jinsb Source"
} else {
    Write-Host "Nenhuma alteracao nova para commitar."
}

# 7. Create remote repository if GitHub CLI (gh) is installed and authenticated
$RemoteUrl = "https://github.com/$GitHubUser/$RepoName.git"
$hasGh = Get-Command gh -ErrorAction SilentlyContinue
if ($hasGh) {
    Write-Host "Verificando autenticacao no GitHub CLI (gh)..."
    gh auth status 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        gh repo view "$GitHubUser/$RepoName" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Criando repositorio $GitHubUser/$RepoName ($Visibility)..."
            gh repo create "$GitHubUser/$RepoName" "--$Visibility" --source=. --remote=origin --push
            if ($LASTEXITCODE -ne 0) {
                throw "Falha ao criar/publicar repositorio com gh."
            }
            Write-Host ""
            Write-Host "Publicado com sucesso!"
            Write-Host "Adicione no Jinsb -> Sources -> +:"
            Write-Host "https://raw.githubusercontent.com/$GitHubUser/$RepoName/main/"
            exit 0
        }
    }
}

# 8. Configure origin and push via Git
$remotes = @(git remote)
if ($remotes -notcontains "origin") {
    git remote add origin $RemoteUrl
} else {
    $existingOrigin = git remote get-url origin
    if ($existingOrigin -ne $RemoteUrl) {
        Write-Host "Remote 'origin' atual: $existingOrigin"
        Write-Host "Atualizando para: $RemoteUrl"
        git remote set-url origin $RemoteUrl
    }
}

Write-Host "Enviando para $RemoteUrl ..."
git push -u origin main
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Se o repositorio ainda nao existir, crie um repositorio vazio em:"
    Write-Host "https://github.com/new (nome: $RepoName)"
    Write-Host "Depois execute novamente este script."
    exit 1
}

Write-Host ""
Write-Host "Publicado com sucesso!"
Write-Host "Adicione no Jinsb -> Sources -> +:"
Write-Host "https://raw.githubusercontent.com/$GitHubUser/$RepoName/main/"
