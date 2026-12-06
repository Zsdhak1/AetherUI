param(
    [string]$QsbExe = "G:\Projects\CodexProjects\Scompetition\Scompetition\build\references\qt6-shadertools\6.8.3\msvc2022_64\bin\qsb.exe"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $QsbExe)) {
    throw "qsb.exe not found at: $QsbExe"
}

$QsbDir = Split-Path -Parent $QsbExe
$QtBinDir = "G:\Dev\Qt\6.8.3\msvc2022_64\bin"
$env:PATH = "$QsbDir;$QtBinDir;$env:PATH"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AetherRoot = Split-Path -Parent $ScriptDir
$AssetsDir = Join-Path $AetherRoot "src\Aether\UI\assets"
New-Item -ItemType Directory -Force -Path $AssetsDir | Out-Null

$Shaders = @(
    "rounded_shadow",
    "linear_progress",
    "circular_progress",
    "expressive_shape",
    "dashed_border"
)

foreach ($Name in $Shaders) {
    $FragIn = Join-Path $ScriptDir "shaders\$Name.frag"
    $QsbOut = Join-Path $AssetsDir "$Name.frag.qsb"
    if (-not (Test-Path $FragIn)) {
        throw "Shader source not found: $FragIn"
    }
    Write-Host "[rebake_shaders] Compiling $FragIn -> $QsbOut"
    & $QsbExe --glsl "150,330,300es" --hlsl 50 --msl 12 -o $QsbOut $FragIn
    if ($LASTEXITCODE -ne 0) {
        throw "qsb.exe failed for $Name with exit code $LASTEXITCODE"
    }
}

Write-Host "[rebake_shaders] All $($Shaders.Count) shaders baked successfully."
