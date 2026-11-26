import urllib.request

url = 'https://www.goroadik.com/map'
req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
with urllib.request.urlopen(req) as resp:
    html = resp.read().decode('utf-8')

print(html[116500:124000])
