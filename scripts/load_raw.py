"""
Ham veri yükleme scripti (Extract + Load)

Ne yapar?
  data/raw klasöründeki Olist CSV dosyalarını okur ve PostgreSQL'deki
  "raw" şemasına, HİÇ DEĞİŞTİRMEDEN tablo olarak yükler.

Neden veriyi değiştirmeden yüklüyoruz? (Mülakatta sorulabilir!)
  Bu yaklaşıma ELT denir: önce yükle (Load), sonra veritabanı içinde dönüştür
  (Transform). Ham veriyi olduğu gibi saklarsak:
    - Bir hata yaparsak CSV'lere dönmeden baştan dönüştürebiliriz.
    - Verinin kaynaktaki halini her zaman görebiliriz (denetlenebilirlik).
  Temizleme ve tip dönüşümleri sonraki aşamada dbt ile SQL olarak yapılacak.

Çalıştırmak için:
  python scripts/load_raw.py
"""

import os
import sys
import time
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

# Proje kök klasörü (bu dosyanın bir üst klasörü)
PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
RAW_SCHEMA = "raw"

# CSV dosya adı -> veritabanındaki tablo adı
TABLES = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_orders_dataset.csv": "orders",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "product_category_translation",
}


def get_engine():
    """.env dosyasındaki bilgilerle veritabanı bağlantısı oluşturur."""
    load_dotenv(PROJECT_ROOT / ".env")
    user = os.environ["POSTGRES_USER"]
    password = os.environ["POSTGRES_PASSWORD"]
    host = os.environ.get("POSTGRES_HOST", "localhost")
    port = os.environ.get("POSTGRES_PORT", "5432")
    db = os.environ["POSTGRES_DB"]
    url = f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db}"
    return create_engine(url)


def find_files():
    """Her CSV dosyasını data/raw içinde (alt klasörler dahil) bulur.

    Dönen sözlük: CSV adı -> dosyanın tam yolu
    """
    found = {}
    for name in TABLES:
        matches = list(RAW_DATA_DIR.rglob(name))
        if matches:
            found[name] = matches[0]

    missing = [name for name in TABLES if name not in found]
    if missing:
        print("Şu dosyalar data/raw klasöründe bulunamadı:")
        for name in missing:
            print(f"  - {name}")
        print("Kaggle'dan indirdiğin zip dosyasını data/raw içine çıkar.")
        sys.exit(1)
    return found


def load_table(engine, csv_path, table_name):
    """Tek bir CSV dosyasını raw şemasına yükler ve satır sayısını döner."""
    # dtype=str: Tüm kolonları metin olarak okuyoruz. Tip dönüşümü (tarih, sayı)
    # dbt aşamasında, kontrollü şekilde yapılacak.
    df = pd.read_csv(csv_path, dtype=str)

    df.to_sql(
        table_name,
        engine,
        schema=RAW_SCHEMA,
        if_exists="replace",  # Script tekrar çalışırsa tablo baştan oluşturulur
        index=False,
        chunksize=10_000,  # Veriyi 10 binlik parçalar halinde gönderir
        method="multi",
    )
    return len(df)


def main():
    files = find_files()
    engine = get_engine()

    with engine.begin() as conn:
        conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {RAW_SCHEMA}"))

    total_start = time.time()
    for csv_name, table_name in TABLES.items():
        start = time.time()
        rows = load_table(engine, files[csv_name], table_name)
        print(f"{RAW_SCHEMA}.{table_name:<30} {rows:>9,} satır  ({time.time() - start:.1f} sn)")

    print(f"\nTüm tablolar yüklendi. Toplam süre: {time.time() - total_start:.1f} sn")


if __name__ == "__main__":
    main()
