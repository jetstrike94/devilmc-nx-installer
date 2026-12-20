# devilmc-nx-installer (2026-12-20): serves the page to this PC's own browser and opens it (start.bat runs this). The page's
# workers and its download need a http://localhost address: opened as a file it does not run. For PCs without Python;
# serve.py is the same for tests. Only this PC can reach it.
param([int]$Port = 8193, [switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\') + '\'

$used = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() | ForEach-Object { $_.Port }
$listener = $null
foreach ($p in $Port..($Port + 20)) {
    if ($used -contains $p) { continue }
    $try = New-Object Net.HttpListener
    $try.Prefixes.Add("http://localhost:$p/")
    try { $try.Start(); $listener = $try; break } catch { $try.Close() }
}
if (-not $listener) { Write-Host "No free port between $Port and $($Port + 20)."; exit 1 }
$url = "http://localhost:$p/"

# One request a thread: the page's workers load their files side by side.
$serve = {
    param($listener, $root)
    $types = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.mjs' = 'text/javascript'; '.json' = 'application/json'
                '.css' = 'text/css'; '.wasm' = 'application/wasm'; '.png' = 'image/png'; '.txt' = 'text/plain; charset=utf-8'
                '.zip' = 'application/zip' }
    while ($listener.IsListening) {
        try { $context = $listener.GetContext() } catch { break }
        $response = $context.Response
        try {
            $response.Headers['Cache-Control'] = 'no-store'
            $name = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath).TrimStart('/')
            if ($name -eq '') { $name = 'index.html' }
            $method = $context.Request.HttpMethod
            $file = [IO.Path]::GetFullPath([IO.Path]::Combine($root, $name))
            if ($method -ne 'GET' -and $method -ne 'HEAD') {
                $response.StatusCode = 405
            } elseif ($name -match '(^|[\\/])\.' -or -not $file.StartsWith($root, 'OrdinalIgnoreCase') -or -not [IO.File]::Exists($file)) {
                $response.StatusCode = 404
            } else {
                $type = $types[[IO.Path]::GetExtension($file).ToLowerInvariant()]
                $response.ContentType = $(if ($type) { $type } else { 'application/octet-stream' })
                $stream = [IO.File]::Open($file, 'Open', 'Read', 'Read')
                try {
                    $response.ContentLength64 = $stream.Length
                    if ($method -eq 'GET') { $stream.CopyTo($response.OutputStream, 1MB) }
                } finally { $stream.Dispose() }
            }
        } catch {
            try { $response.StatusCode = 500 } catch { }  # the browser went away, or the answer had begun
        } finally {
            try { $response.Close() } catch { $response.Abort() }
        }
    }
}
$pool = [RunspaceFactory]::CreateRunspacePool(1, 16)
$pool.Open()
foreach ($i in 1..16) {
    $thread = [PowerShell]::Create()
    $thread.RunspacePool = $pool
    [void]$thread.AddScript($serve).AddArgument($listener).AddArgument($root)
    [void]$thread.BeginInvoke()
}

Write-Host ''
Write-Host "  The installer is open at $url" -ForegroundColor Green
Write-Host '  Use Chrome or Edge. If another browser opened, copy that address into one of them.'
Write-Host '  Leave this window open until the package has finished downloading, then close it.'
Write-Host ''
if (-not $NoBrowser) { Start-Process $url }
try { while ($true) { Start-Sleep -Milliseconds 500 } } finally { $listener.Close() }
