# Bootstrap Configurations

Bu dizin, farklı ortamlar için Kubernetes platform bileşenlerinin bootstrap konfigürasyonlarını içerir.

## Ortamlar

### Test
- **Amaç**: Geliştirme ve test ortamı
- **Özellikler**: Minimal kaynak kullanımı, tek replica
- **Dizin**: `bootstrap/test/`

### PreProd
- **Amaç**: Production öncesi doğrulama ortamı
- **Özellikler**: Orta düzey kaynak, 2-3 replica, HA yapılandırması
- **Dizin**: `bootstrap/preprod/`

### Prod
- **Amaç**: Production ortamı
- **Özellikler**: Yüksek kaynak, 3+ replica, tam HA, monitoring ve alerting
- **Dizin**: `bootstrap/prod/`

## Bileşenler

1. **ArgoCD**: GitOps CD aracı
2. **Rancher**: Kubernetes yönetim platformu
3. **Cattle Monitoring**: Prometheus, Grafana, Alertmanager stack'i
4. **External Secrets**: Secret yönetimi için namespace

## Güvenlik

### Secret Yönetimi
Tüm hassas veriler External Secrets Operator ile yönetilmektedir:

- Test: `<path:secret/data/[component]-test#[key]>` formatı
- PreProd: `<path:secret/data/[component]-preprod#[key]>` formatı  
- Prod: `<path:secret/data/[component]-prod#[key]>` formatı

### Güvenlik İyileştirmeleri
✅ Tüm hardcoded şifreler kaldırıldı
✅ Slack webhook URL'leri secret olarak saklanıyor
✅ Grafana admin şifreleri güvenli referanslarla değiştirildi
✅ ArgoCD admin şifreleri External Secrets ile yönetiliyor
✅ Production'da OAuth/OIDC entegrasyonu
✅ Database credential'ları güvenli şekilde saklanıyor

### Secret Template
`secrets-template.yaml` dosyası, gerekli tüm secret'ların şablonunu içerir.
Bu dosya sadece referans amaçlıdır, gerçek değerler GCP Secret Manager'da saklanmalıdır.

## Kullanım

1. External Secrets Operator kurulumu
2. GCP Secret Manager'da gerekli secret'ların oluşturulması
3. ArgoCD ile bootstrap uygulamalarının deploy edilmesi

```bash
# Test ortamı için
kubectl apply -f bootstrap/test/

# PreProd ortamı için
kubectl apply -f bootstrap/preprod/

# Prod ortamı için
kubectl apply -f bootstrap/prod/
```

## Önemli Notlar

- **ASLA** gerçek şifreleri Git'e commit etmeyin
- Secret rotation politikası uygulanmalı
- Audit logları aktif edilmeli
- Network politikaları tanımlanmalı
- RBAC kuralları minimize edilmeli