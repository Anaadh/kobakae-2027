param(
    [Parameter(Mandatory = $true)][string]$Email,   # must be an email verified on your GitHub account
    [string]$Name = "kobakae",
    [int]$CommitsPerDay = 30,                         # high count keeps letters darkest green
    [int]$StartCol = 9,                               # week column where text starts (0-52)
    [switch]$PreviewOnly
)

# 7-row lowercase font, 4 columns wide. Rows = Sun..Sat.
$font = @{
    'k' = @('#...', '#...', '#..#', '#.#.', '##..', '#.#.', '#..#')
    'o' = @('....', '....', '.##.', '#..#', '#..#', '#..#', '.##.')
    'b' = @('#...', '#...', '###.', '#..#', '#..#', '#..#', '###.')
    'a' = @('....', '....', '.##.', '...#', '.###', '#..#', '.###')
    'e' = @('....', '....', '.##.', '#..#', '####', '#...', '.###')
}
$text = 'kobakae'

# Build 7 x 53 grid
$grid = @()
for ($r = 0; $r -lt 7; $r++) { $grid += , (New-Object char[] 53) }
for ($r = 0; $r -lt 7; $r++) { for ($c = 0; $c -lt 53; $c++) { $grid[$r][$c] = '.' } }
$col = $StartCol
foreach ($ch in $text.ToCharArray()) {
    $g = $font[[string]$ch]
    for ($r = 0; $r -lt 7; $r++) {
        for ($x = 0; $x -lt 4; $x++) { if ($g[$r][$x] -eq '#') { $grid[$r][$col + $x] = '#' } }
    }
    $col += 5
}

Write-Host "Preview (2027 contribution graph, rows Sun..Sat):"
for ($r = 0; $r -lt 7; $r++) { Write-Host (-join $grid[$r]) }
if ($PreviewOnly) { return }

# Column 0 starts on Sunday 2026-12-27 (week containing Jan 1, 2027)
$origin = [datetime]'2026-12-27'
if (-not (Test-Path .git)) { git init -b main | Out-Null }
git config user.email $Email
git config user.name $Name

$total = 0
for ($c = 0; $c -lt 53; $c++) {
    for ($r = 0; $r -lt 7; $r++) {
        if ($grid[$r][$c] -ne '#') { continue }
        $day = $origin.AddDays($c * 7 + $r)
        if ($day.Year -ne 2027) { continue }
        for ($i = 0; $i -lt $CommitsPerDay; $i++) {
            $stamp = $day.AddHours(12).AddMinutes($i).ToString("yyyy-MM-ddTHH:mm:ss") + "+00:00"
            Add-Content -Path art.txt -Value "$stamp"
            git add art.txt
            $env:GIT_AUTHOR_DATE = $stamp
            $env:GIT_COMMITTER_DATE = $stamp
            git commit -q -m "art $stamp"
            $total++
        }
    }
}
Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE
Write-Host "Done: $total commits."
