

USERS_DIR="./users"


create_user() {
  # Пример вызова: create_user username group1,group2,group3

  local USER=$1

  # === Формируем subj ===
  IFS=',' read -r -a GROUPS <<< "$2"
  SUBJ="/CN=${USER}"
  for group in "${GROUPS[@]}"; do
    SUBJ="${SUBJ}/O=${group}"
  done

  WORKDIR="$USERS_DIR/$USER"

  KEY_FILE="$WORKDIR/$USER-key.key"
  CRT_FILE="$WORKDIR/$USER-crt.crt"
  CSR_FILE="$WORKDIR/$USER-csr.csr"

  # === Создание директории для юзера ===
  mkdir -p "$WORKDIR"

  # === Генерация приватного ключа ===
  openssl genrsa -out "${KEY_FILE}" 2048

  # === Генерация CSR с указанием группы ===
  openssl req -new -key "$KEY_FILE" \
          -out "$CSR_FILE" \
          -subj "$SUBJ"

  # === Подпись сертификата ===
  openssl x509 -req -in "$CSR_FILE" \
          -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key \
          -CAcreateserial -out "$CRT_FILE" -days 365

  # === Добавляем в kubeconfig ===
  kubectl config set-credentials "$USER" \
          --client-certificate="$CRT_FILE" \
          --client-key="$KEY_FILE"

  # === Создаём контекст ===
  kubectl config set-context "$USER-context" \
    --cluster=minikube \
    --user="$USER"

  echo "✅ Пользователь $USER (группы: $2) создан и добавлен в kubeconfig."
}

# Джон - Тестировщик в командах витрины продаж и витрины собственников
create_user john qa-client-mart,qa-tenant-core

# Джейкоб - Джун в команде бухгалтерии
create_user jacob junior-accounting

# Джек - Разработчик в команде витрины продаж
create_user jack dev-client-mart

# Джеймс - Тех лид разработки
create_user james dev-client-mart,dev-tenant-core,dev-accounting

# Джексон - Devops и Secops компании
create_user jackson devops,secops