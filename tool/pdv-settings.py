#!/usr/bin/env python3
"""PDV settings without SQL (the settings screen comes with the embedded LND).

  tool/pdv-settings.py show
  tool/pdv-settings.py set <key> <value> [<key> <value> ...]

Keys in use:
  pix.provider     manual | mercadopago            (F8: operator-confirmed or Mercado Pago QR)
  card.provider    manual | mercadopago            (F6 Tap in the MP app, F7 card QR; manual = operator confirms)
  mp.token_file    path to a 0600 file with the shop's Mercado Pago access token (never the token)
  mp.payer_email   e-mail sent as payer on Mercado Pago charges (the shop's own)
  mp.test_mode    true = allow a TEST-user token (QR invalid at real banks); anything else refuses it
  mp.payer_first_name  optional, test mode only; APRO = test seller's Pix approves itself (MP's documented test), empty in production
  ln.rest / ln.tls_cert / ln.macaroon   the shop's LND (REST URL, file paths)
  scale.plu_digits / scale.field        scale-label layout
  relay.url        IBIRAPAY relay for F10 USDT/USDC, https://relay.ibirapay.com:7443
  relay.key_file   path to a 0600 file with the shop's pdvk_ relay key (never the key)
  stable.shop_address  the shop's Polygon address (EIP-55 checksum form; the till re-checks it)
  polygon.rpc      the till's Polygon endpoint for verifying transfers: one or more https URLs, comma
                   separated; a transfer counts only when all of them agree (default
                   https://rpc.pagcoin.org/api/rpc/polygon, the IBIRAPAY relay); never a provider URL that
                   carries a key (Alchemy and the like stay on the servers)
  stable.max_fee_cents  highest network fee per charge the till accepts from the relay (default 100)
"""
import os, re, sqlite3, stat, sys

DB = os.environ.get('APP_DB', os.path.expanduser('~/.local/share/com.ibirapay.ibirapay_pdv/pdv.sqlite'))
PATHS = {'mp.token_file', 'ln.tls_cert', 'ln.macaroon', 'relay.key_file'}
SECRETS = {'mp.token_file', 'relay.key_file'}


def main(argv):
    if not os.path.exists(DB):
        sys.exit(f'banco do PDV não encontrado: {DB} (abra o app uma vez)')
    c = sqlite3.connect(DB)
    if argv[:1] == ['show']:
        for k, v in c.execute('SELECT key, value FROM settings ORDER BY key'):
            print(f'{k} = {v}')
        return
    if argv[:1] != ['set'] or len(argv) < 3 or len(argv) % 2 == 0:
        sys.exit(__doc__)
    pairs = list(zip(argv[1::2], argv[2::2]))
    for k, v in pairs:
        if k in ('pix.provider', 'card.provider') and v not in ('manual', 'mercadopago'):
            sys.exit(f'{k} inválido: {v}')
        https = r'https://[^\s/:,]+(:\d+)?(/[^\s,]*)?'
        if k == 'relay.url' and not re.fullmatch(https, v):
            sys.exit(f'{k} precisa ser https://')
        if k == 'polygon.rpc':
            urls = [u.strip() for u in v.split(',')]
            if not all(re.fullmatch(https, u) for u in urls):
                sys.exit('polygon.rpc: um ou mais endereços https://, separados por vírgula')
            if any('alchemy' in u.lower() for u in urls):
                sys.exit('polygon.rpc não pode ser um endereço do Alchemy (leva a chave): use o relay rpc.pagcoin.org')
        if k == 'stable.shop_address' and (not re.fullmatch(r'0x[0-9a-fA-F]{40}', v) or int(v, 16) == 0):
            sys.exit(f'{k} inválido: {v}')
        if k == 'stable.max_fee_cents' and not (v.isdigit() and int(v) > 0):
            sys.exit(f'{k} inválido: {v}')
        if k in PATHS:
            if not os.path.isfile(v):
                sys.exit(f'{k}: arquivo não existe: {v}')
            if k in SECRETS and os.stat(v).st_mode & (stat.S_IRWXG | stat.S_IRWXO):
                sys.exit(f'{k}: {v} legível por outros usuários, use chmod 600')
    c.executemany('INSERT OR REPLACE INTO settings(key, value) VALUES (?, ?)', pairs)
    c.commit()
    for k, v in pairs:
        print(f'{k} = {v}')


if __name__ == '__main__':
    main(sys.argv[1:])
