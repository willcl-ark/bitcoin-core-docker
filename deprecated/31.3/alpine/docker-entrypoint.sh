#!/bin/sh
set -e

if [ "$(id -u)" = "0" ]; then
  if [ -n "${UID:-}" ] && [ "${UID}" != "0" ] && [ "${UID}" != "$(id -u bitcoin)" ]; then
    usermod -o -u "$UID" bitcoin
  fi

  if [ -n "${GID:-}" ] && [ "${GID}" != "0" ] && [ "${GID}" != "$(id -g bitcoin)" ]; then
    groupmod -o -g "$GID" bitcoin
  fi

  echo "$0: assuming uid:gid for bitcoin:bitcoin of $(id -u bitcoin):$(id -g bitcoin)"
else
  echo "$0: running as non-root uid:gid $(id -u):$(id -g)"
fi

if [ "$(echo "$1" | cut -c1)" = "-" ]; then
  echo "$0: assuming arguments for bitcoind"

  set -- bitcoind "$@"
fi

if [ "$(echo "$1" | cut -c1)" = "-" ] || [ "$1" = "bitcoind" ]; then
  mkdir -p "$BITCOIN_DATA"
  if [ "$(id -u)" = "0" ]; then
    chmod 700 "$BITCOIN_DATA"
    # Fix permissions for home dir.
    chown -R "$(id -u bitcoin):$(id -g bitcoin)" "$(getent passwd bitcoin | cut -d: -f6)"
    # Fix permissions for bitcoin data dir.
    chown -R "$(id -u bitcoin):$(id -g bitcoin)" "$BITCOIN_DATA"
  fi

  echo "$0: setting data directory to $BITCOIN_DATA"

  set -- "$@" -datadir="$BITCOIN_DATA"
fi

if [ "$(id -u)" = "0" ] && { [ "$1" = "bitcoind" ] || [ "$1" = "bitcoin-cli" ] || [ "$1" = "bitcoin-tx" ]; }; then
  echo
  exec su-exec bitcoin "$@"
fi

echo
exec "$@"
