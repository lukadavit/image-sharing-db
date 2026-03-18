# PROJET BASE DE DONNÉES
## Site de Partage d'Images

**Nom :** DAVITADZE  
**Prénom :** Luka  
**Groupe :** TD1

---

## 1. Introduction

Ce projet vise à concevoir la base de données d'un site de partage d'images similaire à Instagram ou Flickr. Le système permet aux utilisateurs de publier des images, de les organiser dans des albums, de les catégoriser, et d'interagir via des commentaires et des likes.

**Objectifs :**
- Modéliser une base de données complète et cohérente
- Implémenter les contraintes d'intégrité (statiques et dynamiques)
- Optimiser les performances avec des index
- Automatiser les tâches avec PL/SQL

---

## 2. Modèle Entité-Association

### 2.1 Entités Principales

Le système comprend 7 entités principales :
- **UTILISATEUR** : Utilisateurs inscrits (login, email, pays, préférences)
- **ALBUM** : Collections d'images appartenant à un utilisateur
- **IMAGE** : Images publiées avec métadonnées (format, taille, visibilité)
- **IMAGE_ARCHIVEE** : Images supprimées conservées pour l'historique
- **CATEGORIE** : Classification des images (Nature, Architecture, Art, etc.)
- **LABEL** : Étiquettes libres pour affiner la recherche
- **NEWSLETTER** : Newsletters hebdomadaires générées automatiquement

### 2.2 Associations

- **POSSEDE** (Utilisateur-Album) : Un utilisateur possède plusieurs albums
- **CONTIENT** (Album-Image) : Un album contient plusieurs images
- **APPARTIENT_A** (Image-Categorie) : Une image appartient à une catégorie
- **EST_MARQUEE** (Image-Label) : Une image peut avoir plusieurs labels
- **COMMENTE** (Utilisateur-Image) : Commentaires sur les images
- **LIKE** (Utilisateur-Image) : Likes sur les images
- **PREFERE** (Utilisateur-Categorie) : Préférences des utilisateurs
- **INCLUT** (Newsletter-Image) : Images incluses dans les newsletters

**Schéma complet :** Voir `schema_uml_contraintes.png`

---

## 3. Modèle Logique Relationnel

Le modèle relationnel comprend **12 relations** (7 entités + 5 associations N:N).

**Détails complets :** Voir fichier `modele_relationnel.md`

**Règles de transformation appliquées :**
- Entités → Tables avec tous leurs attributs
- Associations (1,1)-(0,n) → Clé étrangère du côté (0,n)
- Associations (0,n)-(0,n) → Table d'association avec clé composée

---

## 4. Contraintes d'Intégrité

**Total : 58 contraintes** réparties en :
- **52 contraintes statiques** (PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK)
- **6 contraintes dynamiques** (triggers)

**Liste détaillée :** Voir fichier `contraintes_integrite.md`

**Note importante :** Les contraintes de dates avec SYSDATE (7 contraintes) sont implémentées via triggers car Oracle n'autorise pas SYSDATE dans les CHECK constraints.

---

## 5. Justification des Choix de Conception

### 5.1 Pourquoi deux tables IMAGE et IMAGE_ARCHIVEE ?

L'énoncé stipule explicitement que les images archivées doivent être dans une **table différente** des images actives.

**Avantages :**
- Séparation claire données actives/historiques
- Meilleures performances (requêtes sur images actives uniquement)
- Archivage automatique via trigger

### 5.2 Suppression de l'association PUBLIE

Initialement envisagé : `Utilisateur → Album → Image` ET `Utilisateur → Image`

**Décision :** Suppression de la relation directe Utilisateur-Image pour éviter la redondance. Le propriétaire de l'album est implicitement le propriétaire des images.

### 5.3 Ajout de l'attribut urlImage

Bien que non mentionné dans l'énoncé, cet attribut est **indispensable** pour :
- Stocker le chemin physique du fichier
- Garantir l'unicité (UNIQUE constraint)
- Permettre l'affichage des images

### 5.4 Gestion de la Popularité

**Choix :** Ne pas stocker la popularité comme attribut.

**Justification :** La popularité est calculée dynamiquement (nombre de likes sur 14 jours) pour éviter les mises à jour constantes et garantir des valeurs toujours actuelles.

### 5.5 Contraintes de Dates avec SYSDATE

**Problème :** Oracle n'accepte pas `CHECK (datePublication <= SYSDATE)`

