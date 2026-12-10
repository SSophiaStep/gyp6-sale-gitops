# Створює Secret grafana-admin (логін admin) ПОЗА Git. Пароль виводиться один раз і зберігається
# у файлі grafana-password.txt у твоїй домашній папці (не в репозиторії).
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
$pass = -join ((48..57)+(65..90)+(97..122) | Get-Random -Count 16 | ForEach-Object {[char]$_})
kubectl -n monitoring create secret generic grafana-admin `
  --from-literal=admin-user=admin --from-literal=admin-password=$pass `
  --dry-run=client -o yaml | kubectl apply -f -
Set-Content -Path "$env:USERPROFILE\grafana-password.txt" -Value $pass
Write-Host "Grafana: логін admin, пароль збережено в $env:USERPROFILE\grafana-password.txt" -ForegroundColor Green
