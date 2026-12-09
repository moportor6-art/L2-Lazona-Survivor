import sys, struct
def crc_table():
    t=[]
    for i in range(256):
        r=i<<24
        for _ in range(8):
            r=((r<<1)^0x04c11db7) if r&0x80000000 else (r<<1)
            r&=0xffffffff
        t.append(r)
    return t
T=crc_table()
def crc(b):
    c=0
    for x in b: c=((c<<8)&0xffffffff)^T[((c>>24)&0xff)^x]
    return c
def conv(src,dst):
    d=open(src,'rb').read()
    i=d.find(b'OggS')
    idp=d[i-30:i]
    assert idp[1:7]==b'vorbis', idp[:8]
    serial=struct.unpack('<I',d[i+14:i+18])[0]
    pg=b'OggS'+bytes([0,2])+struct.pack('<q',0)+struct.pack('<I',serial)+struct.pack('<I',0)+b'\0\0\0\0'+bytes([1,30])+idp
    pg=pg[:22]+struct.pack('<I',crc(pg))+pg[26:]
    open(dst,'wb').write(pg+d[i:])
conv(sys.argv[1],sys.argv[2])
