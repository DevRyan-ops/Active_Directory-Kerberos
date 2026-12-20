param(
    [string]$DcIp = "192.168.11.155", # Change to your DC's IP
    [string]$Domain = "xyz.com",
    [string]$AdminUser = "Administrator"
)

Write-Host "=== Active Directory Environment Refresh Script ===" -ForegroundColor Cyan

$securePassword = Read-Host "Enter password for $Domain\$AdminUser" -AsSecureString
$dcCred = New-Object System.Management.Automation.PSCredential ("$Domain\$AdminUser", $securePassword)

Write-Host "Connecting to Domain Controller at $DcIp..." -ForegroundColor Yellow
$session = New-PSSession -ComputerName $DcIp -Credential $dcCred

if ($session) {
    Write-Host "Connected successfully. Copying files to DC..." -ForegroundColor Green
    
    # Copy schema and script to a working directory on the DC
    Copy-Item -Path .\schema.json, .\genad.ps1 -Destination "C:\Windows\Tasks\" -ToSession $session
    
    Write-Host "Executing teardown and setup on DC..." -ForegroundColor Yellow
    Invoke-Command -Session $session -ScriptBlock {
        Set-Location C:\Windows\Tasks\
        Write-Host "`n[1/2] Tearing down existing environment..." -ForegroundColor Red
        .\genad.ps1 -Undo
        Write-Host "`n[2/2] Setting up new environment..." -ForegroundColor Green
        .\genad.ps1
    }
    
    Remove-PSSession $session
    Write-Host "`nRefresh complete!" -ForegroundColor Green
} else {
    Write-Host "Failed to connect to Domain Controller. Check WinRM and network settings." -ForegroundColor Red
}