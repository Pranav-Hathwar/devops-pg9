(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg9" ]; then
  [ -d devops-pg9 ] || git clone https://github.com/Pranav-Hathwar/devops-pg9.git
  cd devops-pg9
fi
command -v docker >/dev/null || {
  sudo apt-get update
  sudo apt-get install -y docker.io
  sudo systemctl enable --now docker
  sudo usermod -aG docker "$USER"
  echo "Docker is installed. Log out, log in again, then run this script again"
  exit 1
}
command -v minikube >/dev/null || {
  curl -Lo /tmp/minikube-linux-amd64 https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
  sudo install /tmp/minikube-linux-amd64 /usr/local/bin/minikube
  rm -f /tmp/minikube-linux-amd64
}
minikube version
k() { minikube kubectl -- "$@"; }
minikube status >/dev/null 2>&1 || minikube start --driver=docker
minikube status
k apply -f namespaces.yaml
until k get serviceaccount default -n dev >/dev/null 2>&1; do sleep 1; done
until k get serviceaccount default -n prod >/dev/null 2>&1; do sleep 1; done
k apply -f pods.yaml
k wait -n dev --for=condition=Ready pod/frontend-pod pod/backend-pod --timeout=300s
k wait -n prod --for=condition=Ready pod/frontend-pod pod/backend-pod --timeout=300s
echo "Pods in dev:"
k get pods -n dev --show-labels
echo "Pods in prod:"
k get pods -n prod --show-labels
echo "Pods in default:"
k get pods
echo "Frontend pods in dev:"
k get pods -n dev -l app=frontend
echo "Backend pods in prod:"
k get pods -n prod -l app=backend
echo "Remove them with: minikube kubectl -- delete -f pods.yaml"
)
