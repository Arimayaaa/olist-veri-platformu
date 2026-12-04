# Olist E-Ticaret Veri Platformu ve Analizi

Brezilya'nın en büyük pazar yerlerinden Olist'in ~100 bin siparişlik gerçek verisi üzerinde
uçtan uca bir veri projesi: ham verinin veritabanına yüklenmesi, SQL ile modellenmesi,
iş sorularının analizi ve yöneticilere yönelik bir dashboard.

![Genel Bakış](dashboard/ekran_goruntuleri/1_genel_bakis.png)

## Mimari

```
Kaggle CSV  →  Python (yükleme)  →  PostgreSQL: raw  →  dbt (dönüşüm)  →  PostgreSQL: marts  →  Power BI
```

| Katman | Araç | Durum |
|---|---|---|
| Veri yükleme (Extract & Load) | Python, pandas, SQLAlchemy | ✅ |
| Veritabanı | PostgreSQL 16 (Docker) | ✅ |
| Dönüşüm ve modelleme (yıldız şema) | dbt (15 model, 41 veri testi) | ✅ |
| Analiz (trend, RFM, cohort, teslimat, kategori) | SQL | ✅ |
| Dashboard (3 sayfa, 15 DAX ölçüsü) | Power BI | ✅ |

## Cevaplanacak iş soruları

1. Aylık ciro ve sipariş sayısı nasıl değişiyor? Mevsimsellik var mı?
2. Müşteriler RFM analizine göre hangi segmentlere ayrılıyor?
3. Müşteriler ilk alışverişten sonra geri geliyor mu? (Cohort analizi)
4. Teslimat gecikmesi müşteri yorum puanını nasıl etkiliyor?
5. Hangi ürün kategorileri ve eyaletler en çok ciro getiriyor?

## Veri modeli

dbt ile iki katman kurulmuştur:

- **staging** (view): Ham tabloların temizlenmiş hali. Tip dönüşümleri (metin → tarih/sayı),
  kolon adı düzeltmeleri ve tekrar eden yorumların ayıklanması burada yapılır.
- **marts** (tablo): Analiz ve Power BI için yıldız şema.

| Tablo | Tür | Satır başına | Satır sayısı |
|---|---|---|---|
| `fct_orders` | Olay (fact) | Bir sipariş: tutar, ödeme, teslimat süresi, gecikme, yorum puanı | 99.441 |
| `fct_order_items` | Olay (fact) | Siparişteki bir ürün | 112.650 |
| `dim_customers` | Boyut | Bir gerçek müşteri (`customer_unique_id`) | 96.096 |
| `dim_products` | Boyut | Bir ürün ve kategorisi | 32.951 |
| `dim_sellers` | Boyut | Bir satıcı | 3.095 |
| `dim_date` | Boyut | Bir takvim günü | 1.096 |
| `customer_rfm` | Analiz | Bir müşterinin RFM skorları ve segmenti | 93.357 |
| `cohort_retention` | Analiz | Bir cohort x ay için geri dönüş oranı | 207 |

### Veri kalitesi notları
- Olist her siparişe yeni bir `customer_id` verir; gerçek müşteri `customer_unique_id` ile belirlenir.
  Bu yüzden müşteri analizleri `customer_unique_id` üzerinden yapılır.
- Bazı siparişlerin birden fazla yorumu vardır; her sipariş için en son cevaplanan yorum tutulur.
- 2016 verisi eksiktir (yalnızca 329 sipariş); zaman serisi analizlerinde 2017 başı esas alınır.
- 249 siparişte (%0,25) ödenen tutar, ürün + kargo toplamından 1 BRL'den fazla sapıyor
  (`assert_payment_matches_order_total` testi uyarı olarak raporlar).

## Öne çıkan bulgular

Detaylı sonuçlar ve iş önerileri: **[docs/analiz_bulgulari.md](docs/analiz_bulgulari.md)**

1. **Büyüme 2018'de durdu.** Ciro 2018'in ilk 8 ayında bir önceki yılın aynı dönemine göre
   %143 arttı, ancak aylık ciro 2018 boyunca 1,0–1,1 milyon BRL'de yatay seyretti.
