# Runs the site locally (next dev) on port 1337 and opens it in the browser.
# Usage: .\DEPLOY.ps1 to start, .\DEPLOY.ps1 -k to stop. Publishing to GitHub Pages: npm run deploy.
param([Alias("k")][switch]$Stop)
$ErrorActionPreference = "Stop"

$port = 1337
$address = "http://127.0.0.1:$port"

# Every local site uses port 1337: only one runs at a time
$listener = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
$serverProcess = if ($listener) { Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)" }
# The server belongs to this site if it or one of its parents has the site path on its command line
function Test-ThisSiteProcess($process) {
    for ($level = 0; $process -and $level -lt 5; $level++) {
        if ($process.CommandLine -like "*$PSScriptRoot*") { return $true }
        $process = Get-CimInstance Win32_Process -Filter "ProcessId=$($process.ParentProcessId)"
    }
    return $false
}
$isThisSite = Test-ThisSiteProcess $serverProcess
if ($Stop) {
    if ($isThisSite) { & taskkill /PID $serverProcess.ProcessId /T /F | Out-Null }
    Write-Host "Site stopped."
    return
}
if ($serverProcess -and -not $isThisSite) { throw "Port $port is used by another local site: stop it first with its DEPLOY.ps1 -k." }
if (-not $serverProcess) {
    Start-Process "npm.cmd" -ArgumentList "--prefix", "`"$PSScriptRoot`"", "run", "dev", "--", "-p", "$port" -WindowStyle Hidden
    # next dev takes a few seconds before it answers
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) { break }
        Start-Sleep -Milliseconds 500
    }
}
Start-Process $address
Write-Host "Site started: $address"
