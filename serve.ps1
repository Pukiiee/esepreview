$port = if ($env:PORT) { $env:PORT } else { "3003" }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Serving on http://localhost:$port/"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$mime = @{".html"="text/html; charset=utf-8";".css"="text/css";".js"="application/javascript";".json"="application/json";".png"="image/png";".jpg"="image/jpeg";".jpeg"="image/jpeg";".gif"="image/gif";".svg"="image/svg+xml";".ico"="image/x-icon";".woff2"="font/woff2";".glb"="model/gltf-binary";".gltf"="model/gltf+json";".pdf"="application/pdf";".mp4"="video/mp4"}
while ($listener.IsListening) {
    $ctx = $listener.GetContext(); $req = $ctx.Request; $res = $ctx.Response
    $path = $req.Url.LocalPath
    try {
        if ($path -eq "/" -or $path -eq "") { $path = "/index.html" }
        $file = Join-Path $root $path.TrimStart("/")
        if (Test-Path $file -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($file)
            $res.ContentLength64 = $bytes.Length
            $ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
            $res.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { "application/octet-stream" }
            $res.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $res.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("Not found: $path")
            $res.ContentLength64 = $msg.Length; $res.OutputStream.Write($msg, 0, $msg.Length)
        }
    } catch { try { $res.StatusCode = 500 } catch {} }
    try { $res.Close() } catch {}
}