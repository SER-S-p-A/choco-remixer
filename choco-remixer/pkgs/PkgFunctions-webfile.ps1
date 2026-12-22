# Modified by SER S.p.A. See UPSTREAM.md, section Differences.


Function Convert-adobereader ([PackageInternalizeInfo]$obj) {
    $secondDir = (Join-Path $obj.toolsDir 'tools')
    If (Test-Path $secondDir) {
        Get-ChildItem -Path $secondDir | Move-Item -Destination $obj.toolsDir
        Remove-Item $secondDir -ea 0 -Force
    }

    $MUIurlFull = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUIurl =').tostring()
    $MUImspURLFull = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUImspURL =').tostring()
    $MUIurl64Full = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUIurl64 =').tostring()
    $MUImspURL64Full = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUImspURL64 =').tostring()

    $MUIurl = ($MUIurlFull -split "'" | Select-String -Pattern "http").tostring()
    $MUImspURL = ($MUImspURLFull -split "'" | Select-String -Pattern "http").tostring()
    $MUIurl64 = ($MUIurl64Full -split "'" | Select-String -Pattern "http").tostring()
    $MUImspURL64 = ($MUImspURL64Full -split "'" | Select-String -Pattern "http").tostring()

    $filenameMUI = ($MUIurl -split "/" | Select-Object -Last 1).tostring()
    $filenameMSP = ($MUImspURL -split "/" | Select-Object -Last 1).tostring()
    $filenameMUI64 = ($MUIurl64 -split "/" | Select-Object -Last 1).tostring()
    $filenameMSP64 = ($MUImspURL64 -split "/" | Select-Object -Last 1).tostring()

    $muiPath = '    $MUIexePath = (Join-Path $toolsDir "' + $filenameMUI + '")'
    $mspPath = '    $mspPath    = (Join-Path $toolsDir "' + $filenameMSP + '")'
    $muiPath64 = '    $MUIexePath = (Join-Path $toolsDir "' + $filenameMUI64 + '")'
    $mspPath64 = '    $mspPath    = (Join-Path $toolsDir "' + $filenameMSP64 + '")'


    $obj.installScriptMod = 'if ((Get-OSArchitectureWidth -compare 32) -or ($env:chocolateyForceX86 -eq $true)) {' + "`n" + $muiPath + "`n" + $mspPath + "`n" + '} else {' + "`n" + $muiPath64 + "`n" + $mspPath64 + "`n}`n" + $obj.InstallScriptMod
    $obj.installScriptMod = '$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"' + "`n" + $obj.InstallScriptMod
    $obj.installScriptMod = $obj.installScriptMod -replace '\$DownloadArgs' , '<# $DownloadArgs'
    $obj.installScriptMod = $obj.installScriptMod -replace '@DownloadArgs' , '$& #>'
    $string = 'Remove-Item -Force -EA 0 -Path $toolsDir\*.msp' + "`n" + '         Remove-Item -Force -EA 0 -Path $toolsDir\*.exe' + "`n" + "         $&"
    $obj.installScriptMod = $obj.installScriptMod -replace 'return', $string
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.exe'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.msp'


    $muiChecksum = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUIchecksum ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    $mspChecksum = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUImspChecksum ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    $muiChecksum64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUIchecksum64 ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    $mspChecksum64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$MUImspChecksum64 ').tostring() -split "'" | Select-Object -Last 1 -Skip 1

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $MUIurl -filename $filenameMUI -folder $obj.toolsDir -checksum $muiChecksum -checksumTypeType 'sha256'
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $MUImspURL -filename $filenameMSP -folder $obj.toolsDir -checksum $mspChecksum -checksumTypeType 'sha256'
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $MUIurl64 -filename $filenameMUI64 -folder $obj.toolsDir -checksum $muiChecksum64 -checksumTypeType 'sha256'
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $MUImspURL64 -filename $filenameMSP64 -folder $obj.toolsDir -checksum $mspChecksum64 -checksumTypeType 'sha256'
}



Function Convert-spotify ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '  url  ').tostring()
    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").ToString()
    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()
    $filePath32 = 'file          = (Join-Path $toolsDir "' + $filename32 + '")'

    $obj.installScriptMod = '$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"' + "`n" + $obj.InstallScriptMod

    $obj.installScriptMod = $obj.installScriptMod -replace '\$arguments\[''file''\] *=' , "# $&"
    $obj.installScriptMod = $obj.installScriptMod -replace '  file *=' , "#$&"
    $obj.installScriptMod = $obj.installScriptMod -replace " = @{" , "$&`n  $filePath32"
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.exe'

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '  Checksum  ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha512' -checksum $checksum32
}



