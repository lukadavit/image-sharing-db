# CONTRAINTES D'INTÉGRITÉ
## Site de Partage d'Images

---

**Note :** Oracle n'autorisant pas `SYSDATE` dans les contraintes CHECK, les contraintes de dates (CI-04, CI-09, CI-14, CI-23, CI-32, CI-39, CI-43) ont été implémentées via triggers. Ces triggers BEFORE INSERT/UPDATE offrent le même niveau de protection avec des vérifications dynamiques.


## 1. Contraintes Statiques 

### 1.1 Contraintes sur UTILISATEUR

- **CI-01** : `idUtilisateur` PRIMARY KEY
- **CI-02** : `login` UNIQUE et NOT NULL
- **CI-03** : `email` UNIQUE et NOT NULL et format email valide
- **CI-04** : `dateNaissance` < date actuelle  
- **CI-05** : `abonnementNewsletter` BOOLEAN (0 ou 1)
- **CI-06** : `motDePasse` NOT NULL

### 1.2 Contraintes sur ALBUM

- **CI-07** : `idAlbum` PRIMARY KEY
- **CI-08** : `visibilite` IN ('publique', 'privee')
- **CI-09** : `dateCreation` <= SYSDATE
- **CI-10** : `titre` NOT NULL
- **CI-11** : `idUtilisateur` NOT NULL FOREIGN KEY REFERENCES Utilisateur(idUtilisateur)

### 1.3 Contraintes sur IMAGE

- **CI-12** : `idImage` PRIMARY KEY
- **CI-13** : `visibilite` IN ('publique', 'privee')
- **CI-14** : `datePublication` <= SYSDATE
- **CI-15** : `taille` > 0
- **CI-16** : `format` IN ('jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp')
- **CI-17** : `titre` NOT NULL
- **CI-18** : `urlImage` UNIQUE et NOT NULL
- **CI-19** : `idAlbum` NOT NULL FOREIGN KEY REFERENCES Album(idAlbum)
- **CI-20** : `idCategorie` NOT NULL FOREIGN KEY REFERENCES Categorie(idCategorie)

### 1.4 Contraintes sur IMAGE_ARCHIVEE

- **CI-21** : `idImageArchivee` PRIMARY KEY
- **CI-22** : `dateArchivage` >= `datePublication`
- **CI-23** : `dateArchivage` <= SYSDATE
- **CI-24** : `taille` > 0
- **CI-25** : `urlImage` NOT NULL
- **CI-26** : `titre` NOT NULL

### 1.5 Contraintes sur CATEGORIE

- **CI-27** : `idCategorie` PRIMARY KEY
- **CI-28** : `nomCategorie` UNIQUE et NOT NULL

### 1.6 Contraintes sur LABEL

- **CI-29** : `idLabel` PRIMARY KEY
- **CI-30** : `nomLabel` UNIQUE et NOT NULL

### 1.7 Contraintes sur NEWSLETTER

- **CI-31** : `idNewsletter` PRIMARY KEY
- **CI-32** : `dateNewsletter` <= SYSDATE
- **CI-33** : `texteNewsletter` NOT NULL

### 1.8 Contraintes sur EST_MARQUEE

- **CI-34** : PRIMARY KEY (`idImage`, `idLabel`)
- **CI-35** : `idImage` FOREIGN KEY REFERENCES Image(idImage)
- **CI-36** : `idLabel` FOREIGN KEY REFERENCES Label(idLabel)

### 1.9 Contraintes sur COMMENTE

- **CI-37** : PRIMARY KEY (`idUtilisateur`, `idImage`, `dateCommentaire`)
- **CI-38** : `texteCommentaire` NOT NULL
- **CI-39** : `dateCommentaire` <= SYSDATE
- **CI-40** : `idUtilisateur` FOREIGN KEY REFERENCES Utilisateur(idUtilisateur)
- **CI-41** : `idImage` FOREIGN KEY REFERENCES Image(idImage)

### 1.10 Contraintes sur LIKE

- **CI-42** : PRIMARY KEY (`idUtilisateur`, `idImage`)
- **CI-43** : `dateLike` <= SYSDATE
- **CI-44** : `idUtilisateur` FOREIGN KEY REFERENCES Utilisateur(idUtilisateur)
- **CI-45** : `idImage` FOREIGN KEY REFERENCES Image(idImage)

### 1.11 Contraintes sur PREFERE

