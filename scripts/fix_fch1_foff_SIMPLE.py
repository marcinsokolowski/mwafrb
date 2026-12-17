#!/usr/bin/env python3
# Patch fch1/foff doubles in a SIGPROC .fil header in place (header size unchanged).
# usage: fix_fch1_foff.py file.fil FCH1 FOFF
import struct, sys
fn, fch1, foff = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
with open(fn, 'r+b') as f:
    def rd():
        n = struct.unpack('<i', f.read(4))[0]; return f.read(n)
    assert rd() == b'HEADER_START'
    ints = {b'telescope_id',b'machine_id',b'data_type',b'nchans',b'nbits',b'nifs',b'nbeams',b'ibeam',b'barycentric',b'pulsarcentric',b'nsamples'}
    while True:
        k = rd()
        if k == b'HEADER_END': break
        if k in (b'source_name', b'rawdatafile'): rd()
        elif k in ints: f.read(4)
        elif k in (b'fch1', b'foff'):
            pos = f.tell(); old = struct.unpack('<d', f.read(8))[0]
            new = fch1 if k == b'fch1' else foff
            f.seek(pos); f.write(struct.pack('<d', new))
            print(f'{k.decode()}: {old} -> {new}')
        else: f.read(8)
