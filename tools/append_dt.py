import struct
import sys

img_path, dt_path, page = sys.argv[1], sys.argv[2], int(sys.argv[3])

with open(img_path, 'rb') as f:
    img = bytearray(f.read())
if img[:8] != b'ANDROID!':
    sys.exit('append_dt: %s is not an Android boot image' % img_path)

if struct.unpack_from('<I', img, 0x28)[0] != 0:
    print('append_dt: header already has dt_size/header_version set, skipping')
    sys.exit(0)

with open(dt_path, 'rb') as f:
    dt = f.read()

img += b'\0' * (-len(img) % page)
img += dt + b'\0' * (-len(dt) % page)
struct.pack_into('<I', img, 0x28, len(dt))

with open(img_path, 'wb') as f:
    f.write(img)
print('append_dt: appended %d bytes of dt to %s' % (len(dt), img_path))
