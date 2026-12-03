# Analiz Bulguları ve İş Önerileri

Bu rapor [`sql/`](../sql) klasöründeki 5 analizin sonuçlarını özetler.
Ciro = teslim edilmiş siparişlerin ödeme tutarı (BRL). Analiz dönemi: 2017-01 – 2018-08.

---

## 1. Aylık trendler — [`01_aylik_trendler.sql`](../sql/01_aylik_trendler.sql)

| Dönem | Ciro (BRL) |
|---|---|
| 2017 Ocak–Ağustos | 3,47 milyon |
| 2018 Ocak–Ağustos | 8,45 milyon (**+%143**) |

- Şirket 2017 boyunca hızla büyüdü; aylık ciro 128 bin BRL'den 1,15 milyon BRL'ye çıktı.
- **Kasım 2017'de %54'lük sıçrama** var (Black Friday). Yılın en yüksek ayı.
- **2018'de büyüme durdu:** Aylık ciro 1,0–1,1 milyon BRL bandında yatay seyrediyor.
- Ortalama sepet tutarı tüm dönem boyunca 146–170 BRL arasında sabit; büyüme sepet
  büyüklüğünden değil, sipariş sayısından geliyor.

**Öneri:** Büyüme yeni müşteri kazanımıyla sınırlanmış durumda (bkz. Analiz 3). Büyümeyi
yeniden başlatmak için mevcut müşterilerden tekrar satın alma sağlanmalı.

---

## 2. RFM müşteri segmentasyonu — [`02_rfm_segmentasyonu.sql`](../sql/02_rfm_segmentasyonu.sql)

| Segment | Müşteri | Müşteri % | Ciro % | Ort. harcama (BRL) |
|---|---|---|---|---|
| Şampiyonlar (2+ sipariş, yakın zamanda) | 1.201 | 1,3 | 2,5 | 323 |
| Sadık müşteriler (2+ sipariş) | 1.600 | 1,7 | 3,1 | 298 |
| Yeni ve yüksek değerli | 14.404 | 15,4 | 28,2 | 302 |
| Yeni müşteriler | 21.737 | 23,3 | 10,3 | 73 |
| **Kaybedilmek üzere (değerli)** | **13.786** | **14,8** | **27,5** | **308** |
| Uykuda | 18.063 | 19,3 | 17,7 | 152 |
| Kaybedilmiş | 22.566 | 24,2 | 10,6 | 73 |

- Müşterilerin yalnızca **%3'ü** birden fazla sipariş vermiş.
- **"Kaybedilmek üzere"** segmenti cironun **%27,5'ini** oluşturuyor: Bu müşteriler çok
  harcamış ama ortalama 394 gündür alışveriş yapmamış.
- **"Yeni ve yüksek değerli"** müşteriler cironun %28'ini getiriyor; ikinci siparişe
  dönüştürülmeleri en büyük fırsat.

**Öneri:**
- *Kaybedilmek üzere* segmentine kişiselleştirilmiş geri kazanım kampanyası (indirim kuponu, e-posta).
- *Yeni ve yüksek değerli* segmentine ilk siparişten 30-60 gün sonra ikinci sipariş teşviki.

---

## 3. Cohort (müşteri tutma) analizi — [`03_cohort_analizi.sql`](../sql/03_cohort_analizi.sql)

- İlk alışverişten sonraki ay geri gelen müşteri oranı **%0,2 – %0,7** arasında.
- 2017 cohort'larında müşterilerin yalnızca **%2–3'ü** ilk 12 ay içinde ikinci kez alışveriş yapmış.
- Kasım 2017 (Black Friday) cohort'u en büyük cohort (7.061 yeni müşteri) ama geri dönüş
  oranı (%1,9) ortalamanın altında: Kampanyayla gelen müşteriler sadık kalmıyor.

**Öneri:** Elde tutma (retention) oranı e-ticaret için çok düşük. Sadakat programı ve
satın alma sonrası iletişim (ör. ilgili ürün önerisi) öncelikli olmalı. Kampanya
dönemlerinde kazanılan müşteriler için ayrı bir takip akışı kurulmalı.

---

## 4. Teslimat ve memnuniyet — [`04_teslimat_ve_memnuniyet.sql`](../sql/04_teslimat_ve_memnuniyet.sql)

| Teslimat durumu | Sipariş | Ort. puan | Kötü yorum (1-2) % |
|---|---|---|---|
| 10+ gün erken | 61.523 | 4,32 | 8,9 |
| Zamanında | 27.920 | 4,22 | 10,1 |
| 1-3 gün geç | 1.852 | 3,29 | 32,1 |
| 4-7 gün geç | 1.748 | 2,10 | 67,7 |
| 7+ gün geç | 2.781 | 1,70 | 79,3 |

- **1-3 günlük gecikme bile** kötü yorum oranını üçe katlıyor.
- 7 günden fazla geciken siparişlerin **%79'u** kötü yorum alıyor.
- Bölgesel fark büyük: **São Paulo (SP)** ortalama 8,8 günde teslim ediliyor, geç teslim oranı %4,5.
  Kuzeydoğu eyaletlerinde (**MA, CE, BA**) teslimat 19-22 gün sürüyor ve geç teslim oranı %12-17.

**Öneri:**
- Kuzeydoğu bölgesi için bölgesel depo veya farklı kargo firmasıyla anlaşma değerlendirilmeli.
- Tahmini teslim tarihleri bu bölgeler için daha gerçekçi verilmeli.
- Gecikme riski olan siparişlerde müşteriye proaktif bilgilendirme yapılmalı.

---

## 5. Kategori performansı — [`05_kategori_performansi.sql`](../sql/05_kategori_performansi.sql)

- En çok ciro getiren kategoriler: **sağlık-güzellik** (%9,3), **saat-hediye** (%8,8),
  **ev tekstili** (%7,7), **spor** (%7,2), **bilgisayar aksesuarları** (%6,7).
- İlk 5 kategori cironun **%40'ını**, ilk 15 kategori **%76'sını** oluşturuyor.
- Saat-hediye kategorisi daha az siparişle ikinci sırada: Ortalama fiyatı (199 BRL) en yüksek.

**Öneri:** Pazarlama bütçesi ilk 5 kategoriye odaklanmalı. Yüksek fiyatlı saat-hediye
kategorisi, özel günlerde (Sevgililer Günü, Black Friday) öne çıkarılmalı.