Function Convert-resharper-platform ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$Url =').tostring()

    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").tostring()

    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()

    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , '#Get-ChocolateyWebFile'

    $unzipCall = 'Get-ChocolateyUnzip -FileFullPath (Join-Path $packagePath "' + $filename32 + '") -Destination $packagePath'
    $obj.installScriptMod = $obj.installScriptMod -replace 'Install-ChocolateyZipPackage @packageArgs' , ('#Install-ChocolateyZipPackage @packageArgs' + "`n" + $unzipCall)

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$checksum ').tostring() -split "'" | Select-Object -Last 1 -Skip 1

    $downloadDir = Split-Path $obj.toolsDir

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $downloadDir -checksumTypeType 'sha256' -checksum $checksum32
}



Function Convert-msiafterburner ([PackageInternalizeInfo]$obj) {
    $url32 = 'http://download.msi.com/uti_exe/vga/MSIAfterburnerSetup.zip?__token__=' + $(Invoke-RestMethod https://www.msi.com/api/v1/get_token?date=$(Get-Date -Format "yyyyMMdd"))
    $filename32 = 'afterburner.zip'

    $obj.installScriptMod = $obj.installScriptMod -replace "Get-ChocolateyWebFile" , "#Get-ChocolateyWebFile"
    $obj.installScriptMod = '$ErrorActionPreference = ''Stop''' + "`n" + $obj.InstallScriptMod
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.zip'

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$checksum ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
}


Function Convert-sql-server-express ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$Url64\s+=').tostring()
    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").tostring()
    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()
    $filePath32 = '$fileFullPath = (Join-Path $toolsDir "' + $filename32 + '")'

    $obj.installScriptMod = $obj.installScriptMod -replace "Start-Process" , "$filePath32`n$&"
    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , '#Get-ChocolateyWebFile'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.exe'
    $obj.installScriptMod = '$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"' + "`n" + $obj.InstallScriptMod

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$checksum\s+=').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
    #Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir
}

Function Convert-azurepowershell ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$url ').tostring()
    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").ToString()
    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()
    $filePath32 = 'file          = (Join-Path $toolsDir "' + $filename32 + '")'

    $obj.installScriptMod = '$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"' + "`n" + $obj.InstallScriptMod

    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , "# $&"
    $obj.installScriptMod = $obj.installScriptMod -replace '  file *=' , "#$&"
    $obj.installScriptMod = $obj.installScriptMod -replace "instArguments = @{" , "$&`n  $filePath32"
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'Remove-Item -Force -EA 0 -Path $toolsDir\*.msi'

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '^\$Checksum ').tostring() -split "'" | Select-Object -Last 1 -Skip 1
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
}

Function Convert-jq ([PackageInternalizeInfo]$obj) {
    #The current script builds the urls from variables, for example
    #$url = "$releaseBaseUrl/jq-windows-i386.exe", so read the resolved values
    #straight out of the top level assignments instead of matching lines
    $scriptValues = Get-ScriptAssignedValue -Script $obj.installScriptOrig -Name 'url', 'url64', 'checksum', 'checksum64'
    $url32 = [string]$scriptValues['url']
    $url64 = [string]$scriptValues['url64']
    $checksum32 = [string]$scriptValues['checksum']
    $checksum64 = [string]$scriptValues['checksum64']

    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()
    $filename64 = ($url64 -split "/" | Select-Object -Last 1).tostring()
    Assert-SafeFileName -FileName $filename32
    Assert-SafeFileName -FileName $filename64
    $filepath32 = '(Join-Path $toolsDir "' + $filename32 + '")'
    $filepath64 = '(Join-Path $toolsDir "' + $filename64 + '")'

    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , "# $&"
    $obj.installScriptMod = $obj.installScriptMod + "`n" + 'if ((Get-ProcessorBits 64) -or $env:chocolateyForceX86) {'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '    Move-Item -Path ' + $filepath64 + ' -Destination $fileFullPath'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '    Remove-Item -Force -EA 0 -Path ' + $filepath32
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '} else {'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '    Move-Item -Path ' + $filepath32 + ' -Destination $fileFullPath'
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '    Remove-Item -Force -EA 0 -Path ' + $filepath64
    $obj.installScriptMod = $obj.installScriptMod + "`n" + '}'

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url64 -filename $filename64 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum64
}

