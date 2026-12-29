#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ServiceDir
)

$ErrorActionPreference = 'Stop'

function Get-RequiredType {
    param([System.Reflection.Assembly]$Assembly, [string]$Name)
    $type = $Assembly.GetType($Name, $false)
    if ($null -eq $type) { throw "Required type was not found: $Name" }
    return $type
}

$serviceDir = [System.IO.Path]::GetFullPath($ServiceDir)
$serviceExe = Join-Path $serviceDir 'Service.exe'
$storeDbPath = Join-Path $env:LOCALAPPDATA 'Google\Play Games\store.db'
$toolsDir = Join-Path $env:LOCALAPPDATA 'Google\Play Games Tools'
$keyPath = Join-Path $toolsDir 'phenotype_encryption_key'
$flagsPath = Join-Path $toolsDir 'dev_flags.bin'

if (-not (Test-Path -LiteralPath $serviceExe -PathType Leaf)) {
    throw "Google Play Games Service.exe was not found: $serviceExe"
}
if (-not (Test-Path -LiteralPath $storeDbPath -PathType Leaf)) {
    throw "Google Play Games store.db was not found: $storeDbPath"
}

New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null

# The runtime must be closed before editing its database. Stop only processes
# whose executable path is inside this Google Play Games installation.
$installRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent (Split-Path -Parent $serviceDir))).TrimEnd('\') + '\'
Write-Host '[1/4] Closing Google Play Games processes...' -ForegroundColor Cyan
try {
    Get-CimInstance Win32_Process -ErrorAction Stop |
        Where-Object {
            $_.ExecutablePath -and
            $_.ExecutablePath.StartsWith($installRoot, [System.StringComparison]::OrdinalIgnoreCase)
        } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
} catch {
    Write-Warning 'Could not enumerate every process. Close Google Play Games if it is still running.'
}
Start-Sleep -Seconds 2

$backupPath = "$storeDbPath.bak"
if (-not (Test-Path -LiteralPath $backupPath)) {
    Copy-Item -LiteralPath $storeDbPath -Destination $backupPath
    Write-Host "  Backup created: $backupPath" -ForegroundColor Green
} else {
    Write-Host "  Existing backup kept: $backupPath" -ForegroundColor DarkGray
}

$oldPath = $env:PATH
$oldCurrentDir = [System.IO.Directory]::GetCurrentDirectory()
$env:PATH = "$serviceDir;$env:PATH"
Push-Location -LiteralPath $serviceDir
$resolveHandler = [System.ResolveEventHandler]{
    param($sender, $eventArgs)
    $name = (New-Object System.Reflection.AssemblyName($eventArgs.Name)).Name + '.dll'
    $candidate = Join-Path $serviceDir $name
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
        return [System.Reflection.Assembly]::LoadFrom($candidate)
    }
    return $null
}
[System.AppDomain]::CurrentDomain.add_AssemblyResolve($resolveHandler)
$connection = $null

