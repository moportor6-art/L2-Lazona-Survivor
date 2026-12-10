"""Descifra los .dat del cliente (cabecera Lineage2Ver413). Clave y esquema tomados del proyecto abierto acmi/L2crypt
(modulo 'L2ENCDEC', exponente 0x1d, bloques RSA de 128 bytes + zlib). Uso: python3 l2dat.py <entrada.dat> <salida.bin>"""
import sys, zlib
N = int("75b4d6de5c016544068a1acf125869f43d2e09fc55b8b1e289556daf9b8757635593446288b3653da1ce91c87bb1a5c18f16323495c55d7d72c0890a83f69bfd1fd9434eb1c02f3e4679edfa43309319070129c267c85604d87bb65bae205de3707af1d2108881abb567c3b3d069ae67c3a4c6a3aa93d26413d4c66094ae2039", 16)
E = 0x1d
def decode(path):
    raw = open(path, 'rb').read()
    assert raw[:28].decode('utf-16le').startswith('Lineage2Ver413'), 'no es Ver413'
    body = raw[28:-20]
    out = bytearray()
    for i in range(0, len(body) - 127, 128):
        m = pow(int.from_bytes(body[i:i+128], 'big'), E, N).to_bytes(128, 'big')
        size = m[3]
        pad = (124 - size) % 4
        out += m[128-size-pad:128-pad]
    return zlib.decompress(bytes(out[4:]))
if __name__ == '__main__':
    d = decode(sys.argv[1]); open(sys.argv[2], 'wb').write(d); print(len(d))
