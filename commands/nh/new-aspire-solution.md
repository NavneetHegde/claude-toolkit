Scaffold a new .NET Aspire solution interactively.

## Prerequisites (checked at runtime, reported in summary)
- .NET SDK with Aspire workload: `dotnet workload install aspire`
- Docker Desktop installed and startable
- `aspire` CLI on PATH (installed via the Aspire workload)

## Steps

### 1. Fetch latest Aspire.AppHost.Sdk versions from NuGet

- GET `https://api.nuget.org/v3-flatcontainer/aspire.apphost.sdk/index.json`
- From the `versions` array:
  - Keep only stable releases: entries that match `^\d+\.\d+\.\d+$` (no pre-release suffixes)
  - Keep only entries where the major version is >= 9
  - Take up to the last 3 (sorted ascending — last = newest); use however many exist if fewer than 3
- If the fetch fails or returns zero qualifying versions, skip to step 2 and present "Other" only

### 2. Fetch installed .NET SDK versions

- Run `dotnet --list-sdks` via Bash
- Parse the output (format: `9.0.300 [path]`) to extract version numbers
- Take up to the last 3, newest first, as options for the global.json question
- If the command fails, fall back to hard-coded options: `10.0.200`, `9.0.300`

### 3. Collect inputs (AskUserQuestion — call 1 of 3: solution name)

- Question: "Choose a solution name or select Other to type your own"
- Options: "MyAspireApp", "MyService", "MyPlatform"
- Validate the result:
  - Must start with a letter
  - May contain only letters, digits, dots, hyphens, or underscores
  - If invalid, re-ask using a new AskUserQuestion with the same options and an error note in the question text — do not stop

### 4. Collect inputs (AskUserQuestion — call 2 of 3: versions)

Two questions in one call:
- "Which Aspire.AppHost.Sdk version?" — use fetched stable versions (newest first) plus Other
- ".NET SDK version for global.json?" — use installed SDK versions (newest first) plus Other

If the user selects "Other" for one or both, collect the missing values in a single third AskUserQuestion call (one question per missing version). Validate each typed version:
- Must match `^\d+\.\d+\.\d+$`
- For the Aspire SDK version, verify it exists on NuGet: GET `https://api.nuget.org/v3-flatcontainer/aspire.apphost.sdk/<version>/aspire.apphost.sdk.<version>.nupkg` — if the response is not 200, tell the user the version was not found and re-ask

### 5. Check target directory

- Default parent: current working directory
- If `<SolutionName>/` already exists there, tell the user and stop

### 6. Create solution structure

Use the Write tool for every file. Do not use Bash mkdir.

```
<SolutionName>/
├── AppHost/
│   └── AppHost.cs
├── src/
│   └── .gitkeep
├── tests/
│   └── .gitkeep
├── docs/
│   └── .gitkeep
├── .aspire/
│   └── settings.json
├── .editorconfig
├── global.json
├── <SolutionName>.slnx
└── aspire-run.ps1
```

Print each file path as it is created (e.g. `  created AppHost/AppHost.cs`). If any Write call fails, list all files that were already created, tell the user the scaffold is incomplete, and stop — do not attempt to delete partial output.

#### File contents

**`AppHost/AppHost.cs`**
```
#:sdk Aspire.AppHost.Sdk@<AspireVersion>

var builder = DistributedApplication.CreateBuilder(args);

builder.Build().Run();
```

**`.aspire/settings.json`**
```json
{
  "appHostPath": "../AppHost/AppHost.cs"
}
```

**`global.json`**
```json
{
  "sdk": {
    "version": "<DotNetSdkVersion>",
    "rollForward": "latestFeature"
  }
}
```

**`<SolutionName>.slnx`**
```xml
<Solution>
</Solution>
```

