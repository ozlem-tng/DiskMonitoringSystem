# Disk Monitoring System

Windows işletim sistemleri için PowerShell ile geliştirilmiş bir disk izleme ve otomasyon uygulamasıdır.

## Projenin Amacı

Disk alanının zaman içerisinde azalması, uygulamaların ve sistem hizmetlerinin çalışmasını olumsuz etkileyebilir.

Bu proje, disk doluluk oranını takip etmek, disk alanını tüketen klasörleri belirlemek ve depolama sorunlarının erken tespit edilmesini sağlamak amacıyla geliştirilmiştir.

## Projenin Özellikleri

| Özellik | Açıklama |
|---|---|
| Disk izleme | Toplam, kullanılan ve boş disk alanını hesaplar. |
| Uyarı sistemi | Disk doluluk oranına göre uyarı verir. |
| Klasör analizi | Klasör boyutlarını ve dosya sayılarını hesaplar. |
| Büyüme analizi | Büyüyen, küçülen, yeni ve kaybolan klasörleri tespit eder. |
| CSV raporlama | Ölçüm sonuçlarını saklar ve geçmiş verilerle karşılaştırır. |
| Log yönetimi | İşlemleri ve hataları kayıt altına alır. |
| Otomatik temizleme | Eski raporları ve arşivlenmiş logları temizler. |
| Hata yönetimi | Çalışma sırasında oluşan hataları yakalar. |
| Mutex | Merkezi scriptin eş zamanlı çalışmasını engeller. |
| Task Scheduler | Belirli aralıklarla otomatik izleme sağlar. |

## Kullanılan Teknolojiler

- PowerShell 5.1
- .NET Framework
- Windows Task Scheduler
- CSV
- Git ve GitHub

## Proje Dosyaları

| Dosya | Görevi |
|---|---|
| `monitor.ps1` | Disk kullanımını ölçer. |
| `folder-analysis.ps1` | Klasör boyutlarını hesaplar. |
| `history-analysis.ps1` | Geçmiş disk ölçümlerini karşılaştırır. |
| `folder-growth-analysis.ps1` | Klasör boyutlarındaki değişimleri belirler. |
| `logger.ps1` | Log işlemlerini yönetir. |
| `report-retention.ps1` | Eski raporları temizler. |
| `run-monitoring.ps1` | Tüm işlemleri merkezi olarak çalıştırır. |
| `install-scheduler.ps1` | Zamanlanmış görev oluşturur. |
| `uninstall-scheduler.ps1` | Zamanlanmış görevi kaldırır. |

## Disk Uyarı Seviyeleri

| Doluluk oranı | Durum |
|---|---|
| %80'in altında | NORMAL |
| %80 – %90'ın altında | WARNING |
| %90 ve üzeri | CRITICAL |

## Örnek Klasör Büyüme Analizi

| Klasör | Önceki boyut | Güncel boyut | Değişim | Durum |
|---|---:|---:|---:|---|
| Logs | 5 MB | 15 MB | +10 MB | GROWING |
| Backups | 20 MB | 10 MB | -10 MB | SHRINKING |
| Projects | 50 MB | 50 MB | 0 MB | UNCHANGED |

## Kurulum ve Kullanım

Projeyi indirmek için:

```powershell
git clone https://github.com/ozlem-tng/DiskMonitoringSystem.git
cd DiskMonitoringSystem
```

Tüm sistemi çalıştırmak için:

```powershell
.\run-monitoring.ps1
```

Belirli bir dizini analiz etmek için:

```powershell
.\run-monitoring.ps1 -path "C:\Users" -diskName C -top 10
```

Saatlik otomatik izleme görevi oluşturmak için:

```powershell
.\install-scheduler.ps1 -path "C:\Users" -intervalHours 1
```

Otomatik görevi kaldırmak için:

```powershell
.\uninstall-scheduler.ps1
```

İlk kullanımda küçük bir test dizininin seçilmesi önerilir.

## Raporlama ve Log Yönetimi

Ölçüm sonuçları `reports/`, uygulama logları ise `logs/` klasöründe saklanır.

| Ayar | Değer |
|---|---|
| Log arşivleme eşiği | 5 MiB |
| Log saklama süresi | 30 gün |
| CSV saklama süresi | 30 gün |

## Test ve Sınırlamalar

Proje Windows 11 üzerinde geliştirilmiş ve test edilmiştir. Görev Zamanlayıcı üzerinden manuel çalıştırma başarıyla doğrulanmıştır.

Saatlik otomatik tetikleme, yeni görev kurulumu ve Windows Server uyumluluğu ek doğrulama gerektirmektedir. Erişim yetkisi olmayan klasörlerde ölçümler eksik olabilir.

## Kazanılan Deneyimler

Bu proje; sistem yönetimi, teknik destek, PowerShell scripting, Windows otomasyonu, disk analizi, hata yönetimi ve loglama konularında uygulamalı deneyim kazanmak amacıyla geliştirilmiştir.

## Geliştirici

**Özlem Tunğ — Bilgisayar Mühendisi**

GitHub: https://github.com/ozlem-tng

**Sürüm:** v1.0.0