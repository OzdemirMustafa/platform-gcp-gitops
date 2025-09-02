# Platform GCP GitOps

Bu klasör GCP (Google Cloud Platform) üzerinde çalışan GitOps platform bileşenlerini içerir.

## Yapı

```
platform-gcp-gitops/
├── bootstrap/                    # Bootstrap konfigürasyonları
│   ├── app-of-apps/             # App of Apps pattern
│   │   ├── base/                # Temel ArgoCD uygulamaları
│   │   │   ├── argocd.yaml      # ArgoCD uygulaması
│   │   │   ├── cluster-core.yaml # Core cluster bileşenleri
│   │   │   └── cluster-repo-creds.yaml # Repository credentials
│   │   └── overlays/
│   │       └── test/            # Test environment overlay
│   └── initial/                 # İlk bootstrap sırası
│       └── test/                # Test environment bootstrap
│           ├── 00-namespace/    # Namespace'ler
│           ├── 01-argocd/       # ArgoCD kurulumu
│           ├── 02-cluster-core/ # Core bileşenler
│           ├── 03-cluster-repo-creds/ # Repository credentials
│           └── 04-app-of-apps/  # App of Apps
├── components/                  # Bileşen tanımları
│   ├── argocd/                 # ArgoCD konfigürasyonu
│   ├── cluster-core/           # Core cluster bileşenleri
│   │   ├── cattle-monitoring-crd.yaml # Rancher Monitoring CRD
│   │   ├── cattle-monitoring.yaml     # Rancher Monitoring
│   │   ├── rancher.yaml              # Rancher
│   │   ├── metrics-server.yaml       # Metrics Server
│   │   ├── cert-manager.yaml         # Cert Manager
│   │   └── ingress-nginx.yaml        # Ingress Controller
│   ├── cluster-repo-creds/     # Repository credentials
│   └── namespaces/             # Namespace tanımları
```

## ArgoCD Uygulamaları

Resimdeki uygulamalara göre yapılandırılmıştır:

### 1. argocd
- **Namespace**: `argocd`
- **Durum**: `Progressing` ve `Synced`
- **Repository**: `https://argoproj.github.io/argo-helm`
- **Chart**: `argo-cd`
- **Target Revision**: `5.51.6`

### 2. cattle-monitoring
- **Namespace**: `cattle-monitoring-system`
- **Durum**: `Healthy` ve `Synced`
- **Repository**: `https://github.com/rancher/charts.git`
- **Path**: `charts/rancher-monitoring/107.1.0+up69.8.2-rancher1-1/`
- **Target Revision**: `release-v2.12`

### 3. cattle-monitoring-crd
- **Namespace**: `cattle-monitoring-system`
- **Durum**: `Healthy` ve `Synced`
- **Repository**: `https://github.com/rancher/charts.git`
- **Path**: `charts/rancher-monitoring-crd/107.1.0+up69.8.2-rancher1-1/`
- **Target Revision**: `release-v2.12`

### 4. rancher
- **Namespace**: `cattle-system`
- **Durum**: `Healthy` ve `Synced`
- **Repository**: `https://releases.rancher.com/server-charts/stable`
- **Chart**: `rancher`
- **Target Revision**: `2.12.1`

## Kullanım

### Bootstrap

1. İlk bootstrap için:
```bash
kubectl apply -k bootstrap/initial/test/00-namespace
kubectl apply -k bootstrap/initial/test/01-argocd
kubectl apply -k bootstrap/initial/test/02-cluster-core
kubectl apply -k bootstrap/initial/test/03-cluster-repo-creds
kubectl apply -k bootstrap/initial/test/04-app-of-apps
```

2. ArgoCD UI'ya erişim:
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

### Güncellemeler

Tüm uygulamalar ArgoCD tarafından otomatik olarak senkronize edilir. Manuel senkronizasyon için:

```bash
argocd app sync argocd
argocd app sync cluster-core
argocd app sync cluster-repo-creds
```

## Konfigürasyon

### Environment Variables

Konfigürasyon dosyaları environment variable'ları kullanır:

```bash
export GCP_PROJECT_ID="grand-harbor-470517-i5"
export GCP_REGION="europe-west1"
export GCP_ZONE="europe-west1-b"
```

### PATCH_ME Değerleri

Aşağıdaki dosyalarda `PATCH_ME` değerleri gerçek değerlerle değiştirilmelidir:

- `components/cluster-core/base/rancher-monitoring.yaml`
- `components/cluster-repo-creds/base/secret-store.yaml`
- `components/cluster-repo-creds/base/gcr-chart-pull-service-account.yaml`
- `components/cluster-repo-creds/base/gcr-gen.yaml`

## Monitoring

- **Grafana**: Rancher Monitoring ile birlikte gelir
- **Prometheus**: Metrics toplama ve alerting
- **ArgoCD**: GitOps uygulama durumu monitoring