- **CI-46** : PRIMARY KEY (`idUtilisateur`, `idCategorie`)
- **CI-47** : `idUtilisateur` FOREIGN KEY REFERENCES Utilisateur(idUtilisateur)
- **CI-48** : `idCategorie` FOREIGN KEY REFERENCES Categorie(idCategorie)

### 1.12 Contraintes sur INCLUT

- **CI-49** : PRIMARY KEY (`idNewsletter`, `idImage`)
- **CI-50** : `position` > 0
- **CI-51** : `idNewsletter` FOREIGN KEY REFERENCES Newsletter(idNewsletter)
- **CI-52** : `idImage` FOREIGN KEY REFERENCES Image(idImage)

---

## 2. Contraintes Dynamiques (TRIGGER)

### 2.1 Contraintes obligatoires 

**CI-53 : Limite d'albums par utilisateur**
```
Un utilisateur ne peut pas créer plus de 10 albums.

Implémentation : TRIGGER BEFORE INSERT ON Album
- Compter le nombre d'albums existants pour l'utilisateur
- Si nombre >= 10, lever une exception
```

**CI-54 : Archivage automatique des images**
```
La suppression d'une image entraîne son archivage dans IMAGE_ARCHIVEE.

Implémentation : TRIGGER BEFORE DELETE ON Image
- Copier toutes les données de l'image dans IMAGE_ARCHIVEE
- Ajouter la date d'archivage (SYSDATE)
- Permettre la suppression de l'image originale
```

**CI-55 : Anti-spam images**
```
Un utilisateur ne peut pas ajouter plus de 5 images par seconde.

Implémentation : TRIGGER BEFORE INSERT ON Image
- Vérifier le nombre d'insertions dans la dernière seconde
- Si nombre >= 5, lever une exception
```

### 2.2 Contraintes optionnelles 

**CI-56 : Cohérence des dates de commentaire**
```
La date d'un commentaire doit être >= à la date de publication de l'image.

Implémentation : TRIGGER BEFORE INSERT ON Commente
- Vérifier que dateCommentaire >= datePublication de l'image
```

**CI-57 : Cohérence des dates de like**
```
La date d'un like doit être >= à la date de publication de l'image.

Implémentation : TRIGGER BEFORE INSERT ON Like
- Vérifier que dateLike >= datePublication de l'image
```

**CI-58 : Limite d'images par newsletter**
```
Une newsletter ne peut contenir plus de 20 images.

Implémentation : TRIGGER BEFORE INSERT ON Inclut
- Compter le nombre d'images déjà dans la newsletter
- Si nombre >= 20, lever une exception
```

---

## 3. Contraintes d'Intégrité Référentielle

### 3.1 ON DELETE CASCADE

Les suppressions en cascade suivantes sont recommandées :

**Album supprimé → Images associées**
```sql
FOREIGN KEY (idAlbum) REFERENCES Album(idAlbum) ON DELETE CASCADE
```
Justification : Si un album est supprimé, ses images doivent être archivées automatiquement.

**Image supprimée → Associations**
```sql
-- Dans EstMarquee, Commente, Like, Inclut
FOREIGN KEY (idImage) REFERENCES Image(idImage) ON DELETE CASCADE
```
Justification : Si une image est supprimée (archivée), toutes ses associations doivent être supprimées.

### 3.2 ON DELETE RESTRICT

Les suppressions bloquées suivantes sont recommandées :

**Utilisateur avec albums**
```sql
FOREIGN KEY (idUtilisateur) REFERENCES Utilisateur(idUtilisateur) ON DELETE RESTRICT
```
Justification : Un utilisateur ne peut être supprimé s'il possède encore des albums.

**Catégorie avec images**
```sql
FOREIGN KEY (idCategorie) REFERENCES Categorie(idCategorie) ON DELETE RESTRICT
```
Justification : Une catégorie ne peut être supprimée si des images y appartiennent encore.

---

## 4. Résumé des Contraintes

**Total : 58 contraintes**
- **52 contraintes statiques** (PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK)
- **6 contraintes dynamiques** (3 obligatoires + 3 optionnelles, implémentées via triggers)

**Note :** 7 contraintes de dates ont été implémentées via triggers supplémentaires car Oracle n'autorise pas SYSDATE dans les CHECK constraints.

**Gestion des dépendances :** ON DELETE CASCADE pour les associations, comportement par défaut (RESTRICT) pour les entités principales.