Function Convert-microsoft-vclibs-140-00 ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\sUrl\s+=' | Select-Object -First 1).tostring()
    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").tostring()
    $filename32 = ($url32 -split "/" | Select-Object -Last 1).tostring()

    $fullurl64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\sUrl\s+=' | Select-Object -Last 1).tostring()
    $url64 = ($fullurl64 -split "'" | Select-String -Pattern "http").tostring()
    $filename64 = ($url64 -split "/" | Select-Object -Last 1).tostring()


    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , '#Get-ChocolateyWebFile'

    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\schecksum\s+=' | Select-Object -First 1).tostring() -split "'" | Select-Object -Last 1 -Skip 1
    $checksum64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\schecksum\s+=' | Select-Object -Last 1).tostring() -split "'" | Select-Object -Last 1 -Skip 1

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url64 -filename $filename64 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum64
}

Function Convert-bonjour ([PackageInternalizeInfo]$obj) {
    $fullurl32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$url\s+=' | Select-Object -First 1).tostring()
    $url32 = ($fullurl32 -split "'" | Select-String -Pattern "http").tostring()
    $filename32 = "win32.zip"
    $filePath32 = '$file       = (Join-Path $toolsDir "' + $filename32 + '")'

    $fullurl64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$url64\s+=' | Select-Object -First 1).tostring()
    $url64 = ($fullurl64 -split "'" | Select-String -Pattern "http").tostring()
    $filename64 = "win64.zip"
    $filePath64 = '$file64     = (Join-Path $toolsDir "' + $filename64 + '")'

    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyWebFile' , '#Get-ChocolateyWebFile'
    $obj.installScriptMod = $obj.installScriptMod -replace 'Get-ChocolateyUnzip' , ($filepath32 + "`n" + $filepath64 + "`n" + 'Get-ChocolateyUnzip -FileFullPath $file -FileFullPath64 $file64 -destination $toolsDir' + "`n" + '#Get-ChocolateyUnzip')


    $checksum32 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$checksum\s+=' | Select-Object -First 1).tostring() -split "'" | Select-Object -Last 1 -Skip 1
    $checksum64 = ($obj.installScriptOrig -split "`n" | Select-String -Pattern '\$checksum64\s+=' | Select-Object -Last 1).tostring() -split "'" | Select-Object -Last 1 -Skip 1

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url32 -filename $filename32 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum32
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url64 -filename $filename64 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum64
}

Function Get-WebFileCall ([string]$Script) {
    #Returns the one Get-ChocolateyWebFile call of a script, found by parsing and never by running it.
    #The call may span several lines joined by backticks, so its whole extent is what a recipe replaces.
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseInput($Script, [ref]$tokens, [ref]$errors)
    $calls = @($ast.FindAll({
                param($node)
                $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'Get-ChocolateyWebFile'
            }, $true))
    if ($calls.Count -ne 1) {
        Throw "Expected one Get-ChocolateyWebFile call in the install script, found $($calls.Count)"
    }
    return $calls[0]
}

Function Get-WebFileCallArgument ([System.Management.Automation.Language.CommandAst]$Call, [string]$Script, [string]$Parameter) {
    #Returns the value given to one parameter of the call: a literal string, or a top-level variable of the script.
    $elements = $Call.CommandElements
    for ($i = 1; $i -lt $elements.Count - 1; $i++) {
        if ($elements[$i] -is [System.Management.Automation.Language.CommandParameterAst] -and $elements[$i].ParameterName -eq $Parameter) {
            $value = $elements[$i + 1]
            if ($value -is [System.Management.Automation.Language.StringConstantExpressionAst]) {
                return $value.Value
            }
            if ($value -is [System.Management.Automation.Language.VariableExpressionAst]) {
                $name = $value.VariablePath.UserPath
                return [string](Get-ScriptAssignedValue -Script $Script -Name $name)[$name]
            }
            Throw "The -$Parameter argument of Get-ChocolateyWebFile is neither a literal nor a variable"
        }
    }
    Throw "Get-ChocolateyWebFile has no -$Parameter argument"
}

Function Convert-claude-code ([PackageInternalizeInfo]$obj) {
    #The script saves claude.exe into the tools folder with one Get-ChocolateyWebFile call; the package
    #carries the file instead, so the call goes and the rest of the script, which uses $exePath, stays.
    $call = Get-WebFileCall -Script $obj.installScriptMod
    $url = Get-WebFileCallArgument -Call $call -Script $obj.installScriptMod -Parameter 'Url'
    $checksum = Get-WebFileCallArgument -Call $call -Script $obj.installScriptMod -Parameter 'Checksum'

    $filename = ($url -split "/" | Select-Object -Last 1).tostring()
    Assert-SafeFileName -FileName $filename
    if ($filename -ne 'claude.exe') {
        Throw "The claude-code recipe expects the download to be claude.exe, found '$filename'"
    }

    $obj.installScriptMod = $obj.installScriptMod.Replace($call.Extent.Text, '# The package carries claude.exe in the tools folder.')

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $url -filename $filename -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $checksum
}

