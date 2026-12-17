param([string]$Repo,[ValidateSet('FIXED','REDESIGN')][string]$Mode)
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath $Repo).Path
$outputs=Join-Path $root 'outputs'
$audit=Join-Path $outputs 'validation'
$prefix=Join-Path $audit $Mode.ToLowerInvariant()
if(Test-Path -LiteralPath "$prefix-resource.json"){throw 'Attempt already recorded'}
New-Item -ItemType Directory -Path $audit -Force | Out-Null
$repoMatlab=$root.Replace("'","''")
$command="cd('$repoMatlab'); addpath(fullfile(pwd,'tools')); phase3_driver('$Mode');"
$matlab=(Get-Command matlab -ErrorAction Stop).Source
$watch=[Diagnostics.Stopwatch]::StartNew()
$job=Start-Process -FilePath $matlab -WorkingDirectory $root -ArgumentList ('-wait -batch "'+$command+'"') -WindowStyle Hidden -PassThru -RedirectStandardOutput "$prefix-stdout.log" -RedirectStandardError "$prefix-stderr.log"
$stopReason=''
$peakPrivate=0L
$peakDisk=0L
$runDir=Join-Path $outputs $(if($Mode -eq 'FIXED'){'p3m2'}else{'p3m3'})
$known=[System.Collections.Generic.HashSet[int]]::new()
[void]$known.Add($job.Id)
do {
    $rows=Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId
    do {
        $added=$false
        foreach($row in $rows){if($known.Contains([int]$row.ParentProcessId) -and $known.Add([int]$row.ProcessId)){$added=$true}}
    } while($added)
    $private=0L
    foreach($idValue in $known){
        $child=Get-Process -Id $idValue -ErrorAction SilentlyContinue
        if($null -ne $child){$private+=$child.PrivateMemorySize64}
    }
    $disk=0L
    if(Test-Path -LiteralPath $runDir){$disk+=(Get-ChildItem -LiteralPath $runDir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum}
    $disk+=(Get-ChildItem -LiteralPath "$prefix-stdout.log","$prefix-stderr.log" -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $peakPrivate=[Math]::Max($private,$peakPrivate)
    $peakDisk=[Math]::Max($disk,$peakDisk)
    if($private -gt 4GB){$stopReason='private_memory_limit'}
    elseif($disk -gt 256MB){$stopReason='generated_file_limit'}
    elseif($watch.Elapsed.TotalSeconds -gt 180){$stopReason='wall_time_limit'}
    $job.Refresh()
    if($stopReason){
        foreach($idValue in $known){Stop-Process -Id $idValue -Force -ErrorAction SilentlyContinue}
        break
    }
    if(!$job.HasExited){Start-Sleep -Seconds 1}
} while(!$job.HasExited)
$job.WaitForExit()
$summary=[ordered]@{
    mode=$Mode
    exitCode=$job.ExitCode
    stopReason=$stopReason
    elapsedSeconds=$watch.Elapsed.TotalSeconds
    sampledPeakPrivateBytes=$peakPrivate
    sampledPeakGeneratedBytes=$peakDisk
    wallLimitSeconds=180
    privateLimitBytes=4GB
    generatedLimitBytes=256MB
}
$summary | ConvertTo-Json | Set-Content -LiteralPath "$prefix-resource.json" -Encoding utf8
$summary | ConvertTo-Json
Get-Content -LiteralPath "$prefix-stdout.log" -Tail 20
Get-Content -LiteralPath "$prefix-stderr.log" -Tail 20
if($stopReason -or $job.ExitCode -ne 0){exit 1}
