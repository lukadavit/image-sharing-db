-- INDEX pour optimisation des requêtes

-- Index pour Requête 1 : Images par catégorie (2 dernières semaines)
CREATE INDEX idx_image_cat_date ON Image(idCategorie, datePublication);

-- Index pour Requête 2 : Stats par utilisateur
CREATE INDEX idx_album_user ON Album(idUtilisateur);

-- Index pour Requête 3 : Likes par pays
CREATE INDEX idx_like_image ON LikeImage(idImage);
CREATE INDEX idx_utilisateur_pays ON Utilisateur(pays);
