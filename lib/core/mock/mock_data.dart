class MockData {
  static const String homeJson = '''
  {
    "status": true,
    "message": "Success",
    "data": {
      "banners": [
        {
          "id": 1,
          "image": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=800&q=80",
          "url": "#"
        }
      ],
      "promotion_banners": [],
      "categories": [
        {
          "id": 1,
          "name": "لحم ضأن",
          "slug": "lamb",
          "image_url": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=200&q=80",
          "sub_categories": []
        },
        {
          "id": 2,
          "name": "لحم بقري",
          "slug": "beef",
          "image_url": "https://images.unsplash.com/photo-1588168333986-5078d3ae3976?auto=format&fit=crop&w=200&q=80",
          "sub_categories": []
        },
        {
          "id": 3,
          "name": "دجاج",
          "slug": "chicken",
          "image_url": "https://images.unsplash.com/photo-1587593810167-a84920ea0781?auto=format&fit=crop&w=200&q=80",
          "sub_categories": []
        }
      ],
      "featured_stores": [
        {
          "id": 1,
          "name": "متجر درر البيان",
          "slug": "durar-albayan",
          "logo_url": "https://ui-avatars.com/api/?name=Drr&background=random"
        }
      ]
    }
  }
  ''';

  static const String productsJson = '''
  {
    "status": true,
    "message": "Success",
    "data": {
      "current_page": 1,
      "last_page": 1,
      "per_page": 15,
      "total": 2,
      "data": [
        {
          "id": 1,
          "shop_id": 1,
          "category_id": 1,
          "category_name": "لحم ضأن",
          "name": "غنم نعيمي كشميري",
          "slug": "ghanam-naimi-kashmiri",
          "cover": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=800&q=80",
          "description": "لحم غنم نعيمي طازج مذبوح يوميا وفق الشريعة الإسلامية.",
          "price": "60",
          "discount_percentage": "0",
          "views": 150,
          "is_active": true,
          "status": "active",
          "is_available": true,
          "is_latest": true,
          "availability_message": "متاح للتوصيل الفوري",
          "is_favorite": false,
          "is_in_cart": false,
          "avg_rating": "4.5",
          "shop": {
            "id": 1,
            "name": "متجر درر البيان",
            "slug": "durar-albayan",
            "logo_url": ""
          }
        },
        {
          "id": 2,
          "shop_id": 1,
          "category_id": 2,
          "category_name": "لحم بقري",
          "name": "ستيك تندرلوين بقري",
          "slug": "beef-tenderloin-steak",
          "cover": "https://images.unsplash.com/photo-1588168333986-5078d3ae3976?auto=format&fit=crop&w=800&q=80",
          "description": "أجود قطع التندرلوين البقري الطازجة لتحضير ألذ ستيك.",
          "price": "95",
          "discount_percentage": "0",
          "views": 200,
          "is_active": true,
          "status": "active",
          "is_available": true,
          "is_latest": true,
          "availability_message": "متاح للتوصيل الفوري",
          "is_favorite": false,
          "is_in_cart": false,
          "avg_rating": "5.0",
          "shop": {
            "id": 1,
            "name": "متجر درر البيان",
            "slug": "durar-albayan",
            "logo_url": ""
          }
        }
      ]
    }
  }
  ''';

  static const String productDetailsJson = '''
  {
    "status": true,
    "message": "Success",
    "data": {
      "id": 1,
      "name": "غنم نعيمي كشميري",
      "slug": "ghanam-naimi-kashmiri",
      "cover": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=800&q=80",
      "description": "لحم غنم نعيمي كشميري يتميز بجودته وطراوته، يأتيكم طازجاً.",
      "price": "60",
      "views": 1500,
      "is_available": true,
      "availability_message": "جاهز للتوصيل السريع",
      "avg_rating": 4.8,
      "is_favorite": false,
      "is_in_cart": false,
      "shop": {
        "name": "متجر درر البيان",
        "slug": "durar-albayan",
        "logo_url": ""
      },
      "category": {
        "id": 1,
        "name": "لحم ضأن",
        "slug": "lamb"
      },
      "general_images": [
        {
          "image": {
            "id": 1,
            "url": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=800&q=80",
            "sort_order": 1
          }
        }
      ],
      "colors": [
        {
          "color": {
            "id": 1,
            "name": "كتف ضأن",
            "code": "#FFFFFF",
            "images": [
              {
                "image": {
                  "id": 1,
                  "url": "https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=400&q=80",
                  "sort_order": 1
                }
              }
            ],
            "sizes": [
              {
                "size": {
                  "size_id": 1,
                  "name": "مكعبات",
                  "price": "60",
                  "stock": 50
                }
              },
              {
                "size": {
                  "size_id": 2,
                  "name": "قطعة كاملة",
                  "price": "55",
                  "stock": 20
                }
              }
            ]
          }
        },
        {
          "color": {
            "id": 2,
            "name": "فخذ ضأن",
            "code": "#E0E0E0",
            "images": [
              {
                "image": {
                  "id": 2,
                  "url": "https://images.unsplash.com/photo-1588168333986-5078d3ae3976?auto=format&fit=crop&w=400&q=80",
                  "sort_order": 1
                }
              }
            ],
            "sizes": [
              {
                "size": {
                  "size_id": 3,
                  "name": "مكعبات",
                  "price": "65",
                  "stock": 40
                }
              },
              {
                "size": {
                  "size_id": 4,
                  "name": "قطعة كاملة",
                  "price": "60",
                  "stock": 15
                }
              }
            ]
          }
        }
      ],
      "product_evaluations": []
    }
  }
  ''';
}
