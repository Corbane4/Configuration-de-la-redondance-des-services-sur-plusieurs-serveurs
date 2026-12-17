#!/bin/bash
# $1 destinataire, $2 sujet, $3 message
echo "$(date '+%F %T') | $1 | $2 | $3" >> /var/log/zabbix/alerts.log
