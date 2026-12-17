#!/bin/bash
# Sonde la VIP toutes les 0,5 s : heure, code HTTP (000 = echec), noeud qui repond
export LC_ALL=C
VIP=192.168.56.100
while true; do
  s=$EPOCHREALTIME
  code=$(curl -s -m 0.5 -D /tmp/.vip_h -o /dev/null -w '%{http_code}' http://$VIP/health)
  by=$(grep -i '^x-served-by' /tmp/.vip_h 2>/dev/null | awk '{print $2}' | tr -d '\r')
  rm -f /tmp/.vip_h
  echo "$(date +%T.%3N) $code ${by:--}"
  e=$EPOCHREALTIME
  sleep "$(awk -v s="$s" -v e="$e" 'BEGIN{d=0.5-(e-s); if(d<0)d=0; printf "%.3f", d}')"
done
