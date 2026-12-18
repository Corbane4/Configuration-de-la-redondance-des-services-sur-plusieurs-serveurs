# ORE-204x : <titre du ticket>

## 1. Constat
Heure : ...  Symptôme exact et reproductible : ...
Commande et sortie : ...

## 2. Périmètre
Qui est touché, depuis quand : ...

## 3. Bissection (du client vers le système)
| Couche | Commande | Résultat | OK / KO |
|---|---|---|---|
| Client / publication | curl -v http://192.168.56.100/ ; ip neigh ; arping | | |
| Ressource cluster | pcs status ; crm_mon -1 -r ; pcs resource failcount show | | |
| Appartenance / quorum | corosync-cfgtool -s ; crm_node -l ; pcs quorum status | | |
| Transport réseau | ss -lntup ; tcpdump -ni enp0s8 udp port 5405 ; nft list ruleset | | |
| Service local | systemctl status nginx ; nginx -T ; curl -v 127.0.0.1/health | | |
| Système | df -h ; journalctl -p err --since '-1h' ; free -m | | |
| Conformité | ansible-playbook site.yml --check --diff | | |

## 4. Hypothèse (une cause probable, réfutable)
...

## 5. Test (commande minimale et résultat)
...

--- Ne remplir les points 6 et 7 qu'après la correction ---

## 6. Correction (la plus petite action qui rétablit le service)
...

## 7. Vérification (côté client et côté redondance)
...

## Détection
Ma supervision a-t-elle alerté ? Quelle alerte, à quelle heure, combien de temps après le début ? Sinon, pourquoi ?

## Runbook
Ma fiche m'a-t-elle mis sur la bonne piste ? Qu'est-ce que j'y ajoute maintenant ?
