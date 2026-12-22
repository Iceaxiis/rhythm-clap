if ($dir -eq "scripts/") {
    Set-Location "../"
}
$processName = "AGame"
$process = Get-Process -Name $processName -ErrorAction SilentlyContinue

if ($process) {
    Write-Host "$processName is running."
    $process | ForEach-Object {
        $_.CloseMainWindow() | Out-Null
    }
    $process | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
    $process = Get-Process -Name $processName -ErrorAction SilentlyContinue

    if ($process) {
        Write-Host "Process didn't close gracefully. Forcing termination..."
        $process | Stop-Process -Force
    }
}

while (Get-Process -Name $processName -ErrorAction SilentlyContinue) {
    Start-Sleep -Milliseconds 500
}

$formattedArgs = $args | ForEach-Object { "-$_" }

$file = "source/backend/Game.hx"
$content = Get-Content $file -Raw

if (Test-Path "export/windows/") {
    Remove-Item "export/windows/" -Recurse -Force
}
$content = [regex]::Replace(
    $content,
    'BUILD:Int = (\d+)',
    {
        param($match)
        "BUILD:Int = $([int]$match.Groups[1].Value + 1)"
    }
)

Set-Content $file $content -NoNewline

lime test windows -verbose -debug $formattedArgs