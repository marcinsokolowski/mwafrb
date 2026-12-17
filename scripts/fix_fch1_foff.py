#!/usr/bin/env python3
# Patch values in a SIGPROC .fil header in place (header size unchanged, data untouched).
# Only keys already present in the header can be changed; if any requested key is missing
# nothing is written.
#
# usage: fix_fch1_foff.py file.fil [FCH1 FOFF] [-t TELESCOPE_ID] [-ra HHMMSS.s] [-dec DDMMSS.s]
# examples:
#   fix_fch1_foff.py merged.fil 177.2768 0.0064
#   fix_fch1_foff.py merged.fil -t 30 -ra 053431.973 -dec 220052.06
#   fix_fch1_foff.py merged.fil 177.2768 0.0064 -t 30 -ra 053431.973 -dec 220052.06
import argparse, struct, sys

INT_KEYS = {b'telescope_id', b'machine_id', b'data_type', b'nchans', b'nbits', b'nifs',
            b'nbeams', b'ibeam', b'barycentric', b'pulsarcentric', b'nsamples'}
STR_KEYS = {b'source_name', b'rawdatafile'}

parser = argparse.ArgumentParser(description='Patch SIGPROC .fil header values in place.')
parser.add_argument('filfile')
parser.add_argument('fch1_foff', nargs='*', type=float, metavar='FCH1 FOFF',
                    help='optional: new fch1 and foff [MHz] (both or neither)')
parser.add_argument('-t', dest='telescope_id', type=int, default=None, help='telescope_id (e.g. 30)')
parser.add_argument('-ra', dest='ra', type=float, default=None, help='src_raj as hhmmss.s, e.g. 053431.973')
parser.add_argument('-dec', dest='dec', type=float, default=None, help='src_dej as ddmmss.s, e.g. 220052.06')
args = parser.parse_args()

if len(args.fch1_foff) not in (0, 2):
    parser.error('give both FCH1 and FOFF, or neither')

# key -> (struct format, new value)
updates = {}
if args.fch1_foff:
    updates[b'fch1'] = ('<d', args.fch1_foff[0])
    updates[b'foff'] = ('<d', args.fch1_foff[1])
if args.telescope_id is not None:
    updates[b'telescope_id'] = ('<i', args.telescope_id)
if args.ra is not None:
    updates[b'src_raj'] = ('<d', args.ra)
if args.dec is not None:
    updates[b'src_dej'] = ('<d', args.dec)

if not updates:
    parser.error('nothing to change')

with open(args.filfile, 'r+b') as f:
    def rd():
        n = struct.unpack('<i', f.read(4))[0]
        return f.read(n)

    if rd() != b'HEADER_START':
        sys.exit(f'ERROR : {args.filfile} does not start with HEADER_START')

    # pass 1 (read only): find the byte position of every value
    positions = {}
    while True:
        k = rd()
        if k == b'HEADER_END':
            break
        if k in STR_KEYS:
            rd()
        elif k in INT_KEYS:
            positions[k] = f.tell(); f.read(4)
        else:
            positions[k] = f.tell(); f.read(8)

    missing = [k.decode() for k in updates if k not in positions]
    if missing:
        sys.exit(f'ERROR : key(s) {", ".join(missing)} not in header -> cannot add in place, nothing written')

    # pass 2: overwrite values
    for k, (fmt, new) in updates.items():
        f.seek(positions[k])
        old = struct.unpack(fmt, f.read(struct.calcsize(fmt)))[0]
        f.seek(positions[k])
        f.write(struct.pack(fmt, new))
        print(f'{k.decode()}: {old} -> {new}')
