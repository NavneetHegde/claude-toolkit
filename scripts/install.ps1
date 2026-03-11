# install.ps1 — Copy claude-toolkit commands and skills to ~/.claude
# Usage:
#   .\scripts\install.ps1           # install everything globally
#   .\scripts\install.ps1 -Project  # install into current project's .claude\

param(
  [switch]$Project
)

$RepoDir = Split-Path -Parent $PSScriptRoot
$TargetDir = if ($Project) {
  Write-Host "Installing into project: $(Get-Location)\.claude"
  "$(Get-Location)\.claude"
} else {
  Write-Host "Installing globally into: $HOME\.claude"
  "$HOME\.claude"
}

# Install commands
$CommandsTarget = "$TargetDir\commands"
New-Item -ItemType Directory -Force -Path $CommandsTarget | Out-Null
Copy-Item "$RepoDir\commands\*.md" -Destination $CommandsTarget -Force
Write-Host "✓ Commands installed to $CommandsTarget"

# Install skills
$SkillsSrc = "$RepoDir\skills"
$SkillsTarget = "$TargetDir\skills"
$skillDirs = Get-ChildItem -Path $SkillsSrc -Directory -ErrorAction SilentlyContinue
if ($skillDirs) {
  foreach ($skillDir in $skillDirs) {
    $dest = "$SkillsTarget\$($skillDir.Name)"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item "$($skillDir.FullName)\*" -Destination $dest -Recurse -Force
    Write-Host "✓ Skill '$($skillDir.Name)' installed"
  }
} else {
  Write-Host "  (no skills to install yet)"
}

Write-Host ""
Write-Host "Done! Restart Claude Code to pick up new commands and skills."
