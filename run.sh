(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg9" ]; then
  [ -d devops-pg9 ] || git clone https://github.com/Pranav-Hathwar/devops-pg9.git
  cd devops-pg9
fi
k() { minikube kubectl -- "$@"; }
minikube status >/dev/null 2>&1 || minikube start --driver=docker
minikube status
k apply -f namespaces.yaml
k apply -f pods.yaml
k wait -n dev --for=condition=Ready pod/frontend-pod pod/backend-pod --timeout=300s
k wait -n prod --for=condition=Ready pod/frontend-pod pod/backend-pod --timeout=300s
echo "Pods in dev:"
k get pods -n dev --show-labels
echo "Pods in prod:"
k get pods -n prod --show-labels
echo "Frontend pods in dev:"
k get pods -n dev -l app=frontend
echo "Backend pods in prod:"
k get pods -n prod -l app=backend
echo "Remove them with: minikube kubectl -- delete -f pods.yaml"
)
