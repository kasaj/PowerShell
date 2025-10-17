Import-Module ExchangeOnlineManagement

$TenantName = Get-AutomationVariable -Name 'App-TenantName'
$AntiPhishingPolicyIdentity = Get-AutomationVariable -Name 'AntiPhishingPolicyIdentity'
$GroupIdentity = Get-AutomationVariable -Name 'ImpersonProtectGroupIdentity'

try{
    Connect-ExchangeOnline -ManagedIdentity -Organization $TenantName -ErrorAction Stop
    Write-Output "Connect-ExchangeOnline"
}catch{
    Write-Error "Connect-ExchangeOnline failed"
    Throw
}

$AntiPhishPolicy = Get-AntiPhishPolicy $AntiPhishingPolicyIdentity
if($AntiPhishPolicy){
    Write-Output "Anti-phish policy was found."
    $Group = Get-DistributionGroup $GroupIdentity
    if($Group){
        Write-Output "Group was found."
        $GroupMembers = $Group | Get-DistributionGroupMember | select DisplayName,EmailAddresses
    }else{
        Write-Error "Group was not found."
    }
}else{
    Write-Error "Anti-phish policy was not found."
}

[string[]]$UsersToProtect = $null
if($GroupMembers){
    Write-Output $("Group member count: "+($GroupMembers|measure).count)
    foreach($GroupMember in $GroupMembers){
        foreach($Email in $GroupMember.EmailAddresses){
            if($Email -like "smtp:*" -and $Email -notlike "*.onmicrosoft.com"){
                [string[]]$UsersToProtect += $($GroupMember.displayname+";"+$($Email -replace("smtp:")))
            }
        }
    }
}else{
    Write-Error "No group members were found."
}

if($UsersToProtect){
    [string[]]$UsersToProtect = $UsersToProtect | ForEach-Object { $_.ToLower() } | select -Unique
    Write-Output $("Group UsersToProtect count: "+($UsersToProtect|measure).count) 
}else{
    Write-Error "No UsersToProtect composion."
}

if($UsersToProtect){
    Write-Output $("Total unique UsersToProtect count: "+($UsersToProtect|measure).count)
}

if($UsersToProtect -and ($UsersToProtect|measure).count -le 350){
    try{
        Set-AntiPhishPolicy -Identity $AntiPhishingPolicyIdentity -TargetedUsersToProtect $UsersToProtect -ErrorAction Stop
        Write-Output "Anti-phishing policy '$AntiPhishingPolicyIdentity' configured based on group '$AntiPhishingPolicyIdentity' for these TargetedUsersToProtect:"
        Write-Output $UsersToProtect
    }catch{
        Write-Error "Set-AntiPhishPolicy failed."
        Throw
    }
}else{
    Write-Error "There is a maximum limit of 350 users for the TargetedUsersToProtect property under user impersonation protection."
}
