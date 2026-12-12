# One-command installer for the project-expert skill (Claude Code, Windows PowerShell).
#   irm https://raw.githubusercontent.com/sharafas-om/project-expert-skill/main/install.ps1 | iex
# Optional: $env:CLAUDE_SKILLS_DIR (skills folder), $env:SKILL_URL (package url, e.g. a fork)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$url = if ($env:SKILL_URL) { $env:SKILL_URL } else { 'https://github.com/sharafas-om/project-expert-skill/releases/latest/download/project-expert.skill' }
$skillsDir = if ($env:CLAUDE_SKILLS_DIR) { $env:CLAUDE_SKILLS_DIR } else { Join-Path $HOME '.claude\skills' }
$dest = Join-Path $skillsDir 'project-expert'

$tmp = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $tmp | Out-Null

try {
    Write-Host 'Downloading project-expert...'
    $zip = Join-Path $tmp 'skill.zip'
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp 'out')

    $pkg = Join-Path $tmp 'out\project-expert'
    if (-not (Test-Path (Join-Path $pkg 'SKILL.md'))) { throw 'Invalid package (SKILL.md missing).' }

    New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    Copy-Item -Recurse $pkg $dest

    Write-Host "Installed project-expert to: $dest"
    Write-Host 'Restart Claude Code to load it.'
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
