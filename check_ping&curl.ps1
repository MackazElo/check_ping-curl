

$serverAddress = "192.168.100.110"
$Url = "http://192.168.100.110:8080"
$IntervalSeconds = 1
$LogFile = (Join-Path $PSScriptRoot "webserver_status.log")
function Write-Log {
    param(
        [string]$Message
    )
    $timestamp = Get-Date -Format "dd-MM-yyyy HH:mm:ss"
    $line = "[$timestamp] $Message"

    Write-Host $line

    # Append to log file (create if it doesn't exist)
    Add-Content -Path $LogFile -Value $line
}

Write-Log "Starting monitoring of '$ServerAddress' (ping) and '$Url' (HTTP). Press Ctrl+C to stop."

while ($true) {

    # --- Ping check ---
    try {
        $pingOk = Test-Connection -ComputerName $ServerAddress -Count 1 -Quiet -ErrorAction Stop
    }
    catch {
        $pingOk = $false
    }

    if ($pingOk) {
        Write-Log "PING OK       - $ServerAddress is reachable"
    }
    else {
        Write-Log "PING FAILED   - $ServerAddress is NOT reachable"
    }

    # --- HTTP / nginx check ---
    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
        $statusCode = $response.StatusCode

        if ($statusCode -ge 200 -and $statusCode -lt 400) {
            Write-Log "HTTP OK       - $Url returned status $statusCode"
        }
        else {
            Write-Log "HTTP WARNING  - $Url returned status $statusCode"
        }
    }
    catch {
        $errMsg = $_.Exception.Message
        Write-Log "HTTP FAILED   - $Url is not responding ($errMsg)"
    }

    Start-Sleep -Seconds $IntervalSeconds
}
