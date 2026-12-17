# Contrôle conçu : bonne version de l'application servie

## 1. Question d'exploitation
Servons-nous la bonne version d'OréadeTrack sur la VIP ? [À COMPLÉTER : pourquoi c'est important dans un service réparti : deux nœuds peuvent diverger (mise à jour partielle, dérive de configuration) sans que le port ni le cluster le signalent.]

## 2. Item et déclencheur
- Hôte : Zabbix server | Type : HTTP agent | Clé : oreade.vip.page | URL : http://192.168.56.100/ | Intervalle : 30 s
- Prétraitement : regex `version ([0-9.]+)` -> `\1`
- Déclencheur : `count(/Zabbix server/oreade.vip.page,#3,"ne","1.1")=3` | Sévérité : Moyen
- Justification de la sévérité : [À COMPLÉTER : le service répond, donc pas de coupure ; c'est une anomalie à traiter en heures ouvrées.]

## 3. Preuve de fonctionnement
[À COMPLÉTER : condition provoquée (comment), heure d'apparition de l'alerte, rétablissement (comment), heure du RESOLVED, extrait d'alerts.log, capture.]

## 4. Risque de faux positif
[À COMPLÉTER : pendant un rolling update, la VIP peut servir brièvement l'ancienne version ; limité en exigeant trois valeurs d'affilée (environ 90 s). Autre limite : si la page est indisponible, l'item devient non supporté.]
