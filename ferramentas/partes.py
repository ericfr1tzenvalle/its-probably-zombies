#!/usr/bin/env python3
"""Divide o jogo em pedaços: o celular guarda cada um e só baixa os que mudaram.
Uso: python3 partes.py index.pck pasta_docs"""
import gzip, hashlib, json, os, re, struct, sys

def pck(d):
    base, p = struct.unpack_from('<QQ', d, 24)
    n = struct.unpack_from('<I', d, p)[0]; p += 4
    for _ in range(n):
        t = struct.unpack_from('<I', d, p)[0]; p += 4
        nome = d[p:p + t].rstrip(b'\0').decode(); p += t
        o, s = struct.unpack_from('<QQ', d, p); p += 36
        yield nome, base + o, s

def grupo(nome, tam):
    if tam >= 150_000: return nome
    if nome.rsplit('.', 1)[-1] in ('gdc', 'gd', 'remap', 'json', 'tscn', 'cfg'): return 'codigo'
    return 'miudos%d' % (hashlib.sha1(nome.encode()).digest()[0] % 12)

def main(origem, docs):
    d = open(origem, 'rb').read()
    grupos, fim = {}, 0
    soltos = []  # cabeçalho, índice e enchimento: o que não é de nenhum arquivo
    for nome, o, s in sorted(pck(d), key=lambda a: a[1]):
        if not s: continue
        assert o >= fim, 'arquivos sobrepostos'
        if o > fim: soltos.append((fim, o - fim))
        grupos.setdefault(grupo(nome, s), []).append((nome, o, s)); fim = o + s
    if fim < len(d): soltos.append((fim, len(d) - fim))
    listas = [[(o, s) for _, o, s in sorted(g)] for g in grupos.values()] + [soltos]
    pasta = os.path.join(docs, 'partes'); os.makedirs(pasta, exist_ok=True)
    partes, quero = [], set()
    for pedacos in listas:
        cru = b''.join(d[o:o + s] for o, s in pedacos)
        h = hashlib.sha1(cru).hexdigest()[:16]
        z = gzip.compress(cru, 9, mtime=0); comp = len(z) < len(cru) * .9
        dado = z if comp else cru
        open(os.path.join(pasta, h + '.bin'), 'wb').write(dado)
        quero.add(h + '.bin')
        partes.append({'h': h, 'n': len(cru), 'c': len(dado), 'z': int(comp), 'p': pedacos})
    # confere: remontando tem que dar o arquivo igual
    volta = bytearray(len(d))
    for q in partes:
        dado = open(os.path.join(pasta, q['h'] + '.bin'), 'rb').read()
        cru = gzip.decompress(dado) if q['z'] else dado
        i = 0
        for o, s in q['p']: volta[o:o + s] = cru[i:i + s]; i += s
    assert bytes(volta) == d, 'remontagem diferente do original'
    for f in os.listdir(pasta):  # só os pedaços velhos que este programa criou
        if re.fullmatch(r'[0-9a-f]{16}\.bin', f) and f not in quero: os.remove(os.path.join(pasta, f))
    json.dump({'total': len(d), 'partes': partes}, open(os.path.join(pasta, 'lista.json'), 'w'), separators=(',', ':'))
    pag = os.path.join(docs, 'index.html'); t = open(pag, encoding='utf-8').read()
    motor = hashlib.sha1(open(os.path.join(docs, 'motor.bin'), 'rb').read()).hexdigest()[:10]
    t = re.sub(r"(const VERSAO = ')[^']*", r'\g<1>' + hashlib.sha1(d).hexdigest()[:10], t)
    t = re.sub(r"(const MOTOR = ')[^']*", r'\g<1>' + motor, t)
    open(pag, 'w', encoding='utf-8').write(t)
    print(len(partes), 'pedaços,', sum(q['c'] for q in partes), 'bytes no total')

if __name__ == '__main__': main(*sys.argv[1:3])
