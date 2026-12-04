"""Packet Tracer .pkt/.pka codec (PT >= 7), algorithm as in pka2xml."""
import sys, zlib, struct
from ctypes import cdll, Structure, POINTER, pointer, c_char_p, c_int, c_uint32, create_string_buffer

_so = cdll.LoadLibrary("/usr/local/lib/python3.13/site-packages/_twofish.cpython-313-x86_64-linux-gnu.so")
class _K(Structure):
    _fields_ = [("s", (c_uint32 * 4) * 256), ("K", c_uint32 * 40)]
_so.exp_Twofish_initialise.argtypes = []
_so.exp_Twofish_prepare_key.argtypes = [c_char_p, c_int, POINTER(_K)]
_so.exp_Twofish_encrypt.argtypes = [POINTER(_K), c_char_p, c_char_p]
_so.exp_Twofish_initialise()

class TF:
    def __init__(self, key):
        self.k = _K(); _so.exp_Twofish_prepare_key(key, len(key), pointer(self.k))
    def enc(self, b):
        o = create_string_buffer(16); _so.exp_Twofish_encrypt(pointer(self.k), b, o); return o.raw

def _xor(a, b): return bytes(x ^ y for x, y in zip(a, b))

def _dbl(b):
    n = int.from_bytes(b, "big") << 1
    if n >> 128: n = (n & ((1 << 128) - 1)) ^ 0x87
    return n.to_bytes(16, "big")

def cmac(tf, data):
    L = tf.enc(bytes(16)); K1 = _dbl(L); K2 = _dbl(K1)
    if len(data) and len(data) % 16 == 0:
        blocks = [data[i:i+16] for i in range(0, len(data), 16)]
        blocks[-1] = _xor(blocks[-1], K1)
    else:
        pad = data + b"\x80" + bytes((15 - len(data) % 16) % 16)
        blocks = [pad[i:i+16] for i in range(0, len(pad), 16)]
        blocks[-1] = _xor(blocks[-1], K2)
    x = bytes(16)
    for b in blocks: x = tf.enc(_xor(x, b))
    return x

def omac(tf, t, data): return cmac(tf, bytes(15) + bytes([t]) + data)

def ctr(tf, iv, data):
    out = bytearray(); c = int.from_bytes(iv, "big")
    for i in range(0, len(data), 16):
        ks = tf.enc(c.to_bytes(16, "big")); c = (c + 1) % (1 << 128)
        out += _xor(data[i:i+16], ks)
    return bytes(out)

KEY = bytes([137]) * 16
IV = bytes([16]) * 16

def eax_dec(ct_tag):
    tf = TF(KEY); ct, tag = ct_tag[:-16], ct_tag[-16:]
    N = omac(tf, 0, IV); H = omac(tf, 1, b""); C = omac(tf, 2, ct)
    if _xor(_xor(N, C), H) != tag: raise ValueError("EAX tag mismatch")
    return ctr(tf, N, ct)

def eax_enc(pt):
    tf = TF(KEY); N = omac(tf, 0, IV); H = omac(tf, 1, b"")
    ct = ctr(tf, N, pt); C = omac(tf, 2, ct)
    return ct + _xor(_xor(N, C), H)

def decrypt(data):
    L = len(data)
    p = bytes(data[L - 1 - i] ^ ((L - i * L) & 0xFF) for i in range(L))
    o = bytearray(eax_dec(p)); n = len(o)
    for i in range(n): o[i] ^= (n - i) & 0xFF
    size = struct.unpack(">I", o[:4])[0]
    x = zlib.decompress(bytes(o[4:]))
    assert len(x) == size, (len(x), size)
    return x

def encrypt(xml, level=6):
    o = bytearray(struct.pack(">I", len(xml)) + zlib.compress(xml, level)); n = len(o)
    for i in range(n): o[i] ^= (n - i) & 0xFF
    e = eax_enc(bytes(o)); L = len(e)
    out = bytearray(L)
    for i in range(L): out[L - 1 - i] = e[i] ^ ((L - i * L) & 0xFF)
    return bytes(out)

if __name__ == "__main__":
    mode, src, dst = sys.argv[1:4]
    d = open(src, "rb").read()
    open(dst, "wb").write(decrypt(d) if mode == "d" else encrypt(d))
