param(
    [int]$Port = 8080,
    [int]$TimeoutSeconds = 120,
    [int]$IntervalSeconds = 2
)

$url = "http://localhost:$Port/mcp"
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)

while ((Get-Date) -lt $deadline) {
    try {
        # Any HTTP response (even 4xx/405) means the server is listening; only connection failures retry.
        $response = Invoke-WebRequest -Uri $url -Method Get -TimeoutSec 5 -SkipHttpErrorCheck -ErrorAction Stop
        Write-Output "MCP server online at $url (HTTP $($response.StatusCode))"
        exit 0
    } catch {
        Start-Sleep -Seconds $IntervalSeconds
    }
}

Write-Error "MCP server at $url did not respond within $TimeoutSeconds seconds"
exit 1
