"""Lector minimo de PSK/PSA (ActorX) y skinning por CPU con numpy."""
import struct
import numpy as np


def _chunks(d):
    p = 0
    out = {}
    while p + 32 <= len(d):
        cid = d[p:p + 20].split(b'\0')[0].decode()
        tf, ds, dc = struct.unpack('<iii', d[p + 20:p + 32])
        p += 32
        out[cid] = (d[p:p + ds * dc], ds, dc)
        p += ds * dc
    return out


def _bones(raw, ds, dc):
    names, parents, quat, pos = [], [], [], []
    for i in range(dc):
        r = raw[i * ds:(i + 1) * ds]
        names.append(r[:64].split(b'\0')[0].decode())
        _flags, _nch, par = struct.unpack('<iii', r[64:76])
        q = struct.unpack('<4f', r[76:92])
        p = struct.unpack('<3f', r[92:104])
        parents.append(par)
        quat.append(q)
        pos.append(p)
    return names, parents, np.array(quat, np.float64), np.array(pos, np.float64)


def read_psk(path):
    ch = _chunks(open(path, 'rb').read())
    raw, ds, dc = ch['PNTS0000']
    pts = np.frombuffer(raw, '<f4').reshape(-1, 3).astype(np.float64)
    raw, ds, dc = ch['VTXW0000']
    w = np.frombuffer(raw, np.dtype([('pi', '<u2'), ('pad', '<u2'), ('u', '<f4'), ('v', '<f4'),
                                     ('m', 'u1'), ('r', 'u1'), ('pad2', '<u2')]))
    raw, ds, dc = ch['FACE0000']
    f = np.frombuffer(raw, np.dtype([('w', '<u2', 3), ('m', 'u1'), ('a', 'u1'), ('s', '<u4')]))
    raw, ds, dc = ch['MATT0000']
    mats = [raw[i * ds:i * ds + 64].split(b'\0')[0].decode() for i in range(dc)]
    raw, ds, dc = ch['REFSKELT']
    names, parents, quat, pos = _bones(raw, ds, dc)
    raw, ds, dc = ch['RAWWEIGHTS']
    rw = np.frombuffer(raw, np.dtype([('w', '<f4'), ('p', '<i4'), ('b', '<i4')]))
    return dict(points=pts, wedge_pi=w['pi'].astype(int), wedge_uv=np.stack([w['u'], w['v']], 1),
                wedge_mat=w['m'].astype(int), faces=f['w'].astype(int), face_mat=f['m'].astype(int),
                mats=mats, bones=names, parents=parents, ref_quat=quat, ref_pos=pos,
                wt=rw['w'].astype(np.float64), wt_p=rw['p'].astype(int), wt_b=rw['b'].astype(int))


def read_psa(path):
    ch = _chunks(open(path, 'rb').read())
    raw, ds, dc = ch['BONENAMES']
    names, parents, _, _ = _bones(raw, ds, dc)
    raw, ds, dc = ch['ANIMINFO']
    infos = {}
    for i in range(dc):
        r = raw[i * ds:(i + 1) * ds]
        name = r[:64].split(b'\0')[0].decode()
        _tt, rate, _sb, first, nfr = struct.unpack('<ffiii', r[148:168])
        infos[name] = (rate, first, nfr)
    raw, ds, dc = ch['ANIMKEYS']
    keys = np.frombuffer(raw, '<f4').reshape(-1, 8).astype(np.float64)  # pos3, quat4, time
    return dict(bones=names, anims=infos, keys=keys)


def q2m(q):
    """quat (x,y,z,w) -> matriz 3x3 (convencion estandar). q: (...,4)"""
    x, y, z, w = [q[..., i] for i in range(4)]
    m = np.empty(q.shape[:-1] + (3, 3))
    m[..., 0, 0] = 1 - 2 * (y * y + z * z)
    m[..., 0, 1] = 2 * (x * y - z * w)
    m[..., 0, 2] = 2 * (x * z + y * w)
    m[..., 1, 0] = 2 * (x * y + z * w)
    m[..., 1, 1] = 1 - 2 * (x * x + z * z)
    m[..., 1, 2] = 2 * (y * z - x * w)
    m[..., 2, 0] = 2 * (x * z - y * w)
    m[..., 2, 1] = 2 * (y * z + x * w)
    m[..., 2, 2] = 1 - 2 * (x * x + y * y)
    return m


def world_mats(parents, quat, pos, conj_children=True, conj_root=False):
    """Devuelve matrices 4x4 mundiales de cada hueso para un pose (quat (B,4), pos (B,3))."""
    B = len(parents)
    q = quat.copy()
    for i in range(B):
        c = conj_root if parents[i] < 0 or i == 0 else conj_children
        if c:
            q[i, :3] *= -1
    loc = np.zeros((B, 4, 4))
    loc[:, :3, :3] = q2m(q)
    loc[:, :3, 3] = pos
    loc[:, 3, 3] = 1
    W = np.zeros_like(loc)
    for i in range(B):
        p = parents[i]
        W[i] = loc[i] if (p < 0 or p == i) else W[p] @ loc[i]
    return W


def skin(mesh, bone_map, ref_W, anim_W):
    """Skinning lineal: devuelve posiciones por punto (P,3). bone_map: indice hueso mesh -> indice hueso anim."""
    P = mesh['points']
    M = anim_W[bone_map] @ np.linalg.inv(ref_W)          # (B,4,4)
    out = np.zeros_like(P)
    hom = np.concatenate([P, np.ones((len(P), 1))], 1)
    wsum = np.zeros(len(P))
    for w, p, b in zip(mesh['wt'], mesh['wt_p'], mesh['wt_b']):
        pass
    # vectorizado
    tr = np.einsum('nij,nj->ni', M[mesh['wt_b']], hom[mesh['wt_p']])[:, :3] * mesh['wt'][:, None]
    np.add.at(out, mesh['wt_p'], tr)
    np.add.at(wsum, mesh['wt_p'], mesh['wt'])
    wsum[wsum == 0] = 1
    return out / wsum[:, None]
