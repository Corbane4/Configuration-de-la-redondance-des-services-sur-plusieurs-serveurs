# Runbook d'astreinte OréadeTrack
Sur n1/n2, les commandes `pcs` se lancent en root (`sudo -i`). Sur adm, en utilisateur normal.

## Alerte : VIP OréadeTrack indisponible — sévérité Désastre
**Ce que ça veut dire** : depuis adm, le site ne répond plus à l'adresse du service (192.168.56.100).
**Impact client probable** : service coupé.
**Premières vérifications** (dans l'ordre) :
1. adm : `curl -sv --max-time 3 http://192.168.56.100/health` -> `200` et `ok`.
2. n1 : `pcs status` -> 2 nœuds Online, groupe `oreade_web` Started sur un seul nœud.
3. n1 et n2 : `ip -4 -br addr show enp0s8 | grep 192.168.56.100` -> exactement un nœud porte la VIP.
4. Nœud porteur : `systemctl is-active nginx` et `curl -s 127.0.0.1/health` -> `active` et `ok`.
5. `pcs resource failcount show` et `journalctl -u pacemaker --since '-15 min' --no-pager | tail -30` -> cause de l'arrêt.
**Actions autorisées** sans escalade : `pcs resource enable oreade_web` si le groupe est « Stopped (disabled) » ; `pcs resource cleanup oreade_web` seulement après avoir lu la cause.
**À ne surtout pas faire** : redémarrer une VM, restaurer un snapshot, démarrer nginx avec systemctl (le cluster le pilote), ajouter la VIP à la main.
**Escalade** : responsable d'exploitation si le service n'est pas rétabli au bout de 15 minutes.

## Alerte : Cluster OréadeTrack dégradé — sévérité Haut
**Ce que ça veut dire** : un des deux nœuds n'est plus dans le cluster ou est en standby ; le service tourne sans secours.
**Impact client probable** : aucun pour l'instant (service dégradé en redondance).
**Premières vérifications** :
1. n1 ou n2 : `pcs status` -> quel nœud est OFFLINE ou standby ?
2. `crm_node -l` et `corosync-cfgtool -s` -> le lien vers l'autre nœud est-il connecté ?
3. `ping -c2 <autre nœud>` et `ip -br link` -> le réseau enp0s8 est-il actif ?
4. `pcs quorum status` -> quorum présent ?
**Actions autorisées** : `pcs node unstandby <nœud>` si le standby n'est pas voulu.
**À ne surtout pas faire** : redémarrer les VM, `pcs cluster destroy`, modifier corosync.conf, forcer le quorum.
**Escalade** : responsable d'exploitation si le nœud n'est pas revenu au bout de 30 minutes (une panne de plus coupe le service).

## Alerte : Split-brain suspecté — sévérité Désastre
**Ce que ça veut dire** : le nombre de porteurs de la VIP n'est pas 1 : aucun (0) ou deux (2) ; avec deux, chaque nœud croit être le seul actif.
**Impact client probable** : données incohérentes / service aléatoire (selon le cache ARP du client).
**Premières vérifications** :
1. n1 et n2 : `ip -4 -br addr show enp0s8 | grep 192.168.56.100` -> compter les porteurs (attendu : 1).
2. adm : `ip neigh show 192.168.56.100` et `sudo arping -c3 -I enp0s8 192.168.56.100` -> deux MAC différentes = split-brain.
3. n1 et n2 : `corosync-cfgtool -s` et `crm_node -l` -> le nœud voisin apparaît-il déconnecté ?
4. `timeout 30 tcpdump -ni enp0s8 udp port 5405` -> aucun paquet entre n1 et n2 = Corosync ne se parle plus.
5. `nft list ruleset` -> une règle de filtrage bloque-t-elle le port 5405 ? (noter la règle avant d'agir)
**Actions autorisées** : lever la cause réseau identifiée (par exemple la règle de filtrage trouvée), puis attendre la réunion des nœuds et revérifier `pcs status`.
**À ne surtout pas faire** : redémarrer une VM, retirer la VIP à la main sur les deux nœuds, `pcs resource cleanup` avant le retour du lien, restaurer un snapshot.
**Escalade** : immédiate (données potentiellement incohérentes), dès la confirmation de deux porteurs.

## Alerte : Version applicative inattendue — sévérité Moyen
**Ce que ça veut dire** : la page servie par la VIP n'affiche pas la version attendue.
**Impact client probable** : dégradé (ancienne ou mauvaise version servie).
**Premières vérifications** :
1. adm : `curl -sD- -o /dev/null http://192.168.56.100/ | grep -i x-app-version` -> `1.1`.
2. adm : `cd ~/oreade-infra && ansible web -a 'grep -o "version 1\.[0-9]" /var/www/oreade/index.html'` -> même version sur n1 et n2.
3. adm : `ansible-playbook site.yml --check --diff` -> y a-t-il une dérive par rapport au code ?
4. n1 : `pcs status nodes` -> un rolling update est-il en cours (nœud en standby) ?
**Actions autorisées** : après lecture du `--check`, rejouer `ansible-playbook site.yml` (le code est la référence).
**À ne surtout pas faire** : modifier les fichiers à la main sur un nœud (écrasé au prochain passage), changer la variable de version sans commit.
**Escalade** : responsable applicatif au prochain jour ouvré si la version reste fausse après le rejeu.
