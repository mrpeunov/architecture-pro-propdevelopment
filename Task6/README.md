
# Аудит активности пользователей и обнаружение инцидентов

## Запуск

Шаг 1. Предварительный запуск

```bash
minikube start --driver=docker
minikube stop
```

Шаг 2. Создание файла audit-policy

```bash
mkdir -p ~/.minikube/files/etc/ssl/certs
cp audit-policy.yaml ~/.minikube/files/etc/ssl/certs/audit-policy.yaml
```

Шаг 3. Повторный запуск

```bash
minikube start --driver=docker \
        --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml \
        --extra-config=apiserver.audit-log-path=- \
        --extra-config=apiserver.audit-log-format=json
```

Шаг 4. Симуляция инцидента:

```bash
./simulate/simulate-incident.sh
```

Шаг 5. Сбор логов
```bash
kubectl logs kube-apiserver-minikube -n kube-system | grep audit.k8s.io/v1 > audit.log
```

Шаг 6. Фильтрация логов
```bash
python3 extract.py
```