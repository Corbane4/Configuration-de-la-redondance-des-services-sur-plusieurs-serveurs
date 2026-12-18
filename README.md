# Projet OréadeTrack : mise en exploitation (Jours 4 et 5)

Auteur : Quentin Alegre
Module : Architecture de systèmes répartis (BTC2)

## Contexte
OréadeTrack tourne sur un cluster à deux nœuds (n1, n2) piloté par Pacemaker/Corosync, avec une adresse de service flottante (VIP 192.168.56.100). adm sert de contrôleur Ansible et de serveur de supervision Zabbix.
Objectif du projet : superviser le service, écrire un runbook d'astreinte, diagnostiquer trois pannes et rendre compte par écrit.

## Contenu du dépôt
- `ansible.cfg`, `inventory/`, `group_vars/` : configuration Ansible (groupes `web` et `cluster`).
- `site.yml` : état attendu des nœuds. Il applique les rôles `web` et `monitoring`.
- `rolling-update.yml` : mise à jour de l'application nœud par nœud, sans coupure, en pilotant le mode standby de Pacemaker.
- `roles/web/` : déploiement idempotent du front nginx (page, configuration, nginx désactivé dans systemd car géré par le cluster).
- `roles/monitoring/` : installation de l'agent Zabbix 2 sur n1 et n2 et déclaration des clés personnalisées du cluster (`cluster.nodes.online`, `cluster.vip.local`).
- `rendu/` : documents du projet (installation Zabbix, agents, alertes, réponses, contrôle personnel, runbook, fiches d'incident, post-mortem) et captures d'écran.
- `config/` : fichiers de configuration et état du cluster, produits par `collecter-rendu.sh`.
- `livraison/` : archive zip du rendu.
- `collecter-rendu.sh` : script fourni qui collecte la configuration, construit l'archive et commite.

## Ce qui a été réalisé

### Jeudi : la supervision
1. Serveur Zabbix 7.0 installé sur adm (MariaDB, frontend sur le port 8080), en dehors du cluster.
2. Agents Zabbix déployés sur n1 et n2 par le rôle Ansible `monitoring`, rejouable sans changement.
3. Supervision du service tel que le voit le client (la VIP) et de l'état de la redondance : nombre de nœuds en ligne et porteur de la VIP.
4. Déclencheurs : VIP indisponible, cluster dégradé, split-brain suspecté. [À COMPLÉTER : contrôle ajouté et sa justification]
5. Notification par fichier (`/var/log/zabbix/alerts.log`) et tableau de bord « Oreade - Exploitation ». [À COMPLÉTER : résultat du test de bout en bout]
6. Runbook d'astreinte : une fiche réflexe par déclencheur (`rendu/projet-runbook.md`).

### Vendredi : les incidents
[À COMPLÉTER : une ligne par incident, avec la cause trouvée, la correction et l'heure]
- ORE-2041 : ...
- ORE-2042 : ... (post-mortem dans `rendu/tp5-postmortem-ORE-2042.md`)
- ORE-2043 : ...

## Rejouer la configuration
    cd ~/oreade-infra
    ansible-playbook site.yml --check --diff   # simulation
    ansible-playbook site.yml                  # application
    ansible-playbook site.yml                  # second passage : changed=0

## Remarques
- Aucun mot de passe ni jeton n'est stocké dans ce dépôt.
- Le fencing est désactivé et le quorum est ignoré dans ce lab : réglages pédagogiques, déconseillés en production.
