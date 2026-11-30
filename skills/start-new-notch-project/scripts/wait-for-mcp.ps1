param(
    [int]$Port = 8080,
    [int]$TimeoutSeconds = 120,
    [int]$IntervalSeconds = 2
)

# Works in Windows PowerShell 5.1 (built into Windows) and PowerShell 7.

$url = "http://localhost:$Port/mcp"
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)

while ((Get-Date) -lt $deadline) {
    $status = $null
    try {
        $response = Invoke-WebRequest -Uri $url -Method Get -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
        $status = [int]$response.StatusCode
    } catch {
        # An HTTP error (even 4xx/405) means the server is listening; only connection failures retry.
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
        }
    }

    if ($null -ne $status) {
        Write-Output "MCP server online at $url (HTTP $status)"
        exit 0
    }

    Start-Sleep -Seconds $IntervalSeconds
}

Write-Error "MCP server at $url did not respond within $TimeoutSeconds seconds"
exit 1
