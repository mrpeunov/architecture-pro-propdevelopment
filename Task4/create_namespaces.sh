for namespace in client-mart tenant-core accounting; do
  kubectl get ns "$namespace" >/dev/null 2>&1 || kubectl create namespace "$namespace"
  echo "✅ NameSpace: $namespace создан"
done
kubectl get ns
