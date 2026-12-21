# Builds the GMProfiler demo with Igor and runs its autotest (GMPROFILER_AUTOTEST=1). Must run in the desktop session
# (see pf_task.ps1). Usage: pf_run.ps1 -Root <repo folder> -Work <scratch folder> [-Tracy <folder with tracy-capture.exe>]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = 'C:\gmprofiler_build\work', [string]$Tracy = '')
$ErrorActionPreference = 'Continue'
$proj = "$Root\source\GMProfiler_gml\GMProfiler.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
# a stale Igor cache runs old GML: always start clean
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\game.zip" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $Work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
if (Select-String -Path "$out\igor.log" -Pattern '^Error :|Final Compile\.\.\.Error' -Quiet) { 'GML ERRORS'; Select-String -Path "$out\igor.log" -Pattern 'Error :' | ForEach-Object { $_.Line }; exit 1 }
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMProfiler'
Get-ChildItem $save -Filter 'gmprofiler_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -Confirm:$false
$env:GMPROFILER_AUTOTEST = '1'
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if ($Tracy) {
    # Tracy's own program looks at the game while it plays (after its self-test)
    $t0 = Get-Date; $open = 0
    while (-not $p.HasExited -and $open -lt 5 -and ((Get-Date) - $t0).TotalSeconds -lt 300) {
        # the self-test opens the port too, but never for long
        if (Get-NetTCPConnection -OwningProcess $p.Id -State Listen -LocalPort 8086 -ErrorAction SilentlyContinue) { $open++ } else { $open = 0 }
        Start-Sleep -Milliseconds 300
    }
    # on what address the game listens
    Get-NetTCPConnection -OwningProcess $p.Id -State Listen -ErrorAction SilentlyContinue | ForEach-Object { "listens on $($_.LocalAddress):$($_.LocalPort)" }
    $c = Start-Process -FilePath "$Tracy\tracy-capture.exe" -ArgumentList "-o `"$out\game.tracy`" -f -a 127.0.0.1 -p 8086 -s 6" -PassThru -WindowStyle Hidden -RedirectStandardOutput "$out\capture_log.txt"
    if (-not $c.WaitForExit(45000)) { $c.Kill(); 'tracy-capture: nothing came' }
    if (Test-Path "$out\game.tracy") {
        & "$Tracy\tracy-csvexport.exe" "$out\game.tracy" | Out-File -Encoding utf8 "$out\game_zones.csv"
        & "$Tracy\tracy-csvexport.exe" -m "$out\game.tracy" | Out-File -Encoding utf8 "$out\game_messages.csv"
        & "$Tracy\tracy-csvexport.exe" -u -p "$out\game.tracy" | Out-File -Encoding utf8 "$out\game_plots.csv"
        $zones = Get-Content "$out\game_zones.csv"; $plots = Get-Content "$out\game_plots.csv"; $good = $true
        foreach ($z in 'Step events', 'Draw events', 'GUI events', 'Between frames', 'GMProfiler overlay', 'Swarm', 'Move', 'Draw dots', 'Slow on purpose') { if (-not ($zones -like "$z,*")) { "zone missing: $z"; $good = $false } }
        if (-not ($zones -like 'find (DemoSwarmPage),scr_pf_pages,*')) { 'zone missing: the function find'; $good = $false }
        foreach ($n in 'fps', 'instances', 'memory', 'dots') { if (-not ($plots -like "$n*")) { "plot missing: $n"; $good = $false } }
        if (-not (Select-String -Path "$out\game_messages.csv" -Pattern 'Hello from GameMaker' -Quiet)) { 'message missing'; $good = $false }
        "zones: $($zones.Count - 1) kinds"; $zones | Select-Object -First 20
        if ($good) { 'CAPTURE=PASS' } else { 'CAPTURE=FAIL' }
    } else { 'CAPTURE=FAIL nothing came' }
}
if (-not $p.WaitForExit(600000)) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'gmprofiler_autotest_*' -File -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\gmprofiler_autotest_log.txt") { Get-Content "$out\gmprofiler_autotest_log.txt" } else { 'NO gmprofiler_autotest_log.txt' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|not found|failed to load' | ForEach-Object { $_.Line } | Select-Object -First 30
