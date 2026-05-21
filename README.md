# AWS Monitoring Projesi

Gerçek bir şirket senaryosu: Web sunucunuz gece çöküyor, siz sabah öğreniyorsunuz.
Bu proje CloudWatch alarmları ve SNS bildirimleri ile bunu önler.

## Senaryo

50 kişilik bir şirketin web sunucusu var. Sistem yöneticisi mesai dışında
sorun olduğunda haberdar olamıyor. Bu altyapı CPU kullanımı %80'i geçince
otomatik olarak e-posta bildirimi gönderiyor.

## Mimari

![Dashboard Screenshot](docs/dashboard.png)

EC2 → CloudWatch → SNS → E-posta

- EC2 üzerindeki CPU metrikleri her 60 saniyede CloudWatch'a gönderilir
- CPU %80'i 2 dakika boyunca geçerse alarm tetiklenir
- SNS topic alarm mesajını e-posta olarak iletir
- CloudWatch Dashboard CPU grafiğini gerçek zamanlı gösterir

## Kullanılan AWS Servisleri

- **EC2** — Amazon Linux 2, t2.micro, nginx web sunucu
- **CloudWatch** — CPU metriği toplama, alarm yönetimi, dashboard
- **SNS** — E-posta bildirim sistemi
- **Security Group** — HTTP (80) ve SSH (22) erişim kontrolü

## Kurulum

### Gereksinimler

- AWS hesabı (Free Tier yeterli)
- Terraform v1.0+
- AWS CLI yapılandırılmış

### Deploy

```bash
git clone https://github.com/kullanici-adin/aws-monitoring.git
cd aws-monitoring/terraform
terraform init
terraform apply -var="alert_email=senin@email.com"
```

### Chaos Test (Alarmı Tetikle)

EC2'ye bağlan ve CPU yükle:

```bash
sudo yum install -y stress-ng
stress-ng --cpu 4 --timeout 180s
```

2 dakika içinde e-posta bildirimi gelir.

### Temizlik

```bash
terraform destroy -var="alert_email=senin@email.com"
```

## Tahmini Maliyet

AWS Free Tier kapsamında **aylık $0**.
Free Tier süresi dolduysa yaklaşık **aylık $8-10**.

## Öğrendiklerim

- Terraform ile Infrastructure as Code (IaC) temelleri
- AWS IAM kullanıcı ve yetki yönetimi
- CloudWatch metrik ve alarm yapılandırması
- SNS ile bildirim sistemi kurulumu
- Amazon Linux 2'de nginx kurulumu (`amazon-linux-extras` kullanımı)
- Security Group ile ağ erişim kontrolü

## Bilinen Limitasyonlar

- SSH için key pair tanımlanmadı (production'da zorunlu)
- Tek AZ kullanıldı (yüksek erişilebilirlik yok)
- HTTPS desteği yok (SSL sertifikası eklenmeli)
- RAM ve disk metrikleri için CloudWatch Agent kurulumu gerekiyor

## Sonraki Adımlar

- [ ] Auto Scaling Group ekle
- [ ] HTTPS + SSL sertifikası
- [ ] RAM ve disk alarm
- [ ] Multi-AZ yapılandırma
