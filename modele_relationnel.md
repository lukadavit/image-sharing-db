# MODÈLE LOGIQUE RELATIONNEL
## Site de Partage d'Images

---

## 1. UTILISATEUR

```
Utilisateur(idUtilisateur: Integer, login: String, motDePasse: String, 
            nom: String, prenom: String, dateNaissance: Date, 
            email: String, pays: String, abonnementNewsletter: Boolean)
```

**Clé primaire :** idUtilisateur

**Contraintes :**
- UNIQUE(login)
- UNIQUE(email)
- NOT NULL(login, motDePasse, email)

---

## 2. ALBUM

```
Album(idAlbum: Integer, titre: String, description: String, 
      dateCreation: Date, visibilite: String, #idUtilisateur: Integer)
```

**Clé primaire :** idAlbum

**Clé étrangère :** 
- idUtilisateur REFERENCES Utilisateur(idUtilisateur)

**Contraintes :**
- NOT NULL(titre, dateCreation, visibilite, idUtilisateur)
- CHECK(visibilite IN ('publique', 'privee'))

---

## 3. IMAGE

```
Image(idImage: Integer, titre: String, description: String, 
      datePublication: Date, format: String, taille: Integer, 
      visibilite: String, paysOrigine: String, 
      autorisationTelechargement: Boolean, urlImage: String,
      #idAlbum: Integer, #idCategorie: Integer)
```

**Clé primaire :** idImage

**Clés étrangères :**
- idAlbum REFERENCES Album(idAlbum)
- idCategorie REFERENCES Categorie(idCategorie)

**Contraintes :**
- NOT NULL(titre, datePublication, format, taille, visibilite, urlImage, idAlbum, idCategorie)
- UNIQUE(urlImage)
- CHECK(visibilite IN ('publique', 'privee'))
- CHECK(taille > 0)
- CHECK(format IN ('jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'))

---

## 4. IMAGE_ARCHIVEE

```
ImageArchivee(idImageArchivee: Integer, titre: String, description: String, 
              datePublication: Date, dateArchivage: Date, format: String, 
              taille: Integer, visibilite: String, paysOrigine: String, 
              autorisationTelechargement: Boolean, urlImage: String)
```

**Clé primaire :** idImageArchivee

**Contraintes :**
- NOT NULL(titre, datePublication, dateArchivage, format, taille, visibilite, urlImage)
- CHECK(dateArchivage >= datePublication)
- CHECK(taille > 0)

---

## 5. CATEGORIE

```
Categorie(idCategorie: Integer, nomCategorie: String)
```

**Clé primaire :** idCategorie

**Contraintes :**
- UNIQUE(nomCategorie)
- NOT NULL(nomCategorie)

---

## 6. LABEL

```
Label(idLabel: Integer, nomLabel: String)
```

**Clé primaire :** idLabel

**Contraintes :**
- UNIQUE(nomLabel)
- NOT NULL(nomLabel)

---

## 7. NEWSLETTER

```
Newsletter(idNewsletter: Integer, dateNewsletter: Date, texteNewsletter: String)
```

**Clé primaire :** idNewsletter

**Contraintes :**
- NOT NULL(dateNewsletter, texteNewsletter)

---

## 8. EST_MARQUEE

```
EstMarquee(#idImage: Integer, #idLabel: Integer)
```

**Clé primaire :** (idImage, idLabel)

**Clés étrangères :**
- idImage REFERENCES Image(idImage)
- idLabel REFERENCES Label(idLabel)

---

## 9. COMMENTE

```
Commente(#idUtilisateur: Integer, #idImage: Integer, 
         texteCommentaire: String, dateCommentaire: Date)
```

**Clé primaire :** (idUtilisateur, idImage, dateCommentaire)

**Clés étrangères :**
- idUtilisateur REFERENCES Utilisateur(idUtilisateur)
- idImage REFERENCES Image(idImage)

**Contraintes :**
- NOT NULL(texteCommentaire, dateCommentaire)

---

## 10. LIKE

```
Like(#idUtilisateur: Integer, #idImage: Integer, dateLike: Date)
```

**Clé primaire :** (idUtilisateur, idImage)

**Clés étrangères :**
- idUtilisateur REFERENCES Utilisateur(idUtilisateur)
- idImage REFERENCES Image(idImage)

**Contraintes :**
- NOT NULL(dateLike)

---

## 11. PREFERE

```
Prefere(#idUtilisateur: Integer, #idCategorie: Integer)
```

**Clé primaire :** (idUtilisateur, idCategorie)

**Clés étrangères :**
- idUtilisateur REFERENCES Utilisateur(idUtilisateur)
- idCategorie REFERENCES Categorie(idCategorie)

---

## 12. INCLUT

```
Inclut(#idNewsletter: Integer, #idImage: Integer, position: Integer)
```

**Clé primaire :** (idNewsletter, idImage)

**Clés étrangères :**
- idNewsletter REFERENCES Newsletter(idNewsletter)
- idImage REFERENCES Image(idImage)

**Contraintes :**
- NOT NULL(position)
- CHECK(position > 0)

---

## Résumé

**Nombre total de relations :** 12
- **7 entités principales** : Utilisateur, Album, Image, ImageArchivee, Categorie, Label, Newsletter
- **5 associations** : EstMarquee, Commente, Like, Prefere, Inclut

**Notation :**
- `#` = Clé étrangère
- Types abstraits utilisés : Integer, String, Date, Boolean