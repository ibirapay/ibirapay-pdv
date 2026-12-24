#!/usr/bin/env bash
# Regtest Lightning lab for the PDV (DEV ONLY, no real funds): bitcoind + two LND nodes,
# "loja" (the shop's node the PDV talks to) and "cliente" (stands in for the customer's wallet).
#   up            start everything, fund cliente, open cliente -> loja channel, point the PDV at loja
#   pay           cliente pays loja's newest open invoice (what the customer's phone would do)
#   status        blocks, channel, balances
#   down [--wipe] stop; --wipe also deletes the chain and both nodes
set -euo pipefail

LAB=${PDV_LN_LAB:-$HOME/labs/pdv-ln}
LND_BIN=${LND_BIN:-$HOME/labs/pos-lnd/dl/lnd-linux-amd64-v0.21.4-beta} # sha256 checked vs signed manifest
APP_DB=${APP_DB:-$HOME/.local/share/com.ibirapay.ibirapay_pdv/pdv.sqlite}
RPCPORT=18543
declare -A REST=([loja]=18081 [cliente]=18082) RPC=([loja]=10019 [cliente]=10020) PEER=([loja]=9745 [cliente]=9746)

btc() { bitcoin-cli -datadir="$LAB/btc" "$@"; }
lnc() { "$LND_BIN/lncli" --network=regtest --lnddir="$LAB/$1" --rpcserver=127.0.0.1:"${RPC[$1]}" "${@:2}"; }
die() { echo "ERRO: $*" >&2; exit 1; }

# wait_for <seconds> <description> <command...>: retry until the command succeeds
wait_for() {
  local t=$1 what=$2; shift 2
  for ((i = 0; i < t; i++)); do "$@" >/dev/null 2>&1 && return 0; sleep 1; done
  die "timeout esperando: $what"
}

write_confs() {
  mkdir -p "$LAB/btc"
  if [[ ! -f $LAB/btc/bitcoin.conf ]]; then
    local pw; pw=$(openssl rand -hex 24)
    # password lives in conf files (0600), never on argv where `ps` would show it
    (umask 077; cat >"$LAB/btc/bitcoin.conf" <<EOF
regtest=1
[regtest]
server=1
rpcport=$RPCPORT
rpcbind=127.0.0.1
rpcallowip=127.0.0.1
port=18544
bind=127.0.0.1
rpcuser=lab
rpcpassword=$pw
fallbackfee=0.0002
EOF
    )
  fi
  local pw; pw=$(sed -n 's/^rpcpassword=//p' "$LAB/btc/bitcoin.conf")
  for n in loja cliente; do
    mkdir -p "$LAB/$n"
    [[ -f $LAB/$n/lnd.conf ]] && continue
    (umask 077; cat >"$LAB/$n/lnd.conf" <<EOF
[Application Options]
alias=pdv-$n
listen=127.0.0.1:${PEER[$n]}
rpclisten=127.0.0.1:${RPC[$n]}
restlisten=127.0.0.1:${REST[$n]}
noseedbackup=true
debuglevel=info

[Bitcoin]
bitcoin.regtest=true
bitcoin.node=bitcoind

[Bitcoind]
bitcoind.rpchost=127.0.0.1:$RPCPORT
bitcoind.rpcuser=lab
bitcoind.rpcpass=$pw
bitcoind.rpcpolling=true
bitcoind.blockpollinginterval=1s
bitcoind.txpollinginterval=1s
EOF
    )
  done
}

mine() { btc generatetoaddress "$1" "$(btc getnewaddress 2>/dev/null || echo "$2")" >/dev/null; }

