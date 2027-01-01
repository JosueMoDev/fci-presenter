import hashlib
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets"
PAD = bytes.fromhex("28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A")


def rc4(key, data):
    s = list(range(256))
    j = 0
    for i in range(256):
        j = (j + s[i] + key[i % len(key)]) % 256
        s[i], s[j] = s[j], s[i]
    i = j = 0
    out = bytearray()
    for byte in data:
        i = (i + 1) % 256
        j = (j + s[i]) % 256
        s[i], s[j] = s[j], s[i]
        out.append(byte ^ s[(s[i] + s[j]) % 256])
    return bytes(out)


def pdf(pages, password=None):
    file_id = hashlib.md5(b"fci").digest()
    key = None
    if password:
        padded = (password + PAD)[:32]
        owner = rc4(hashlib.md5(padded).digest()[:5], padded)
        permissions = -4
        key = hashlib.md5(
            padded + owner + permissions.to_bytes(4, "little", signed=True) + file_id
        ).digest()[:5]
        user = rc4(key, PAD)
    objects = [b"<</Type/Catalog/Pages 2 0 R>>", b"", b"<</Type/Font/Subtype/Type1/BaseFont/Helvetica-Bold>>"]
    kids = []
    for number in range(1, pages + 1):
        color = [(0.08, 0.2, 0.32), (0.35, 0.16, 0.5), (0.1, 0.4, 0.3)][number % 3]
        body = (
            "%.2f %.2f %.2f rg 0 0 960 540 re f 1 1 1 rg BT /F1 120 Tf 80 220 Td (Pagina %d) Tj ET"
            % (*color, number)
        ).encode()
        content = len(objects) + 2
        kids.append(len(objects) + 1)
        objects.append(
            b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 960 540]/Resources<</Font<</F1 3 0 R>>>>/Contents %d 0 R>>" % content
        )
        if key:
            body = rc4(hashlib.md5(key + content.to_bytes(3, "little") + b"\0\0").digest()[:10], body)
        objects.append(b"<</Length %d>>stream\n" % len(body) + body + b"\nendstream")
    objects[1] = b"<</Type/Pages/Count %d/Kids[%s]>>" % (pages, b" ".join(b"%d 0 R" % k for k in kids))
    trailer = b"/Root 1 0 R/ID[<%s><%s>]" % ((file_id.hex().encode(),) * 2)
    if key:
        objects.append(
            b"<</Filter/Standard/V 1/R 2/P %d/O<%s>/U<%s>>>" % (permissions, owner.hex().encode(), user.hex().encode())
        )
        trailer += b"/Encrypt %d 0 R" % len(objects)
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for number, content in enumerate(objects, 1):
        offsets.append(len(out))
        out += b"%d 0 obj" % number + content + b"\nendobj\n"
    start = len(out)
    out += b"xref\n0 %d\n0000000000 65535 f \n" % (len(objects) + 1)
    out += b"".join(b"%010d 00000 n \n" % offset for offset in offsets)
    out += b"trailer<</Size %d%s>>\nstartxref\n%d\n%%%%EOF" % (len(objects) + 1, trailer, start)
    return bytes(out)


(OUT / "largo.pdf").write_bytes(pdf(200))
(OUT / "clave.pdf").write_bytes(pdf(2, b"secreto"))
(OUT / "danado.pdf").write_bytes(b"%PDF-1.4\nesto no es un PDF")
