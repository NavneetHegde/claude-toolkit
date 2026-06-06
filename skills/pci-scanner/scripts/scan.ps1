param (
    [string]$Path = ".",
    [string[]]$Keywords = @("cardNumber", "cvv", "expiry")
)

$files = Get-ChildItem -Path $Path -Recurse -Filter "*.cs"

foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    foreach ($keyword in $Keywords) {
        if ($content -match [regex]::Escape($keyword)) {
            Write-Host "[!] Found '$keyword' in $($file.FullName)" -ForegroundColor Yellow
        }
    }
}