# Защита доступа к кластеру Kubernetes

## Роли в k8s

| Роль      | Права роли                                                                                       | Группы пользователей |
|-----------|--------------------------------------------------------------------------------------------------|----------------------|
| viewer    | В конкретном namespace: Просмотр ресурсов (кроме secrets)                                        | junior, qa           |
| editor    | В конкретном namespace: Просмотр и редактирование ресурсов, просмотр и редактирование секретов;  | dev                  |
| admin-cr  | Полные права на все ресурсы                                                                      | devops, secops       |

## Связь ролей и namespaces

Есть 3 namespace:
- client-mart 
- tenant-core 
- accounting

Есть 3 роли у каждой из которых есть некоторый набор групп.

Для каждой группы и namespace создаётся RoleBinding, что позволяет, например, назначать qa, который будет иметь доступ
только к namespace client-mart.

## Инструкция по запуску

Шаг 1. Запустить minikube

```bash
minikube start --vm-driver=docker
```

Шаг 2. Создать namespaces

```bash
./create_namespaces.sh
```

Шаг 3. Создайте роли

```bash
kubectl apply -f roles.yaml
```

Шаг 4. Привяжите роли к группам пользователей

```bash
kubectl apply -f bindings.yaml
```

Шаг 5. Создайте пользователей

```bash
./create_users.sh
```