Function Get-CodexHostFile ([string]$Url, [string]$Version) {
    #Codex runs every command through codex-code-mode-host.exe beside codex.exe. The community script leaves
    #it out and so has no checksum for it; the data of the same GitHub release gives its SHA256.
    if ($Url -cnotmatch '^(?<folder>https://github\.com/openai/codex/releases/download/(?<tag>[A-Za-z0-9._-]+)/)codex-(?<build>[A-Za-z0-9._-]+\.exe)$') {
        Throw "The codex recipe expects a codex exe of an openai/codex release, found '$Url'"
    }
    $tag = $Matches['tag']
    $filename = 'codex-code-mode-host-' + $Matches['build']
    $hostUrl = $Matches['folder'] + $filename
    Assert-SafeFileName -FileName $filename

    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/openai/codex/releases/tags/$tag" -UseBasicParsing
    $assets = @($release.assets | Where-Object { $_.name -ceq $filename -and $_.browser_download_url -ceq $hostUrl })
    if ($assets.Count -ne 1 -or $assets[0].digest -notmatch '^sha256:(?<sha256>[0-9a-fA-F]{64})$') {
        Throw "codex ${Version}: the release data of $tag names no single SHA256 for $filename, the program that runs Codex's commands"
    }
    [pscustomobject]@{ Url = $hostUrl; FileName = $filename; Checksum = $Matches['sha256'] }
}

Function Convert-codex ([PackageInternalizeInfo]$obj) {
    #The script picks the x64 or the ARM64 exe by the OS architecture and saves it as codex.exe with one
    #Get-ChocolateyWebFile call; the package carries both files and the host program of each, and the script
    #moves the ones it picked. The .ignore file keeps Chocolatey from making a command for the host program.
    $call = Get-WebFileCall -Script $obj.installScriptMod
    $scriptValues = Get-ScriptAssignedValue -Script $obj.installScriptMod -Name 'urlX64', 'checksumX64', 'urlArm64', 'checksumArm64'
    $urlX64 = [string]$scriptValues['urlX64']
    $urlArm64 = [string]$scriptValues['urlArm64']

    $filenameX64 = ($urlX64 -split "/" | Select-Object -Last 1).tostring()
    $filenameArm64 = ($urlArm64 -split "/" | Select-Object -Last 1).tostring()
    Assert-SafeFileName -FileName $filenameX64
    Assert-SafeFileName -FileName $filenameArm64
    $hostX64 = Get-CodexHostFile -Url $urlX64 -Version $obj.version
    $hostArm64 = Get-CodexHostFile -Url $urlArm64 -Version $obj.version

    $placeFile = @(
        '$codexFile = $url -split ''/'' | Select-Object -Last 1'
        'Move-Item -Force -Path (Join-Path $toolsDir $codexFile) -Destination $exePath'
        'Move-Item -Force -Path (Join-Path $toolsDir ($codexFile -replace ''^codex-'', ''codex-code-mode-host-'')) -Destination (Join-Path $toolsDir ''codex-code-mode-host.exe'')'
        'New-Item -ItemType File -Force -Path (Join-Path $toolsDir ''codex-code-mode-host.exe.ignore'') | Out-Null'
        foreach ($name in $filenameX64, $filenameArm64, $hostX64.FileName, $hostArm64.FileName) {
            'Remove-Item -Force -EA 0 -Path (Join-Path $toolsDir ''' + $name + ''')'
        }
    ) -join "`n"
    $obj.installScriptMod = $obj.installScriptMod.Replace($call.Extent.Text, $placeFile)

    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $urlX64 -filename $filenameX64 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum ([string]$scriptValues['checksumX64'])
    Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $urlArm64 -filename $filenameArm64 -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum ([string]$scriptValues['checksumArm64'])
    foreach ($hostFile in $hostX64, $hostArm64) {
        Get-FileWithCache -PackageID $obj.nuspecID -PackageVersion $obj.version -url $hostFile.Url -filename $hostFile.FileName -folder $obj.toolsDir -checksumTypeType 'sha256' -checksum $hostFile.Checksum
    }
}

