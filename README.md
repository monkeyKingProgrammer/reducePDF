# reducePDF

Static PDF compression site deployed at `https://compresspdf.weiwei.website`.

## Project

- App entrypoint: `index.html`
- Hosting model: static site served by Nginx
- Server: `ubuntu@149.118.140.255`
- SSH key: `C:\Users\ADMIN\.ssh\ssh-key-oracle-cloud.key`

## Deploy

Run from this project directory:

```powershell
.\deploy.ps1
```

What the script does:

- Uploads `index.html` to `/var/www/compresspdf.weiwei.website/index.html`
- Writes the Nginx vhost for `compresspdf.weiwei.website`
- Reloads Nginx after `nginx -t` passes
- Keeps this subdomain serving on both HTTP and HTTPS
- Verifies origin routing on the server

## Safety

The deploy script is scoped to this subdomain only:

- Web root: `/var/www/compresspdf.weiwei.website`
- Nginx config: `/etc/nginx/sites-available/compresspdf.weiwei.website`
- Enabled symlink: `/etc/nginx/sites-enabled/compresspdf.weiwei.website`

It does not remove or modify any other existing subdomain configs.

## Manual checks

Public:

```powershell
curl.exe -I http://compresspdf.weiwei.website
curl.exe -I https://compresspdf.weiwei.website
```

Origin from the server:

```powershell
ssh -i "C:\Users\ADMIN\.ssh\ssh-key-oracle-cloud.key" ubuntu@149.118.140.255 "curl -I --resolve compresspdf.weiwei.website:80:127.0.0.1 http://compresspdf.weiwei.website/"
```

## Notes

- Cloudflare DNS for `compresspdf.weiwei.website` already points to the server.
- If you later split assets into more files, extend the deploy script to upload them into `/var/www/compresspdf.weiwei.website/`.
