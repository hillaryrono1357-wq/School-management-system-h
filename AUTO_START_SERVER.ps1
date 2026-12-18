$ErrorActionPreference = 'Stop'
try {
    $node = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'autostart-node.txt') -Raw).Trim()
    if (-not (Test-Path -LiteralPath $node)) { throw 'Configured Node.js executable was not found.' }
    $server = Join-Path $PSScriptRoot 'server.js'
    $arguments = '"' + $server + '"'
    $process = Start-Process -FilePath $node -ArgumentList $arguments -WorkingDirectory $PSScriptRoot -RedirectStandardOutput (Join-Path $PSScriptRoot 'autostart.out.log') -RedirectStandardError (Join-Path $PSScriptRoot 'autostart.err.log') -PassThru -WindowStyle Hidden
    Set-Content -LiteralPath (Join-Path $PSScriptRoot 'server.pid') -Value $process.Id
    $process.WaitForExit()
    # A school server should remain running; retry any unexpected exit.
    exit 1
} catch {
    Add-Content -LiteralPath (Join-Path $PSScriptRoot 'autostart.err.log') -Value $_.Exception.Message
    exit 1
}
