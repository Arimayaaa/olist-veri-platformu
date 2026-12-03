# Power BI Dashboard Rehberi

Bu rehber, PostgreSQL'deki `marts` tablolarından 3 sayfalık bir dashboard'u adım adım kurar.
Menü adları Türkçe arayüze göre yazılmıştır; parantez içinde İngilizce karşılıkları vardır.

**Başlamadan önce:** Docker Desktop açık ve `olist_postgres` konteyneri çalışıyor olmalı.

```powershell
docker compose up -d
```

---

## Adım 1 — Veritabanına bağlan

1. Power BI Desktop'ı aç → **Boş rapor** (Blank report).
2. **Giriş → Veri al → Diğer...** (Home → Get data → More...) → **PostgreSQL veritabanı** → **Bağlan**.
3. Doldur:
   - **Sunucu (Server):** `localhost:5432`
   - **Veritabanı (Database):** `olist`
   - **Veri Bağlantısı Modu:** **İçeri Aktar** (Import)
4. Kimlik bilgileri penceresinde soldan **Veritabanı** (Database) sekmesini seç:
   - **Kullanıcı adı:** `olist`
   - **Parola:** proje klasöründeki `.env` dosyasını Not Defteri ile aç, `POSTGRES_PASSWORD=` satırındaki değeri kopyala.
5. "Şifreli bağlantı desteklenmiyor" uyarısı çıkarsa **Tamam** de (veritabanı kendi bilgisayarında olduğu için sorun değil).

## Adım 2 — Tabloları seç

Gezgin (Navigator) penceresinde **sadece `marts` ile başlayan** şu 8 tabloyu işaretle:

| Tablo | İçerik |
|---|---|
| `marts.fct_orders` | Siparişler (ana tablo) |
| `marts.fct_order_items` | Sipariş kalemleri |
| `marts.dim_customers` | Müşteriler |
| `marts.dim_products` | Ürünler |
| `marts.dim_sellers` | Satıcılar |
| `marts.dim_date` | Takvim |
| `marts.customer_rfm` | RFM segmentleri |
| `marts.cohort_retention` | Cohort tablosu |

**Yükle** (Load) butonuna bas.

## Adım 3 — Tablo adlarını sadeleştir

Sağdaki **Veri** (Data) bölmesinde tablolar `marts fct_orders` gibi görünür.
Her birine çift tıklayıp baştaki `marts ` kısmını sil → `fct_orders`, `dim_date` vb.
(DAX ölçüleri bu adları kullanır, bu adım önemli.)

## Adım 4 — İlişkileri kur (yıldız şema)

Sol menüden **Model görünümü** (Model view) simgesine tıkla. Power BI bazı ilişkileri kendisi
oluşturmuş olabilir; **yanlış olanları sil** (sağ tık → Sil) ve şu ilişkileri kur.
Bir kolonu sürükleyip diğer tablodaki kolonun üzerine bırakarak ilişki oluşturabilirsin:

| Çoğul taraf (fact) | → | Tekil taraf (dimension) |
|---|---|---|
| `fct_orders[purchase_date]` | → | `dim_date[date_day]` |
| `fct_orders[customer_unique_id]` | → | `dim_customers[customer_unique_id]` |
| `fct_order_items[purchase_date]` | → | `dim_date[date_day]` |
| `fct_order_items[product_id]` | → | `dim_products[product_id]` |
| `fct_order_items[seller_id]` | → | `dim_sellers[seller_id]` |
| `fct_order_items[customer_unique_id]` | → | `dim_customers[customer_unique_id]` |
| `customer_rfm[customer_unique_id]` | → | `dim_customers[customer_unique_id]` (Bire bir / One to one) |

`cohort_retention` tablosu bağımsızdır, ilişki gerekmez.

**Tarih tablosunu işaretle:** `dim_date` tablosuna sağ tıkla → **Tarih tablosu olarak işaretle**
(Mark as date table) → kolon olarak `date_day` seç.

## Adım 5 — Kolon ayarları

- **Segment sıralaması:** Veri bölmesinde `customer_rfm[segment]` kolonunu seç →
  üstte **Kolon araçları → Sütuna göre sırala** (Column tools → Sort by column) → `segment_order`.
- **Cohort sıralaması:** `cohort_retention[cohort_label]` → Sütuna göre sırala → `cohort_month`.

## Adım 6 — Ölçüleri ekle

1. **Giriş → Veri gir** (Enter data) ile boş bir tablo oluştur, adını `_Ölçüler` koy → **Yükle**.
2. `_Ölçüler` tablosunu seçip **Giriş → Yeni ölçü** (New measure) ile
   [`olcumler.dax`](olcumler.dax) dosyasındaki ölçüleri **tek tek** ekle.
3. Biçimlendir (ölçüyü seç → **Ölçü araçları** / Measure tools):
   - `Ciro`, `Ortalama Sepet`, `Ürün Cirosu`, `RFM Ciro`: Ondalık sayı, 0 basamak, binlik ayırıcı açık
   - `Aylık Büyüme %`, `Geç Teslim Oranı`, `Kötü Yorum Oranı`, `Tekrar Eden Müşteri Oranı`: **Yüzde**, 1 basamak
   - `Geri Dönüş Oranı`: **Yüzde**, 2 basamak
   - `Ortalama Puan`, `Ortalama Teslim Süresi (gün)`: Ondalık, 1-2 basamak

