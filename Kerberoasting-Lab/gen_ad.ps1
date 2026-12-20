param(
    [switch]$Undo
)

$jsonPath = ".\schema.json"
if (-Not (Test-Path $jsonPath)) {
    Write-Host "Error: schema.json not found!" -ForegroundColor Red
    exit
}

$schema = Get-Content $jsonPath | ConvertFrom-Json
$globalDomain = $schema.domain
$baseDomain = $globalDomain.Split('.')[0]

function Process-ADUser {
    param($userObj)
    
    $name = $userObj.name
    $password = $userObj.password
    $showPassword = $userObj.showPassword
    $groups = $userObj.groups
    $kerberoastable = $userObj.kerberoastable

    # Handle naming conventions
    if ($kerberoastable) {
        $username = $name
        $firstName = $name
        $lastName = ""
    } else {
        $nameParts = $name -split ' '
        $firstName = $nameParts[0]
        $lastName = $nameParts[1]
        $username = ($firstName.Substring(0,1) + $lastName).ToLower()
    }

    $samAccountName = $username
    $userPrincipalName = "$username@$globalDomain"

    if ($Undo) {
        Write-Host "  Removing user: $samAccountName" -ForegroundColor Yellow
        Remove-ADUser -Identity $samAccountName -Confirm:$false -ErrorAction SilentlyContinue
        
        if ($kerberoastable) {
            $spn = "$($kerberoastable.service)/$name.$globalDomain"
            Write-Host "  Removing SPN: $spn" -ForegroundColor Yellow
            setspn -D $spn "$baseDomain\$samAccountName" | Out-Null
        }
    } else {
        $securePassword = ConvertTo-SecureString $password -AsPlainText -Force
        
        # Check if user exists before creating
        if (Get-ADUser -Filter "SamAccountName -eq '$samAccountName'" -ErrorAction SilentlyContinue) {
            Write-Host "  User $samAccountName already exists. Skipping." -ForegroundColor Gray
            return
        }

        New-ADUser -Name $name `
                   -GivenName $firstName `
                   -Surname $lastName `
                   -SamAccountName $samAccountName `
                   -UserPrincipalName $userPrincipalName `
                   -AccountPassword $securePassword `
                   -Enabled $true `
                   -PasswordNeverExpires $true
        
        Write-Host "  Created user: $samAccountName" -ForegroundColor Green
        if ($showPassword) {
            Write-Host "    Password: $password" -ForegroundColor Cyan
        }

        if ($groups) {
            foreach ($group in $groups) {
                Add-ADGroupMember -Identity $group -Members $samAccountName -ErrorAction SilentlyContinue
                Write-Host "    Added to group: $group" -ForegroundColor Gray
            }
        }

        if ($kerberoastable) {
            $spn = "$($kerberoastable.service)/$name.$globalDomain"
            setspn -A $spn "$baseDomain\$samAccountName"
            Write-Host "    Registered SPN: $spn" -ForegroundColor Magenta
        }
    }
}

if ($Undo) {
    Write-Host "`n=== Tearing Down AD Environment ===" -ForegroundColor Red
} else {
    Write-Host "`n=== Setting Up AD Environment ===" -ForegroundColor Green
}

foreach ($user in $schema.users) {
    Process-ADUser -userObj $user
}

Write-Host "Operation Complete!`n" -ForegroundColor Green