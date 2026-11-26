# VLAN Accounts
192.168.   .0/28
limit: 10 utilisateurs maximums

'''bash 
Question: est-ce /28 permets à 10 utilisateurs d'avoir une 
addresse IP dans le sous-réseau
'''

'''bash
Oui, un /28 permet largement d'avoir 10 utilisateurs avec une adresse IP.
Calcul

Un masque /28 signifie que 4 bits sont réservés à la partie hôte (32 - 28 = 4 bits).
Nombre total d'adresses :

2^4=16 adresses               

Adresses utilisables (on retire l'adresse réseau et l'adresse de broadcast) :

16−2=14 adresses utilisables
'''


## MACHINE 1
user: florian
password : maze
email : florian@gmail.com
ip : 192.168.   .