**`.editorconfig`**
```
root = true

[*]
charset = utf-8
end_of_line = crlf
insert_final_newline = true
indent_style = space
indent_size = 4
trim_trailing_whitespace = true

[*.cs]
dotnet_sort_system_directives_first = true
csharp_style_var_for_built_in_types = true:suggestion
csharp_style_var_when_type_is_apparent = true:suggestion
csharp_style_var_elsewhere = false:suggestion
```

**`aspire-run.ps1`**

Substitute `<SolutionName>` literally in the comment header below:

```powershell
# Launch <SolutionName> Aspire dashboard (Windows only)
# Usage: .\aspire-run.ps1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# 1. Ensure Docker Desktop is running
if (-not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
    Write-Host "Starting Docker Desktop..." -ForegroundColor Yellow
    Start-Process 'C:\Program Files\Docker\Docker\Docker Desktop.exe'

    $timeout = 60
    $elapsed = 0
    Write-Host "Waiting for Docker daemon..." -ForegroundColor Yellow
    while ($elapsed -lt $timeout) {
        & docker info 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Docker is ready." -ForegroundColor Green
            break
        }
        Start-Sleep -Seconds 5
        $elapsed += 5
    }
    if ($elapsed -ge $timeout) {
        Write-Error "Docker did not become ready within $timeout seconds. Aborting."
        exit 1
    }
} else {
    Write-Host "Docker Desktop is already running." -ForegroundColor Green
}

# 2. Launch Aspire, watch output for the dashboard login URL, then open browser
Write-Host "Starting Aspire orchestration host..." -ForegroundColor Cyan
Set-Location $PSScriptRoot

$urlLaunched = $false
$partialUrl = $null
& aspire run .\AppHost\AppHost.cs 2>&1 | ForEach-Object {
    Write-Host $_
    if (-not $urlLaunched) {
        if ($null -ne $partialUrl) {
            $trimmed = $_.Trim()
            $dashboardUrl = if ($trimmed -match '^[\w\-+=]+$') { $partialUrl + $trimmed } else { $partialUrl }
            $partialUrl = $null
            Write-Host "Opening Aspire dashboard: $dashboardUrl" -ForegroundColor Green
            Start-Process $dashboardUrl
            $urlLaunched = $true
        } elseif ($_ -match '(https?://[\w.:\-]+/login\?t=[\w\-+=]+)') {
            $partialUrl = $Matches[1]
        }
    }
}
```

### 7. Print summary

```
Solution:      <SolutionName>
Location:      <full path to solution root>
Aspire SDK:    <AspireVersion>
.NET SDK:      <DotNetSdkVersion>

Files created:
  AppHost/AppHost.cs
  AppHost/.gitkeep  (via src/, tests/, docs/)
  .aspire/settings.json
  .editorconfig
  global.json
  <SolutionName>.slnx
  aspire-run.ps1

Prerequisites:
  dotnet workload list        ← verify 'aspire' is installed
  docker info                 ← verify Docker daemon is reachable

Next steps:
  cd <SolutionName>
  .\aspire-run.ps1
```

## Deploying this skill

This skill is invoked as `/nh:new-aspire-solution` because it lives under the `nh` namespace directory:

```
~/.claude/commands/nh/new-aspire-solution.md
```

To version-control it, track `~/.claude/commands/nh/` in a git repository. No Claude Code restart is required after moving or editing the file.

## Test cases

| Scenario | Expected result |
|---|---|
| Happy path | All 9 files created, summary printed |
| Invalid solution name | Re-asked with error note, not stopped |
| NuGet fetch fails | Falls back to "Other" only for Aspire version |
| `dotnet --list-sdks` fails | Falls back to hard-coded SDK options |
| "Other" Aspire version — exists on NuGet | Accepted, used in scaffold |
| "Other" Aspire version — not on NuGet | Error shown, re-asked |
| "Other" for both versions | Single follow-up AskUserQuestion with two questions |
| Solution directory already exists | Stops cleanly with message |
| Write fails mid-scaffold | Lists created files, stops, does not delete |
| Fewer than 3 stable Aspire versions >= 9 | Uses however many exist |
