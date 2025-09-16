# Скрипт для развертывания Kubernetes манифестов

Write-Host "Развертывание Kubernetes манифестов" -ForegroundColor Green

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

# Список манифестов
$manifests = @(
    "k8s/namespace.yaml",
    "k8s/auth-service.yaml", 
    "k8s/userprofile-service.yaml",
    "k8s/api-gateway.yaml",
    "k8s/api-gateway-service.yaml",
    "k8s/ingress.yaml"
)

# Развертываем манифесты
foreach ($manifest in $manifests) {
    if (Test-Path $manifest) {
        Write-Host "Развертывание $manifest..." -ForegroundColor Blue
        kubectl apply -f $manifest
    } else {
        Write-Host "Файл $manifest не найден" -ForegroundColor Yellow
    }
}

Write-Host "Проверка статуса:" -ForegroundColor Cyan
kubectl get pods -n homework
kubectl get services -n homework
kubectl get ingress -n homework

Write-Host "Развертывание завершено" -ForegroundColor Green
