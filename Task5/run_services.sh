
run_service() {
  local SERVICE=$1

  kubectl run "$SERVICE-app" \
          --image=nginx \
          --labels role="$SERVICE" \
          --expose --port 80

  echo "✅ Service: $SERVICE - запущен"
}

run_service front-end
run_service back-end
run_service admin-front-end
run_service admin-back-end

echo "🚢 Поды:"
kubectl get pods --show-labels

echo "🚀 Сервисы:"
kubectl get svc