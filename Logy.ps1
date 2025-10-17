
$Global:Logy = [PSCustomObject]@{ Data = @() }
$ErrorActionPreference = 'Stop'

function Logy {
    param(
        [Parameter(Mandatory)]
        [string]$Expression,
        [switch]$ShowValue
    )

    $TimeStampFormat = "yyyy-MM-dd HH:mm:ss.fff"
    $TimeStamp = (Get-Date).ToString($TimeStampFormat)

    try {
        $TimeStampCheck = [datetime]::ParseExact($Expression, $TimeStampFormat, $null)
        return $Global:Logy.Data | Where-Object { $_.TimeStamp -eq $Expression }
    } catch {
        $TimeStampCheck = $null
    }

    Write-Host $TimeStamp -ForegroundColor Green

    $ExpandExpression = $ExecutionContext.InvokeCommand.ExpandString($Expression)
    Write-Host $ExpandExpression -ForegroundColor White

    $LogEntry = [PSCustomObject]@{
        TimeStamp  = $TimeStamp
        Expression = $ExpandExpression
        Variable   = ""
        Value      = @()
        Error      = @()
    }
    $Global:Logy.Data += $LogEntry

    try {
        $Value = Invoke-Expression $Expression -ErrorAction Stop
        if ($null -ne $Value) {
            $VarName = ($ExpandExpression -replace '[^a-zA-Z0-9_]', '_') -replace ('_')
            $Variable = ('$' + $VarName)
            $Global:Logy.Data[-1].Value = $Value
            $Global:Logy.Data[-1].Variable = $Variable
            if ($VarName) {
                Set-Variable -Name $VarName -Value $Value -Scope 1 -Force
                Write-Host $Variable -ForegroundColor Yellow
            }
            if ($ShowValue) {
                return $Value
            }
        }
    } 
    catch {
        $Global:Logy.Data[-1].Error = $_
        if ($ShowValue) {
            return $_
        } else {
            Write-Host $_.Exception.Message -ForegroundColor Red
        }
    }

}

<#

PS /> Logy 'Get-MgUser|select -First 2 ' -ShowValue

2025-10-17 15:42:24.509
Get-MgUser|select -First 2 
$GetMgUserselectFirst2

DisplayName     Id                                   Mail                                UserPrincipalName
-----------     --                                   ----                                -----------------
Conf Room Adams b4cbede2-a102-4dbb-8366-87c83ab8fbc3 Adams@Logy365.OnMicrosoft.com Adams@Logy365.OnMicrosoft.com
Adele Vance     b3783430-1143-4724-9e4b-1f6c52389098                                     AdeleV@Logy365.OnMicrosoft.com

PS /> $GetMgUserselectFirst2

DisplayName     Id                                   Mail                                UserPrincipalName
-----------     --                                   ----                                -----------------
Conf Room Adams b4cbede2-a102-4dbb-8366-87c83ab8fbc3 Adams@Logy365.OnMicrosoft.com Adams@Logy365.OnMicrosoft.com
Adele Vance     b3783430-1143-4724-9e4b-1f6c52389098 

PS /> Logy '2025-10-17 15:42:24.509'

TimeStamp  : 2025-10-17 15:42:24.509
Expression : Get-MgUser|select -First 2 
Variable   : $GetMgUserselectFirst2
Value      : {Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser, Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser}
Error      : {}

PS /> Logy 'Get-MgUser -UserId $($GetMgUserselectFirst2[0].Id)'

2025-10-17 15:46:15.618
Get-MgUser -UserId b4cbede2-a102-4dbb-8366-87c83ab8fbc3
$GetMgUserUserIdb4cbede2a1024dbb836687c83ab8fbc3

PS /> Logy 'Get-Unknowncmdlet'

2025-10-17 15:47:21.340
Get-Unknowncmdlet
The term 'Get-Unknowncmdlet' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.

PS /> $Logy.Data

TimeStamp  : 2025-10-17 15:42:24.509
Expression : Get-MgUser|select -First 2 
Variable   : $GetMgUserselectFirst2
Value      : {Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser, Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser}
Error      : {}

TimeStamp  : 2025-10-17 15:46:15.618
Expression : Get-MgUser -UserId b4cbede2-a102-4dbb-8366-87c83ab8fbc3
Variable   : $GetMgUserUserIdb4cbede2a1024dbb836687c83ab8fbc3
Value      : Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser
Error      : {}

TimeStamp  : 2025-10-17 15:47:21.340
Expression : Get-Unknowncmdlet
Variable   : 
Value      : {}
Error      : The term 'Get-Unknowncmdlet' is not recognized as a name of a cmdlet, function, script file, or executable program.
             Check the spelling of the name, or if a path was included, verify that the path is correct and try again.

#>