try {
    Write-Host '[2/4] Enabling ADB in store.db...' -ForegroundColor Cyan
    $sqliteAssembly = [System.Reflection.Assembly]::LoadFrom((Join-Path $serviceDir 'System.Data.SQLite.dll'))
    $protobufAssembly = [System.Reflection.Assembly]::LoadFrom((Join-Path $serviceDir 'Google.Protobuf.dll'))
    $ipcAssembly = [System.Reflection.Assembly]::LoadFrom((Join-Path $serviceDir 'Ipc.Protos.dll'))
    $runtimeAssembly = [System.Reflection.Assembly]::LoadFrom((Join-Path $serviceDir 'RuntimeSettings.dll'))

    $stateType = Get-RequiredType $runtimeAssembly 'Google.Hpe.Service.RuntimeSettings.RuntimeSettingsModuleState'
    $developerType = Get-RequiredType $ipcAssembly 'Google.Hpe.Service.V1.DeveloperModeState'
    $extensionsType = Get-RequiredType $protobufAssembly 'Google.Protobuf.MessageExtensions'
    $parser = $stateType.GetProperty('Parser', [System.Reflection.BindingFlags]'Public,Static').GetValue($null)
    $parseMethod = $parser.GetType().GetMethods([System.Reflection.BindingFlags]'Public,Instance') |
        Where-Object { $_.Name -eq 'ParseFrom' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType -eq [byte[]] } |
        Select-Object -First 1
    $serializeMethod = $extensionsType.GetMethods([System.Reflection.BindingFlags]'Public,Static') |
        Where-Object { $_.Name -eq 'ToByteArray' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IMessage' } |
        Select-Object -First 1
    if ($null -eq $parseMethod -or $null -eq $serializeMethod) {
        throw 'Could not locate the Protobuf parse/serialize methods in this Google Play Games version.'
    }

    $developerProperty = $stateType.GetProperty('DeveloperModeState', [System.Reflection.BindingFlags]'Public,Instance')
    $adbProperty = $developerType.GetProperty('AdbEnabled', [System.Reflection.BindingFlags]'Public,Instance')
    if ($null -eq $developerProperty -or $null -eq $adbProperty) { throw 'ADB setting properties were not found.' }

    $connectionType = $sqliteAssembly.GetType('System.Data.SQLite.SQLiteConnection', $true)
    $connection = [System.Activator]::CreateInstance($connectionType, @("Data Source=$storeDbPath;Version=3;"))
    $connection.Open()
    $readCommand = $connection.CreateCommand()
    $readCommand.CommandText = 'SELECT [RuntimeSettingsModuleState] FROM [RuntimeSettings] WHERE [PrimaryKey] = 1;'
    $rawValue = $readCommand.ExecuteScalar()
    if ($null -eq $rawValue -or $rawValue -is [DBNull]) { throw 'RuntimeSettings row (PrimaryKey=1) was not found.' }
    [byte[]]$rawBytes = $rawValue
    $parseArgs = [System.Array]::CreateInstance([object], 1)
    $parseArgs.SetValue($rawBytes.PSObject.BaseObject, 0)
    $state = $parseMethod.Invoke($parser, $parseArgs)
    $developerState = $developerProperty.GetValue($state)
    $beforeAdb = $false
    if ($null -ne $developerState) { $beforeAdb = [bool]$adbProperty.GetValue($developerState) }
    if ($null -eq $developerState) {
        $developerState = [System.Activator]::CreateInstance($developerType)
        $developerProperty.SetValue($state, $developerState)
    }
    $adbProperty.SetValue($developerState, $true)
    [byte[]]$updatedBytes = $serializeMethod.Invoke($null, [object[]]@($state))

    $updateCommand = $connection.CreateCommand()
    $updateCommand.CommandText = 'UPDATE [RuntimeSettings] SET [RuntimeSettingsModuleState] = @val WHERE [PrimaryKey] = 1;'
    $parameter = $updateCommand.CreateParameter()
    $parameter.ParameterName = '@val'
    $parameter.DbType = [System.Data.DbType]::Binary
    $parameter.Value = $updatedBytes
    [void]$updateCommand.Parameters.Add($parameter)
    $changed = $updateCommand.ExecuteNonQuery()
    if ($changed -ne 1) { throw "Expected to update one RuntimeSettings row; updated $changed." }

    $verifyCommand = $connection.CreateCommand()
    $verifyCommand.CommandText = 'SELECT [RuntimeSettingsModuleState] FROM [RuntimeSettings] WHERE [PrimaryKey] = 1;'
    [byte[]]$verifyBytes = $verifyCommand.ExecuteScalar()
    $verifyArgs = [System.Array]::CreateInstance([object], 1)
    $verifyArgs.SetValue($verifyBytes.PSObject.BaseObject, 0)
    $verifiedState = $parseMethod.Invoke($parser, $verifyArgs)
    $verifiedDeveloperState = $developerProperty.GetValue($verifiedState)
    if ($null -eq $verifiedDeveloperState -or -not [bool]$adbProperty.GetValue($verifiedDeveloperState)) {
        throw 'Database verification failed: AdbEnabled is not true.'
    }
    Write-Host "  AdbEnabled: $beforeAdb -> True" -ForegroundColor Green

    Write-Host '[3/4] Creating this PC''s developer flags...' -ForegroundColor Cyan
    $encryptionAssembly = [System.Reflection.Assembly]::LoadFrom((Join-Path $serviceDir 'Encryption.dll'))
    $boringType = Get-RequiredType $encryptionAssembly 'Google.Play.Games.Encryption.BoringSslInterop'
    $managerType = Get-RequiredType $encryptionAssembly 'Google.Play.Games.Encryption.EncryptionManager'
    $boring = [System.Activator]::CreateInstance($boringType)
    $manager = [System.Activator]::CreateInstance($managerType, @($boring))
    [byte[]]$keyBytes = $null
    if (Test-Path -LiteralPath $keyPath -PathType Leaf) {
        $loaded = $manager.LoadEncryptionKey($keyPath, [ref]$keyBytes)
        if (-not $loaded) { throw "Could not load the existing phenotype encryption key: $keyPath" }
    } else {
        $keyBytes = $manager.GenerateNewEncryptionKey($keyPath)
        if (-not (Test-Path -LiteralPath $keyPath -PathType Leaf)) {
            throw 'Google Play Games did not create the phenotype encryption key.'
        }
    }
    $manager.Initialize()
    $plainText = '{"developerModeFeature.enableDevmodeSideloading":true}'
    [byte[]]$plainBytes = [System.Text.Encoding]::UTF8.GetBytes($plainText)
    [byte[]]$encrypted = $manager.Encrypt($plainBytes)
    if ($null -eq $encrypted -or $encrypted.Length -eq 0) { throw 'Encryption.dll returned an empty flags payload.' }
    [byte[]]$roundTripBytes = $manager.Decrypt($encrypted)
    $roundTrip = [System.Text.Encoding]::UTF8.GetString($roundTripBytes)
    if ($roundTrip -ne $plainText) { throw 'Encryption round-trip verification failed.' }
    $tempFlags = "$flagsPath.tmp"
    [System.IO.File]::WriteAllBytes($tempFlags, $encrypted)
    Move-Item -LiteralPath $tempFlags -Destination $flagsPath -Force
    Write-Host "  Created: $flagsPath" -ForegroundColor Green

    Write-Host '[4/4] Setup complete.' -ForegroundColor Cyan
} finally {
    if ($null -ne $connection) { $connection.Close() }
    if ($null -ne $sqliteAssembly) {
        $sqliteConnectionType = $sqliteAssembly.GetType('System.Data.SQLite.SQLiteConnection', $false)
        if ($null -ne $sqliteConnectionType) { $sqliteConnectionType.GetMethod('ClearAllPools').Invoke($null, @()) }
    }
    [System.AppDomain]::CurrentDomain.remove_AssemblyResolve($resolveHandler)
    [System.IO.Directory]::SetCurrentDirectory($oldCurrentDir)
    Pop-Location
    $env:PATH = $oldPath
}
