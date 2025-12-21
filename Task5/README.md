# Инструкция

```bash
minikube start --driver=docker --cni=calico
```

Шаг 1. Создаём сервисы

```bash
./run_services.sh
```

Шаг 2. Создаём сетевые политики

```bash
kubectl apply -f non-admin-api-allow.yaml  
```

Шаг 3. Тестируем

Тест 1:
```bash
kubectl run test-front-end --rm -i -t --image=alpine --labels role=front-end -- sh
```

Внутри контейнера:

```bash
wget -qO- --timeout=2 http://back-end-app 
# Сработало: Thank you for using nginx.
wget -qO- --timeout=2 http://admin-back-end-app
# Не сработало: wget: download timed out
```

Тест 2:
```bash
kubectl run test-admin-front-end --rm -i -t --image=alpine --labels role=admin-front-end -- sh
```

```bash
wget -qO- --timeout=2 http://back-end-app 
# Не сработало: wget: download timed out

wget -qO- --timeout=2 http://admin-back-end-app
# Сработало: Thank you for using nginx.
```