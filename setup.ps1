$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
Write-Host '===== AQUASWEEP AUTOMATIC SETUP =====' -ForegroundColor Cyan
if (-not [Environment]::Is64BitOperatingSystem) {throw 'Requires 64-bit Windows 10/11.'}
function Find-Python {
  $possibilities=@()
  $cmd=Get-Command py -ErrorAction SilentlyContinue
  if($cmd) {try {$p=& py -3.11 -c 'import sys;print(sys.executable)' 2>$null; if($LASTEXITCODE -eq 0 -and $p) {$possibilities+=($p | Select-Object -First 1)}}catch{}}
  foreach($c in @('python','python3')) {
    $cmd=Get-Command $c -ErrorAction SilentlyContinue
    if($cmd){try {$v=& $c -c 'import sys;print(sys.executable)' 2>$null;if($LASTEXITCODE -eq 0 -and $v){$possibilities+=($v | Select-Object -First 1)}}catch{}}
  }
  $possibilities+=@("$env:LOCALAPPDATA\Programs\Python\Python311\python.exe","$env:ProgramFiles\Python311\python.exe")
  foreach($p in $possibilities){if($p -and (Test-Path $p)){try {$ok=& $p -c 'import sys;print(int(sys.version_info[:2] >= (3,10) and sys.version_info[:2] <= (3,12)))' 2>$null;if($ok -eq '1'){return $p}}catch{}}}
  return $null
}
$py=Find-Python
if(-not $py){
  Write-Host 'Compatible Python missing. Trying Windows Package Manager...' -ForegroundColor Yellow
  if(Get-Command winget -ErrorAction SilentlyContinue){
    & winget install --id Python.Python.3.11 -e --source winget --accept-package-agreements --accept-source-agreements --silent
    if($LASTEXITCODE -ne 0){Write-Host 'winget install did not succeed; trying official installer.' -ForegroundColor Yellow}
  }
  $py=Find-Python
}
if(-not $py){
  Write-Host 'Downloading official Python 3.11.9 installer (Windows x64)...' -ForegroundColor Yellow
  $url='https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe'
  $installer=Join-Path $env:TEMP 'aquasweep-python-3.11.9-amd64.exe'
  Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing
  $sig=Get-AuthenticodeSignature $installer
  if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Python Software Foundation') {throw 'Official Python installer signature check failed.'}
  $p=Start-Process -FilePath $installer -ArgumentList '/quiet InstallAllUsers=0 Include_pip=1 Include_test=0 PrependPath=1' -Wait -PassThru
  if($p.ExitCode -ne 0){throw "Python installer exited with code $($p.ExitCode)"}
  $py=Find-Python
}
if(-not $py){throw 'Python could not be detected after installation. Please reopen and retry.'}
Write-Host "Python: $py" -ForegroundColor Green
if(-not (Test-Path '.venv\Scripts\python.exe')){& $py -m venv .venv; if($LASTEXITCODE -ne 0){throw 'Virtual environment creation failed'}}
$venv=Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
& $venv -m pip install --disable-pip-version-check -r requirements.txt
if($LASTEXITCODE -ne 0){throw 'Base dependency installation failed. Internet connection required.'}
Write-Host 'Base dependencies installed successfully.' -ForegroundColor Green
# AI install is attempted automatically; dashboard remains usable if hardware/network cannot support it.
Write-Host 'Installing optional object recognition engine (large download)...' -ForegroundColor Cyan
& $venv -m pip install --disable-pip-version-check -r requirements-ai.txt
if($LASTEXITCODE -eq 0){
  & $venv -c "from ultralytics import YOLO; YOLO('yolov8n.pt')"
  if($LASTEXITCODE -ne 0){Write-Host 'AI weights could not download. Try INSTALL_AI.bat later.' -ForegroundColor Yellow}
}else{Write-Host 'AI install unsuccessful. Dashboard and cinematic simulation still work; rerun INSTALL_AI.bat later.' -ForegroundColor Yellow}
& $venv -c 'import flask,cv2,numpy;print("Core module verification: PASS")'
if($LASTEXITCODE -ne 0){throw 'Dependency verification failed'}
Write-Host 'Launching dashboard...' -ForegroundColor Green
& "$PSScriptRoot\RUN_DASHBOARD.bat"
