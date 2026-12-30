import re, xml.etree.ElementTree as ET
def parse(path):
    t = open(path, encoding='utf-8-sig', errors='replace').read()
    t = re.sub(r'<!--.*?-->', '', t, flags=re.S)
    t = re.sub(r'&(?!(amp|lt|gt|quot|apos|#\d+);)', '&amp;', t)
    return ET.fromstring(t)
