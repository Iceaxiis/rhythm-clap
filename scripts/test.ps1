if ($dir -eq "scripts/") {
    Set-Location "../"
}
$formattedArgs = $args | ForEach-Object { "-$_" }

$file = "source/backend/Game.hx"
$content = Get-Content $file -Raw

$content = [regex]::Replace(
    $content,
    'BUILD:Int = (\d+)',
    {
        param($match)
        "BUILD:Int = $([int]$match.Groups[1].Value + 1)"
    }
)

Set-Content $file $content -NoNewline

lime test hashlink -verbose -debug $formattedArgs