$ErrorActionPreference = 'Stop'
$repoPath = 'C:\workspace\vlsi-github-upload'
$repoUrl = 'https://github.com/ldphong0105/VLSI.git'
$gitCommand = Get-Command git -ErrorAction SilentlyContinue
if ($gitCommand) {
    $gitExe = $gitCommand.Source
} else {
    $gitExe = Join-Path $env:USERPROFILE '.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe'
}
if (!(Test-Path -LiteralPath $gitExe)) { throw 'Git was not found. Install Git for Windows and run this script again.' }
if (!(Test-Path -LiteralPath (Join-Path $repoPath '.git'))) { throw 'Prepared VLSI repository was not found.' }
$remote = & $gitExe -C $repoPath remote get-url origin
if ($LASTEXITCODE -ne 0 -or $remote.Trim() -ne $repoUrl) { throw 'Unexpected repository remote; push was stopped.' }
$dirty = & $gitExe -C $repoPath status --porcelain
if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Prepared files have changed. Review and commit them before pushing.' }
# Git Credential Manager may open a browser to sign in. Do not paste any token into chat.
& $gitExe -C $repoPath push -u origin main
if ($LASTEXITCODE -ne 0) { throw 'Git push did not complete. See the Git error above.' }
Write-Host 'Uploaded successfully: https://github.com/ldphong0105/VLSI'
