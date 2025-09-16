# Скрипт для удаления Kubernetes манифестов

Write-Host "Удаление Kubernetes манифестов" -ForegroundColor Red

# Проверяем kubectl
kubectl version --client --short 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Ошибка: kubectl не найден" -ForegroundColor Red
    exit 1
}

# Проверяем подключение к кластеру
kubectl cluster-info 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Ошибка: Нет подключения к кластеру" -ForegroundColor Red
    exit 1
}

# Список манифестов в обратном порядке
$manifests = @(
    "k8s/ingress.yaml",
    "k8s/api-gateway-service.yaml", 
    "k8s/api-gateway.yaml",
    "k8s/userprofile-service.yaml",
    "k8s/auth-service.yaml",
    "k8s/namespace.yaml"
)

# Удаляем манифесты
foreach ($manifest in $manifests) {
    if (Test-Path $manifest) {
        Write-Host "Удаление $manifest..." -ForegroundColor Blue
        kubectl delete -f $manifest
    }
}

# Удаляем namespace если остался
kubectl delete namespace homework --ignore-not-found=true

Write-Host "Удаление завершено" -ForegroundColor Green
