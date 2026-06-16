# MyStockApp — Guide d'utilisation

## Premier lancement

Au premier lancement, l'application demande deux informations :

- **URL de la boutique** : l'adresse complète de votre site (ex : `https://www.maboutique.com`)
- **Clé API** : disponible dans le Back Office PrestaShop, sous **Modules > MyStockApp > Configurer**

Ces informations sont enregistrées de manière sécurisée sur votre téléphone. Vous n'aurez à les saisir qu'une seule fois (sauf déconnexion volontaire ou changement de clé API).

---

## Écran Recherche

C'est l'écran principal de l'application.

1. Tapez dans la barre de recherche : un **nom de produit**, une **référence**, ou un **ID produit** (nombre).
2. Les résultats s'affichent automatiquement après une courte pause (pas besoin d'appuyer sur "Entrée").
3. Chaque résultat affiche : photo, nom, référence, ID, prix et stock actuel.
4. Appuyez sur un produit pour ouvrir sa fiche détaillée.

---

## Fiche produit

La fiche produit regroupe toutes les actions rapides.

### Modifier le stock

- Boutons **-10 / -5 / -1** et **+1 / +5 / +10** : modifient le stock immédiatement (la modification est enregistrée sur PrestaShop dès l'appui).
- Champ **"Définir une quantité précise"** : permet de saisir directement une quantité exacte (remplace le stock actuel) et de valider avec **OK**.
- Le stock ne peut pas devenir négatif : toute opération qui produirait un résultat négatif est ramenée à 0.

### Modifier le prix

- Le prix actuel (hors taxes) est affiché en gros.
- Saisissez le nouveau prix dans le champ et appuyez sur **Valider**.
- Le prix est mis à jour immédiatement sur la boutique.

### Gérer une promotion

Le bloc **Promotion** permet de créer, modifier ou supprimer une réduction sur le produit.

- **Type de réduction** : choisissez **Pourcentage %** ou **Montant €**.
- **Valeur** : saisissez le pourcentage (ex : `20` pour -20%) ou le montant (ex : `5` pour -5€).
- Le **prix après réduction** s'affiche automatiquement pour vérification avant validation.
- **Période (optionnelle)** :
  - **Date de début** et **Date de fin** : appuyez pour choisir une date et une heure.
  - Si aucune date n'est définie, la promotion est active immédiatement et sans limite de durée.
  - Appuyez sur la croix à côté d'une date pour la retirer.
- **Créer la promotion / Mettre à jour** : enregistre la promotion sur PrestaShop.
- **Icône poubelle** (visible uniquement si une promotion existe déjà) : supprime la promotion après confirmation.

> Note : un seul type de réduction (pourcentage OU montant fixe) est actif à la fois par promotion. Pour changer de type, créez/modifiez la promotion avec le nouveau type — l'ancienne valeur sera remplacée.

### Ajouter aux favoris

- L'icône **étoile** en haut à droite de la fiche produit permet d'ajouter/retirer le produit de vos favoris (étoile pleine = favori).

---

## Écran Favoris

Liste de tous les produits que vous avez marqués comme favoris, pour un accès en un clic depuis l'accueil. Pratique pour les produits que vous gérez quotidiennement (best-sellers, produits à rotation rapide, etc.).

- Appuyez sur un produit pour ouvrir sa fiche.
- Appuyez sur l'**étoile** à droite d'un produit pour le retirer directement de la liste.
- Tirez vers le bas pour rafraîchir les informations (stock/prix à jour).

---

## Écran Promotions

Liste de toutes les promotions actuellement actives sur la boutique (toutes celles dont la date du jour est comprise dans leur période, ou sans limite de date).

Chaque ligne affiche :
- Le nom et la référence du produit
- Le pourcentage ou montant de réduction
- Le prix barré (prix normal) et le prix promo
- La période de validité

Appuyez sur une promotion pour ouvrir la fiche du produit correspondant et la modifier ou la supprimer.

---

## Déconnexion

Le bouton **déconnexion** (icône en haut à droite) efface les identifiants enregistrés sur le téléphone. Une nouvelle connexion (URL + clé API) sera nécessaire pour réutiliser l'application.

---

## Limites volontaires

Pour rester rapide et simple, cette application **ne gère pas** :
- Les commandes et leur suivi
- Les clients
- Les factures
- Les statistiques de vente
- Les produits avec déclinaisons/variantes (le stock géré est celui du produit "simple")

Ces fonctionnalités restent accessibles via le Back Office PrestaShop classique si besoin.
