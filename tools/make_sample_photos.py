#!/usr/bin/env python3
# Makes the geotagged sample photos (samples/photos) and the ground
# overlay KMZ (samples/overlay.kmz) that the tests and the guide use:
# EXIF GPS blocks written by hand (little- and big-endian), and a KMZ
# with a doc.kml whose GroundOverlay lays a picture over Manila Bay.
#
#   python3 tools/make_sample_photos.py <a JPEG to start from>
#
# Author: Alexius Academia
# Date: 2026-12-01
import struct, sys, zipfile, os

def rational(v, endian):
    return struct.pack(endian + "II", int(round(v * 10000)), 10000)

def dms(v, endian):
    v = abs(v)
    d = int(v); m = int((v - d) * 60); s = (v - d - m / 60) * 3600
    return struct.pack(endian + "II", d, 1) + struct.pack(endian + "II", m, 1) + rational(s, endian)

def exif(lat, lon, alt, direction, taken, big):
    e = ">" if big else "<"
    # IFD0: 2 entries (ExifIFD, GPS IFD) at offset 8.
    ifd0 = 8
    ifd0_size = 2 + 2 * 12 + 4
    exif_ifd = ifd0 + ifd0_size
    exif_size = 2 + 1 * 12 + 4
    taken_at = exif_ifd + exif_size
    taken_b = taken.encode() + b"\0"
    gps = taken_at + len(taken_b)
    n = 7
    gps_size = 2 + n * 12 + 4
    data_at = gps + gps_size
    lat_at = data_at
    lon_at = lat_at + 24
    alt_at = lon_at + 24
    dir_at = alt_at + 8
    out = (b"MM\x00\x2a" if big else b"II\x2a\x00") + struct.pack(e + "I", ifd0)
    out += struct.pack(e + "H", 2)
    out += struct.pack(e + "HHII", 0x8769, 4, 1, exif_ifd)
    out += struct.pack(e + "HHII", 0x8825, 4, 1, gps)
    out += struct.pack(e + "I", 0)
    out += struct.pack(e + "H", 1) + struct.pack(e + "HHII", 0x9003, 2, len(taken_b), taken_at) + struct.pack(e + "I", 0)
    out += taken_b
    def ascii1(tag, ch):
        return struct.pack(e + "HHI", tag, 2, 2) + ch.encode() + b"\0\0\0"
    out += struct.pack(e + "H", n)
    out += ascii1(1, "N" if lat >= 0 else "S")
    out += struct.pack(e + "HHII", 2, 5, 3, lat_at)
    out += ascii1(3, "E" if lon >= 0 else "W")
    out += struct.pack(e + "HHII", 4, 5, 3, lon_at)
    out += struct.pack(e + "HHI", 5, 1, 1) + bytes([0, 0, 0, 0])
    out += struct.pack(e + "HHII", 6, 5, 1, alt_at)
    out += struct.pack(e + "HHII", 17, 5, 1, dir_at)
    out += struct.pack(e + "I", 0)
    out += dms(lat, e) + dms(lon, e) + rational(alt, e) + rational(direction, e)
    body = b"Exif\0\0" + out
    return b"\xff\xe1" + struct.pack(">H", len(body) + 2) + body

base = open(sys.argv[1], "rb").read()
here = os.path.join(os.path.dirname(__file__), "..", "samples")
os.makedirs(os.path.join(here, "photos"), exist_ok=True)
shots = [("rizal-park.jpg", 14.5826, 120.9787, 12.0, 270.0, "2026:11:28 08:15:00", False),
         ("intramuros.jpg", 14.5896, 120.9747, 9.5, 45.0, "2026:11:28 09:02:30", True),
         ("taal-lake.jpg", -14.0021, -120.9958, 311.0, 180.0, "2026:11:29 16:40:12", False)]
for name, lat, lon, alt, d, taken, big in shots:
    open(os.path.join(here, "photos", name), "wb").write(base[:2] + exif(lat, lon, alt, d, taken, big) + base[2:])
open(os.path.join(here, "photos", "no-place.jpg"), "wb").write(base)

kml = """<?xml version="1.0" encoding="UTF-8"?>
<kml xmlns="http://www.opengis.net/kml/2.2"><Document><name>Overlay sample</name>
<Placemark><name>Manila</name><Point><coordinates>120.9842,14.5995,0</coordinates></Point></Placemark>
<GroundOverlay><name>Bay picture</name><Icon><href>files/bay.png</href></Icon>
<LatLonBox><north>14.70</north><south>14.40</south><east>121.00</east><west>120.60</west></LatLonBox></GroundOverlay>
<GroundOverlay><name>Turned picture</name><Icon><href>files/bay.png</href></Icon>
<LatLonBox><north>14.30</north><south>14.10</south><east>121.10</east><west>120.80</west><rotation>30</rotation></LatLonBox></GroundOverlay>
<GroundOverlay><name>On the web</name><Icon><href>https://example.com/x.png</href></Icon>
<LatLonBox><north>1</north><south>0</south><east>1</east><west>0</west></LatLonBox></GroundOverlay>
</Document></kml>"""
png = open(os.path.join(here, "..", "icon.png"), "rb").read()
with zipfile.ZipFile(os.path.join(here, "overlay.kmz"), "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("doc.kml", kml)
    z.writestr("files/bay.png", png)
print("made samples/photos and samples/overlay.kmz")
