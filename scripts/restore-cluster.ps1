# Перестворює minikube з 4 CPU / 8 ГБ і відновлює все з Git (ЛР-7).
# УВАГА: minikube delete видаляє весь кластер (Argo CD, застосунок, дані БД). Усе повернеться з Git.
$ans = Read-Host "Видалити поточний кластер minikube і створити новий (4 CPU, 8 ГБ)? Напиши ТАК"
if ($ans -ne "ТАК") { Write-Host "Скасовано."; exit 1 }
Set-Location "$PSScriptRoot\.."
minikube delete
minikube start --driver=docker --cpus 4 --memory 8192
if ($LASTEXITCODE -ne 0) { Write-Host "minikube не стартував (перевір пам'ять Docker Desktop >= 8 ГБ)" -ForegroundColor Red; exit 1 }
minikube addons enable ingress
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=available deployment --all -n argocd --timeout=400s
& "$PSScriptRoot\create-secret.ps1"
& "$PSScriptRoot\create-grafana-secret.ps1"
kubectl apply -f bootstrap/root-app.yaml
Write-Host "`nПочатковий пароль Argo CD (admin):" -ForegroundColor Cyan
argocd admin initial-password -n argocd
Write-Host "Далі: kubectl get applications -n argocd  (kps, loki, alloy, argo-rollouts, gyp6 мають стати Synced/Healthy, 5-10 хв)"
