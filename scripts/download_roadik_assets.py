import os
import urllib.request
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

base_dir = r"D:\android tog\roadik"
cat_dir = os.path.join(base_dir, "assets", "images", "categories")
brand_dir = os.path.join(base_dir, "assets", "images", "brands")

os.makedirs(cat_dir, exist_ok=True)
os.makedirs(brand_dir, exist_ok=True)

categories = [
    {
        "filename": "cat_vehicles.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/209d1805-cd16-47cd-887e-a63df8b15906-1894ff4a-card.webp"
    },
    {
        "filename": "cat_maintenance.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/bd69a66f-b667-4af0-9631-535a4f79ca03-69438f78-card.webp"
    },
    {
        "filename": "cat_roadside.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/cc72d89e-da54-4245-8dfc-3f47c19cbda3-441ac7e2-card.webp"
    },
    {
        "filename": "cat_detailing.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/0cee0ef3-2a03-41f5-818d-e97923c36d32-6ac08e72-card.webp"
    },
    {
        "filename": "cat_tires_batteries.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/4266-6fbf2d66-card.webp"
    },
    {
        "filename": "cat_accessories.webp",
        "url": "https://www.goroadik.com/storage/category/image/2026/09/c/360-f-642155259-wkeirrsoct0vh4w8e7lnetiywgwjcvfc-632a7efc-card.webp"
    }
]

brands = [
    {"name": "تويوتا", "en": "Toyota", "filename": "toyota.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/toyota-logos-brands-logotypes-0-5cd674b5-thumb.webp"},
    {"name": "مرسيدس", "en": "Mercedes", "filename": "mercedes.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/10/c/mercedes-benz-car-logo-brand-png-3-57f42089-thumb.webp"},
    {"name": "بي إم دبليو", "en": "BMW", "filename": "bmw.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/10/c/1-be3563b5-thumb.webp"},
    {"name": "هيونداي", "en": "Hyundai", "filename": "hyundai.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/10/c/3-720a31a0-thumb.webp"},
    {"name": "كيا", "en": "Kia", "filename": "kia.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/shaaar-kya-2560x1440-2-6c807240-thumb.webp"},
    {"name": "شيفروليه", "en": "Chevrolet", "filename": "chevrolet.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/chevrolet-logo-9ab93dd3-thumb.webp"},
    {"name": "ميتسوبيشي", "en": "Mitsubishi", "filename": "mitsubishi.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/mitsubishi-logo-2e4fd3ad-thumb.webp"},
    {"name": "نيسان", "en": "Nissan", "filename": "nissan.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/10/c/2-1861b0b5-thumb.webp"},
    {"name": "شيري", "en": "Chery", "filename": "chery.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/chery-logo-1997-ff0201ce-thumb.webp"},
    {"name": "جيلي", "en": "Geely", "filename": "geely.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/geely-emblem-4d393175-thumb.webp"},
    {"name": "مازدا", "en": "Mazda", "filename": "mazda.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/mazda-logo-402264ce-thumb.webp"},
    {"name": "شانجان", "en": "Changan", "filename": "changan.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/changan-iconsvg-0510443a-thumb.webp"},
    {"name": "جيب", "en": "Jeep", "filename": "jeep.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/jeep-logo-png-seeklogo-75278-e3e274fa-thumb.webp"},
    {"name": "فورد", "en": "Ford", "filename": "ford.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/ford-motor-company-logo-2d3a65bb-thumb.webp"},
    {"name": "بورش", "en": "Porsche", "filename": "porsche.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/porsche-logo-png-seeklogo-168544-850a9f6a-thumb.webp"},
    {"name": "لاند روفر", "en": "Land Rover", "filename": "landrover.webp", "url": "https://www.goroadik.com/storage/vehicle-make/logo/2026/09/c/land-rover-logo-1996-b56aad90-thumb.webp"}
]

headers = {'User-Agent': 'Mozilla/5.0'}

print("Downloading Categories...")
for c in categories:
    dest = os.path.join(cat_dir, c["filename"])
    try:
        req = urllib.request.Request(c["url"], headers=headers)
        with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
            data = r.read()
            with open(dest, 'wb') as f:
                f.write(data)
            print(f"Downloaded: {c['filename']} ({len(data)} bytes)")
    except Exception as e:
        print(f"Failed {c['filename']}: {e}")

print("\nDownloading Car Brands...")
for b in brands:
    dest = os.path.join(brand_dir, b["filename"])
    try:
        req = urllib.request.Request(b["url"], headers=headers)
        with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
            data = r.read()
            with open(dest, 'wb') as f:
                f.write(data)
            print(f"Downloaded: {b['filename']} ({len(data)} bytes)")
    except Exception as e:
        print(f"Failed {b['filename']}: {e}")

print("\nAsset download process finished successfully!")