**Solution :** Implémentation via triggers BEFORE INSERT/UPDATE qui vérifient les dates dynamiquement, offrant le même niveau de protection.

---

## 6. Implémentation PL/SQL

### 6.1 Fonctions et Procédures

**image_to_json(p_idImage)** : Convertit les informations d'une image en JSON pour interopérabilité avec applications web.

**generer_newsletter()** : Génère automatiquement une newsletter avec les 20 images les plus populaires de la semaine. Utilise un curseur pour sélectionner et trier les images par nombre de likes.

**suggerer_images(p_idUtilisateur)** : Suggère des images personnalisées basées sur les catégories préférées de l'utilisateur et la popularité récente (14 derniers jours).

### 6.2 Triggers Implémentés

**Triggers obligatoires (3) :**
- `trg_limite_albums` : Maximum 10 albums par utilisateur
- `trg_archivage_image` : Copie automatique dans ImageArchivee avant suppression
- `trg_anti_spam_images` : Maximum 5 images par seconde par utilisateur

**Triggers supplémentaires (7) :** Vérifications des dates (dateNaissance, datePublication, dateArchivage, etc.) car SYSDATE n'est pas autorisé dans les CHECK constraints.

**Total : 10 triggers**

---

## 7. Optimisation par Index

**5 index créés** pour optimiser les requêtes :

|        Index         |   Table     |          Colonnes              | Optimise  |
|----------------------|-------------|--------------------------------|-----------|
| idx_image_cat_date   | Image       | (idCategorie, datePublication) | Requête 1 |
| idx_album_user       | Album       | idUtilisateur                  | Requête 2 |
| idx_like_image       | LikeImage   | idImage                        | Requête 3 |
| idx_utilisateur_pays | Utilisateur | pays                           | Requête 3 |

**Stratégie :** Index placés sur les colonnes fréquemment utilisées dans WHERE, JOIN, et GROUP BY.

**Note :** L'index sur LikeImage(idUtilisateur, idImage) existe déjà via la clé primaire.

---

## 8. Guide d'Exécution

### 8.1 Installation Complète

Pour créer la base de données complète, exécuter :

```sql
@master.sql
```
Cela inclut la suppression des tables existantes, la création des tables avec contraintes, l'insertion des données de test, la création des index, et l'implémentation du PL/SQL.

### 8.2 Exécution des Requêtes

```sql
@requetes.sql
```

Affiche les résultats des 5 requêtes SQL demandées.

### 8.3 Tests du PL/SQL

```sql
@test_plsql.sql
```

Teste les 3 fonctions/procédures et les 3 triggers obligatoires.


## 9. Structure des Fichiers du Projet

```
📦 Projet/
├── 📁 sql/
│   ├── suppression_tables.sql    # DROP tables
│   ├── creation_tables.sql       # CREATE tables + contraintes
│   ├── index_requetes.sql        # CREATE INDEX
│   ├── insertion_donnees.sql     # INSERT données test
│   ├── plsql.sql                 # Fonctions + Procédures + Triggers
│   ├── requetes.sql              # 5 requêtes SQL
│   ├── test_plsql.sql            # Tests PL/SQL
│   └── master.sql                # Script principal
│
├── rapport_modelisation.md       # Ce rapport
├── modele_relationnel.md         # Détails du modèle
├── contraintes_integrite.md      # Liste des 58 contraintes
└── schema_uml_contraintes.png    # Diagramme E/A
```

---

## 10. Résultats et Validation

**Base de données :**
- 12 tables créées avec succès
- 7 séquences pour les ID auto-incrémentés
- 5 index d'optimisation

**Données de test :**
- 8 utilisateurs, 12 albums, 25 images
- 10 catégories, 15 labels
- 23 likes, 9 commentaires
- Dates récentes (2 dernières semaines) pour tester les requêtes

**PL/SQL :**
- 1 fonction, 2 procédures, 10 triggers
- Tous les tests passent avec succès

**Requêtes :**
- Les 5 requêtes retournent des résultats corrects
- Performances optimisées grâce aux index

---

## Annexes

- **Annexe A :** Diagramme UML complet (`schema_uml_contraintes.png`)
- **Annexe B :** Modèle relationnel détaillé (`modele_relationnel.md`)
- **Annexe C :** Liste complète des contraintes (`contraintes_integrite.md`)
- **Annexe D :** Scripts SQL (dossier `sql/`)
- **Annexe E :** Résultats des tests (`test_plsql.sql`)