> Formül hata verirse virgülleri (`,`) noktalı virgülle (`;`) değiştir veya
> **Dosya → Seçenekler → Bölgesel Ayarlar → DAX ayırıcıları → Standart** seç.

---

## Adım 7 — Sayfaları tasarla

Genel ipuçları: Her sayfanın üstüne bir başlık (Metin kutusu) koy. Renkleri sade tut
(bir ana renk + gri). Görsellerin başlıklarını iş sorusu gibi yaz.

### Sayfa 1 — Genel Bakış

| Görsel | Ayarlar |
|---|---|
| 5 adet **Kart** (Card) | `Ciro`, `Sipariş Sayısı`, `Müşteri Sayısı`, `Ortalama Sepet`, `Ortalama Puan` |
| **Çizgi grafik** — "Aylık ciro trendi" | X ekseni: `dim_date[year_month]` · Y ekseni: `Ciro` |
| **Kümelenmiş çubuk** — "En çok ciro getiren 10 kategori" | Y: `dim_products[category_name]` · X: `Ürün Cirosu` · Filtre: İlk N = 10 |
| **Dilimleyici** (Slicer) | `dim_date[year]` |

Çizgi grafikte 2016 ve 2018-09 sonrası eksik veri olduğu için grafiğe filtre ekle:
**Filtreler** bölmesinde `dim_date[date_day]` → *2017-01-01 ile 2018-08-31 arasında*.

### Sayfa 2 — Müşteri Analizi

| Görsel | Ayarlar |
|---|---|
| **Kart** | `Tekrar Eden Müşteri Oranı` |
| **Kümelenmiş çubuk** — "Segmentlere göre müşteri sayısı" | Y: `customer_rfm[segment]` · X: `RFM Müşteri Sayısı` |
| **Kümelenmiş çubuk** — "Segmentlere göre ciro" | Y: `customer_rfm[segment]` · X: `RFM Ciro` |
| **Matris** — "Cohort: ilk alışverişten sonra geri dönüş oranı" | Satırlar: `cohort_label` · Sütunlar: `month_number` · Değerler: `Geri Dönüş Oranı` |

Matris ayarları:
- Filtre: `month_number` **1 ile 12 arasında** (0. ay her zaman %100 olduğu için gösterme).
- **Koşullu biçimlendirme:** Değerler alanında `Geri Dönüş Oranı`'na sağ tık →
  Koşullu biçimlendirme → **Arka plan rengi** → beyazdan koyu maviye. (Isı haritası görünümü)

### Sayfa 3 — Teslimat ve Memnuniyet

| Görsel | Ayarlar |
|---|---|
| 3 adet **Kart** | `Ortalama Teslim Süresi (gün)`, `Geç Teslim Oranı`, `Kötü Yorum Oranı` |
| **Kümelenmiş sütun** — "Gecikme arttıkça puan düşüyor" | X: `fct_orders[delivery_status]` · Y: `Ortalama Puan` |
| **Kümelenmiş sütun** — "Gecikmeye göre kötü yorum oranı" | X: `fct_orders[delivery_status]` · Y: `Kötü Yorum Oranı` |
| **Kümelenmiş çubuk** — "Eyaletlere göre geç teslim oranı" | Y: `dim_customers[state]` · X: `Geç Teslim Oranı` · Azalan sırala |

İlk iki grafikte boş (blank) teslimat durumunu filtrele.

---

## Adım 8 — Kaydet ve ekran görüntüsü al

1. **Dosya → Farklı kaydet** → proje ana klasörüne `olist_dashboard.pbix`
2. Her sayfanın ekran görüntüsünü al (**Windows + Shift + S**) ve şu adlarla kaydet:
   - `dashboard\ekran_goruntuleri\1_genel_bakis.png`
   - `dashboard\ekran_goruntuleri\2_musteri_analizi.png`
   - `dashboard\ekran_goruntuleri\3_teslimat.png`
3. Bitince haber ver; ekran görüntülerini README'ye ekleyip GitHub'a gönderelim.

---

## Mülakatta anlatabileceğin noktalar

- **Neden Import modu?** Veri küçük (100 bin sipariş) ve statik; Import hızlıdır.
  Canlı ve çok büyük veride DirectQuery tercih edilirdi.
- **Neden ölçüler (measures) ve hesaplanmış kolon değil?** Ölçüler filtrelere göre dinamik hesaplanır
  ve modeli şişirmez.
- **Neden ayrı tarih tablosu?** `DATEADD` gibi zaman zekası (time intelligence) fonksiyonları
  kesintisiz bir tarih tablosu ister.
- **İş mantığı nerede?** Segmentler ve gecikme grupları dbt'de (SQL) tanımlı; Power BI sadece
  görselleştirir. Böylece tanımlar tek bir yerde durur ve test edilir.
