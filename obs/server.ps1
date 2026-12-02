# YouTube -> OBS Sync : local server (no install needed, uses built-in Windows PowerShell)
# Serves the OBS player page and relays play state from the Chrome extension.
$ErrorActionPreference = 'Stop'
$port = 8790
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$playerFile = Join-Path $root 'player.html'

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() } catch { Write-Host "Server already running on port $port (or port busy)."; exit 0 }
Write-Host "YouTube -> OBS Sync server running at http://localhost:$port/  (Ctrl+C to stop)"

$state = '{"videoId":null}'

function Send-Response($ctx, [int]$code, [string]$type, [string]$body) {
    $res = $ctx.Response
    $res.StatusCode = $code
    $res.Headers['Access-Control-Allow-Origin'] = '*'
    $res.Headers['Access-Control-Allow-Headers'] = 'Content-Type'
    $res.Headers['Access-Control-Allow-Methods'] = 'GET, POST, OPTIONS'
    $res.Headers['Access-Control-Allow-Private-Network'] = 'true'
    $res.Headers['Cache-Control'] = 'no-store'
    if ($type) { $res.ContentType = $type }
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($body)
    $res.ContentLength64 = $bytes.Length
    try { $res.OutputStream.Write($bytes, 0, $bytes.Length) } catch {}
    try { $res.Close() } catch {}
}

while ($listener.IsListening) {
    try { $ctx = $listener.GetContext() } catch { break }
    try {
        $req = $ctx.Request
        $path = $req.Url.AbsolutePath
        if ($req.HttpMethod -eq 'OPTIONS') {
            Send-Response $ctx 204 $null ''
        }
        elseif ($path -eq '/state' -and $req.HttpMethod -eq 'POST') {
            $reader = New-Object System.IO.StreamReader($req.InputStream, [System.Text.Encoding]::UTF8)
            $body = $reader.ReadToEnd(); $reader.Close()
            if ($body.Length -lt 2000) { $state = $body }
            Send-Response $ctx 200 'application/json' '{"ok":true}'
        }
        elseif ($path -eq '/state') {
            Send-Response $ctx 200 'application/json' $state
        }
        elseif ($path -eq '/ping') {
            Send-Response $ctx 200 'application/json' '{"ok":true,"app":"youtube-obs-sync"}'
        }
        elseif ($path -eq '/quit') {
            Send-Response $ctx 200 'text/plain' 'bye'
            break
        }
        elseif ($path -eq '/' -or $path -eq '/player' -or $path -eq '/player.html') {
            $html = [System.IO.File]::ReadAllText($playerFile, [System.Text.Encoding]::UTF8)
            Send-Response $ctx 200 'text/html; charset=utf-8' $html
        }
        else {
            Send-Response $ctx 404 'text/plain' 'not found'
        }
    } catch {
        try { $ctx.Response.Abort() } catch {}
    }
}
$listener.Stop()
