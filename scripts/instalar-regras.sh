#!/bin/bash
# Instala as regras do projeto no Wazuh. Executar no Linux (wazuh-server), com sudo.
set -e
[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo."; exit 1; }
ORIGEM="$(cd "$(dirname "$0")/.." && pwd)/rules/soc_homelab_rules.xml"
DESTINO=/var/ossec/etc/rules/soc_homelab_rules.xml
BACKUP=/root/soc_homelab_rules.xml.anterior

[ -f "$DESTINO" ] && cp "$DESTINO" "$BACKUP"
install -o wazuh -g wazuh -m 660 "$ORIGEM" "$DESTINO"

echo "1/2 Conferindo se a regra esta escrita corretamente..."
if ! /var/ossec/bin/wazuh-analysisd -t; then
  echo "ERRO: regra invalida. Desfazendo, o Wazuh continua como estava."
  if [ -f "$BACKUP" ]; then install -o wazuh -g wazuh -m 660 "$BACKUP" "$DESTINO"; else rm -f "$DESTINO"; fi
  exit 1
fi

echo "2/2 Reiniciando o Wazuh..."
systemctl restart wazuh-manager
systemctl is-active wazuh-manager
echo "PRONTO. Regra instalada."
