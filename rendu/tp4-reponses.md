# TP4 - Réponses
## Déclencheur split-brain : deux situations détectées
La somme des porteurs de la VIP est différente de 1 : 0 porteur (somme 0, la VIP n'est plus portée) ou 2 porteurs (somme 2, le vrai split-brain).
## enabled de l'agent Zabbix et enabled de nginx
L'agent est enabled pour redémarrer avec la machine. nginx reste disabled : c'est Pacemaker qui le démarre, sinon il tournerait sur les deux nœuds.