up() {
  write_confs
  if ! btc getblockchaininfo >/dev/null 2>&1; then
    bitcoind -datadir="$LAB/btc" -daemon >/dev/null
    wait_for 30 bitcoind btc getblockchaininfo
  fi
  # a wallet in bitcoind only to have mining addresses; the money lives in the LND wallets
  btc loadwallet lab >/dev/null 2>&1 || btc createwallet lab >/dev/null 2>&1 || true
  [[ $(btc getblockcount) -gt 0 ]] || mine 1

  for n in loja cliente; do
    if ! lnc "$n" getinfo >/dev/null 2>&1; then
      setsid "$LND_BIN/lnd" --lnddir="$LAB/$n" >"$LAB/$n/out.log" 2>&1 </dev/null &
      wait_for 90 "lnd $n" lnc "$n" getinfo
    fi
  done

  if [[ $(lnc cliente listchannels | jq '.channels | length') -eq 0 ]]; then
    local addr loja_pk
    addr=$(lnc cliente newaddress p2wkh | jq -r .address)
    btc generatetoaddress 101 "$addr" >/dev/null
    wait_for 60 "saldo do cliente" bash -c "[[ \$(\"$LND_BIN/lncli\" --network=regtest --lnddir=\"$LAB/cliente\" --rpcserver=127.0.0.1:${RPC[cliente]} walletbalance | jq -r .confirmed_balance) -gt 0 ]]"
    loja_pk=$(lnc loja getinfo | jq -r .identity_pubkey)
    lnc cliente connect "$loja_pk@127.0.0.1:${PEER[loja]}" >/dev/null 2>&1 || true
    wait_for 30 "cliente sincronizado" bash -c "\"$LND_BIN/lncli\" --network=regtest --lnddir=\"$LAB/cliente\" --rpcserver=127.0.0.1:${RPC[cliente]} getinfo | jq -e .synced_to_chain"
    lnc cliente openchannel --node_key "$loja_pk" --local_amt 1000000 >/dev/null
    btc generatetoaddress 6 "$addr" >/dev/null
    wait_for 60 "canal ativo" bash -c "\"$LND_BIN/lncli\" --network=regtest --lnddir=\"$LAB/cliente\" --rpcserver=127.0.0.1:${RPC[cliente]} listchannels --active_only | jq -e '.channels | length > 0'"
  fi

  point_pdv
  status
}

# The PDV reads these settings each time it opens a Lightning payment.
point_pdv() {
  local mac="$LAB/loja/data/chain/bitcoin/regtest/admin.macaroon"
  [[ -f $mac ]] || die "macaroon da loja não encontrado: $mac"
  [[ -f $APP_DB ]] || { echo "AVISO: banco do PDV não existe ainda ($APP_DB): abra o app uma vez e rode 'up' de novo"; return; }
  python3 -I - "$APP_DB" "https://localhost:${REST[loja]}" "$LAB/loja/tls.cert" "$mac" <<'EOF'
import sqlite3, sys
db, rest, cert, mac = sys.argv[1:]
c = sqlite3.connect(db)
c.executemany("INSERT OR REPLACE INTO settings(key, value) VALUES (?, ?)",
              [("ln.rest", rest), ("ln.tls_cert", cert), ("ln.macaroon", mac)])
c.commit()
print("PDV apontado para a loja:", rest)
EOF
}

pay() {
  local req
  req=$(lnc loja listinvoices --pending_only --max_invoices 1 | jq -r '.invoices[0].payment_request // empty')
  [[ -n $req ]] || die "nenhum invoice em aberto na loja"
  lnc cliente payinvoice --force --json "$req" | jq -r '"pagamento: \(.status) \(.value_sat) sats, hash \(.payment_hash)"'
}

status() {
  echo "blocos: $(btc getblockcount)"
  lnc cliente listchannels | jq -r '.channels[] | "canal cliente->loja: ativo=\(.active) capacidade=\(.capacity) cliente=\(.local_balance) loja=\(.remote_balance)"'
}

down() {
  for n in loja cliente; do lnc "$n" stop >/dev/null 2>&1 || true; done
  btc stop >/dev/null 2>&1 || true
  if [[ ${1:-} == --wipe ]]; then
    sleep 3
    rm -rf "${LAB:?}/btc" "${LAB:?}/loja" "${LAB:?}/cliente"
    echo "lab apagado (backups em $LAB/backup mantidos)"
  fi
}

case ${1:-} in
  up) up ;;
  pay) pay ;;
  status) status ;;
  down) down "${2:-}" ;;
  *) sed -n '2,8p' "$0"; exit 1 ;;
esac
