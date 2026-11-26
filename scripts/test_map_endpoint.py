import urllib.request
import json

url = 'https://www.goroadik.com/map/branches'
req = urllib.request.Request(url, headers={'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'})
try:
    with urllib.request.urlopen(req) as resp:
        data = json.loads(resp.read().decode('utf-8'))
        print("GET /map/branches Status:", resp.status)
        print("Type:", data.get('type'))
        features = data.get('features', [])
        print("Features count:", len(features))
        if features:
            print("First feature properties keys:", features[0]['properties'].keys())
except Exception as e:
    print("Error:", e)

# Test with filters
for query in ['?category=maintenance-repair', '?city=cairo', '?near=1&lat=30.0444&lng=31.2357']:
    try:
        req_q = urllib.request.Request(url + query, headers={'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req_q) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            print(f"Query {query}: {len(data.get('features', []))} features")
    except Exception as e:
        print(f"Query {query} error:", e)
