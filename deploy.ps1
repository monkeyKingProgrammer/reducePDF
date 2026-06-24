$ErrorActionPreference = "Stop"

$ServerHost = "149.118.140.255"
$ServerUser = "ubuntu"
$KeyPath = "C:\Users\ADMIN\.ssh\ssh-key-oracle-cloud.key"
$Domain = "compresspdf.weiwei.website"
$RemoteRoot = "/var/www/$Domain"
$RemoteSiteAvailable = "/etc/nginx/sites-available/$Domain"
$RemoteSiteEnabled = "/etc/nginx/sites-enabled/$Domain"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$IndexPath = Join-Path $ProjectRoot "index.html"

if (-not (Test-Path $IndexPath)) {
    throw "Missing index.html at $IndexPath"
}

$TempDir = Join-Path $env:TEMP "compresspdf-deploy"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

$LocalHttpsNginxPath = Join-Path $TempDir "$Domain.https.nginx"
$HttpsNginxConfig = @"
server {
    listen 80;
    listen 443 ssl; # managed by deploy.ps1
    server_name $Domain;

    root $RemoteRoot;
    index index.html;

    ssl_certificate /etc/letsencrypt/live/$Domain/fullchain.pem; # managed by deploy.ps1
    ssl_certificate_key /etc/letsencrypt/live/$Domain/privkey.pem; # managed by deploy.ps1
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by deploy.ps1
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by deploy.ps1

    location / {
        try_files `$uri `$uri/ /index.html;
    }
}
"@

Set-Content -Path $LocalHttpsNginxPath -Value $HttpsNginxConfig -NoNewline

$ScpArgs = @(
    "-i", $KeyPath
)

$SshArgs = @(
    "-i", $KeyPath
)

Write-Host "Uploading site files for $Domain..."
& scp @ScpArgs $IndexPath "${ServerUser}@${ServerHost}:/tmp/$Domain.index.html"
& scp @ScpArgs $LocalHttpsNginxPath "${ServerUser}@${ServerHost}:/tmp/$Domain.https.nginx"

$RemoteScript = @"
set -e
sudo mkdir -p '$RemoteRoot'
sudo cp '/tmp/$Domain.index.html' '$RemoteRoot/index.html'
sudo chown -R www-data:www-data '$RemoteRoot'
sudo cp '/tmp/$Domain.https.nginx' '$RemoteSiteAvailable'
sudo ln -sfn '$RemoteSiteAvailable' '$RemoteSiteEnabled'
sudo nginx -t
sudo systemctl reload nginx
"@

Write-Host "Applying Nginx config on $ServerHost..."
& ssh @SshArgs "${ServerUser}@${ServerHost}" $RemoteScript

Write-Host "Verifying origin routing..."
& ssh @SshArgs "${ServerUser}@${ServerHost}" "curl -I --resolve ${Domain}:80:127.0.0.1 http://${Domain}/"

Write-Host "Done. Deployed https://$Domain"