2. **Müşteriler geri gelmiyor.** Müşterilerin yalnızca %3'ü ikinci kez alışveriş yapıyor;
   ilk alışverişten sonraki ay geri dönüş oranı %1'in altında.
3. **Cironun %27,5'i "kaybedilmek üzere" olan müşterilerden geliyor.** Bu değerli müşteriler
   ortalama 394 gündür alışveriş yapmamış; geri kazanım kampanyası için en büyük fırsat.
4. **Küçük bir gecikme bile memnuniyeti çökertiyor.** 1-3 günlük gecikmede kötü yorum oranı
   %10'dan %32'ye, 7+ günlük gecikmede %79'a çıkıyor.
5. **Kuzeydoğu'da lojistik sorunu var.** São Paulo'da teslimat 8,8 gün ve geç teslim oranı %4,5;
   MA, CE ve BA eyaletlerinde teslimat 19-22 gün ve geç teslim oranı %12-17.

## Dashboard

Power BI raporu [`olist_dashboard.pbix`](olist_dashboard.pbix) dosyasındadır. Rapor, PostgreSQL'deki
`marts` şemasına bağlanır ve yıldız şema ilişkileriyle 15 DAX ölçüsü kullanır
([ölçüler](dashboard/olcumler.dax), [kurulum rehberi](dashboard/POWERBI_REHBERI.md)).

### 1. Genel Bakış
Temel göstergeler, aylık ciro trendi (Kasım 2017 Black Friday zirvesi ve 2018'deki durgunluk)
ve en çok ciro getiren 10 kategori. Yıl filtresiyle tüm sayfa filtrelenebilir.

![Genel Bakış](dashboard/ekran_goruntuleri/1_genel_bakis.png)

### 2. Müşteri Analizi
RFM segmentlerine göre müşteri sayısı ve ciro dağılımı; cohort ısı haritası, ilk alışverişten
sonraki 12 ay boyunca geri dönen müşteri oranını gösterir.

![Müşteri Analizi](dashboard/ekran_goruntuleri/2_musteri_analizi.png)

### 3. Teslimat ve Memnuniyet
Gecikme süresine göre ortalama yorum puanı ve eyaletlere göre geç teslim oranı.

![Teslimat ve Memnuniyet](dashboard/ekran_goruntuleri/3_teslimat.png)

## Kurulum

Gereksinimler: Python 3.12, Docker Desktop

```powershell
# 1. Ortam değişkenleri
copy .env.example .env      # ardından .env içindeki şifreyi değiştir

# 2. Veritabanını başlat
docker compose up -d

# 3. Python ortamı
py -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

# 4. Veriyi indir: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
#    zip içindeki CSV'leri data/raw klasörüne çıkar

# 5. Ham veriyi yükle
python scripts/load_raw.py

# 6. dbt modellerini oluştur ve testleri çalıştır
dotenv run -- dbt build

# 7. Analiz sorgularını çalıştır (ör. RFM)
Get-Content sql\02_rfm_segmentasyonu.sql | docker exec -i olist_postgres psql -U olist -d olist

# 8. Dashboard: olist_dashboard.pbix dosyasını Power BI Desktop ile aç
#    (veritabanı şifresi istenirse .env dosyasındaki POSTGRES_PASSWORD değerini gir)

# (İsteğe bağlı) dbt dokümantasyonunu ve veri akış şemasını tarayıcıda aç
dotenv run -- dbt docs generate
dotenv run -- dbt docs serve
```

## Klasör yapısı

```
├── data/raw/          # Kaggle CSV dosyaları (GitHub'a yüklenmez)
├── scripts/           # Python yükleme scriptleri
├── dbt/               # dbt dönüşüm modelleri
├── sql/               # Analiz sorguları (01-05)
├── dashboard/         # DAX ölçüleri, Power BI rehberi ve ekran görüntüleri
├── docs/              # Analiz bulguları
├── olist_dashboard.pbix  # Power BI raporu
└── docker-compose.yml # PostgreSQL
```

## Veri seti

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (CC BY-NC-SA 4.0)

## Geliştiren

Eylül Arı · [github.com/Arimayaaa](https://github.com/Arimayaaa)
