-- Script de création des tables
-- Base de données : Site de Partage d'Images

-- TABLE 1 : UTILISATEUR

CREATE TABLE Utilisateur (
    idUtilisateur INTEGER,
    login VARCHAR(50) NOT NULL,
    motDePasse VARCHAR(255) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    dateNaissance DATE NOT NULL,
    email VARCHAR(255) NOT NULL,
    pays VARCHAR(100),
    abonnementNewsletter NUMBER(1) DEFAULT 0,
    -- Contraintes
    CONSTRAINT pk_utilisateur PRIMARY KEY (idUtilisateur),
    CONSTRAINT uk_utilisateur_login UNIQUE (login),
    CONSTRAINT uk_utilisateur_email UNIQUE (email),
    CONSTRAINT ck_utilisateur_newsletter CHECK (abonnementNewsletter IN (0, 1))
);

-- TABLE 2 : CATEGORIE

CREATE TABLE Categorie (
    idCategorie INTEGER,
    nomCategorie VARCHAR(100) NOT NULL,
    -- Contraintes
    CONSTRAINT pk_categorie PRIMARY KEY (idCategorie),
    CONSTRAINT uk_categorie_nom UNIQUE (nomCategorie)
);

-- TABLE 3 : LABEL

CREATE TABLE Label (
    idLabel INTEGER,
    nomLabel VARCHAR(100) NOT NULL,
    -- Contraintes
    CONSTRAINT pk_label PRIMARY KEY (idLabel),
    CONSTRAINT uk_label_nom UNIQUE (nomLabel)
);

-- TABLE 4 : ALBUM

CREATE TABLE Album (
    idAlbum INTEGER,
    titre VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    dateCreation DATE DEFAULT SYSDATE NOT NULL,
    visibilite VARCHAR(20) NOT NULL,
    idUtilisateur INTEGER NOT NULL,
    -- Contraintes
    CONSTRAINT pk_album PRIMARY KEY (idAlbum),
    CONSTRAINT fk_album_utilisateur FOREIGN KEY (idUtilisateur) 
        REFERENCES Utilisateur(idUtilisateur) ON DELETE CASCADE,
    CONSTRAINT ck_album_visibilite CHECK (visibilite IN ('publique', 'privee'))
);

-- TABLE 5 : IMAGE

CREATE TABLE Image (
    idImage INTEGER,
    titre VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    datePublication DATE DEFAULT SYSDATE NOT NULL,
    format VARCHAR(10) NOT NULL,
    taille INTEGER NOT NULL,
    visibilite VARCHAR(20) NOT NULL,
    paysOrigine VARCHAR(100),
    autorisationTelechargement NUMBER(1) DEFAULT 1,
    urlImage VARCHAR(500) NOT NULL,
    idAlbum INTEGER NOT NULL,
    idCategorie INTEGER NOT NULL,
    -- Contraintes
    CONSTRAINT pk_image PRIMARY KEY (idImage),
    CONSTRAINT fk_image_album FOREIGN KEY (idAlbum) 
        REFERENCES Album(idAlbum) ON DELETE CASCADE,
    CONSTRAINT fk_image_categorie FOREIGN KEY (idCategorie) 
        REFERENCES Categorie(idCategorie),
    CONSTRAINT uk_image_url UNIQUE (urlImage),
    CONSTRAINT ck_image_visibilite CHECK (visibilite IN ('publique', 'privee')),
    CONSTRAINT ck_image_format CHECK (format IN ('jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp')),
    CONSTRAINT ck_image_taille CHECK (taille > 0),
    CONSTRAINT ck_image_telechargement CHECK (autorisationTelechargement IN (0, 1))
);

-- TABLE 6 : IMAGE_ARCHIVEE

CREATE TABLE ImageArchivee (
    idImageArchivee INTEGER,
    titre VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    datePublication DATE NOT NULL,
    dateArchivage DATE DEFAULT SYSDATE NOT NULL,
    format VARCHAR(10) NOT NULL,
    taille INTEGER NOT NULL,
    visibilite VARCHAR(20) NOT NULL,
    paysOrigine VARCHAR(100),
    autorisationTelechargement NUMBER(1),
    urlImage VARCHAR(500) NOT NULL,
    -- Contraintes
    CONSTRAINT pk_image_archivee PRIMARY KEY (idImageArchivee),
    CONSTRAINT ck_image_arch_taille CHECK (taille > 0),
    CONSTRAINT ck_image_arch_dates CHECK (dateArchivage >= datePublication)
);

-- TABLE 7 : NEWSLETTER

CREATE TABLE Newsletter (
    idNewsletter INTEGER,
    dateNewsletter DATE DEFAULT SYSDATE NOT NULL,
    texteNewsletter CLOB NOT NULL,
    -- Contraintes
    CONSTRAINT pk_newsletter PRIMARY KEY (idNewsletter)
);

-- TABLE 8 : EST_MARQUEE (Image - Label)

CREATE TABLE EstMarquee (
    idImage INTEGER,
    idLabel INTEGER,
    -- Contraintes
    CONSTRAINT pk_est_marquee PRIMARY KEY (idImage, idLabel),
    CONSTRAINT fk_est_marquee_image FOREIGN KEY (idImage) 
        REFERENCES Image(idImage) ON DELETE CASCADE,
    CONSTRAINT fk_est_marquee_label FOREIGN KEY (idLabel) 
        REFERENCES Label(idLabel) ON DELETE CASCADE
);

-- TABLE 9 : COMMENTE (Utilisateur - Image)

CREATE TABLE Commente (
    idUtilisateur INTEGER,
    idImage INTEGER,
    texteCommentaire VARCHAR(2000) NOT NULL,
    dateCommentaire DATE DEFAULT SYSDATE NOT NULL,
    -- Contraintes
    CONSTRAINT pk_commente PRIMARY KEY (idUtilisateur, idImage, dateCommentaire),
    CONSTRAINT fk_commente_utilisateur FOREIGN KEY (idUtilisateur) 
        REFERENCES Utilisateur(idUtilisateur) ON DELETE CASCADE,
    CONSTRAINT fk_commente_image FOREIGN KEY (idImage) 
        REFERENCES Image(idImage) ON DELETE CASCADE
);

-- TABLE 10 : LIKE (Utilisateur - Image)

CREATE TABLE LikeImage (
    idUtilisateur INTEGER,
    idImage INTEGER,
    dateLike DATE DEFAULT SYSDATE NOT NULL,
    -- Contraintes
    CONSTRAINT pk_like PRIMARY KEY (idUtilisateur, idImage),
    CONSTRAINT fk_like_utilisateur FOREIGN KEY (idUtilisateur) 
        REFERENCES Utilisateur(idUtilisateur) ON DELETE CASCADE,
    CONSTRAINT fk_like_image FOREIGN KEY (idImage) 
        REFERENCES Image(idImage) ON DELETE CASCADE
);

-- TABLE 11 : PREFERE (Utilisateur - Categorie)

CREATE TABLE Prefere (
    idUtilisateur INTEGER,
    idCategorie INTEGER,
    -- Contraintes
    CONSTRAINT pk_prefere PRIMARY KEY (idUtilisateur, idCategorie),
    CONSTRAINT fk_prefere_utilisateur FOREIGN KEY (idUtilisateur) 
        REFERENCES Utilisateur(idUtilisateur) ON DELETE CASCADE,
    CONSTRAINT fk_prefere_categorie FOREIGN KEY (idCategorie) 
        REFERENCES Categorie(idCategorie) ON DELETE CASCADE
);

-- TABLE 12 : INCLUT (Newsletter - Image)

CREATE TABLE Inclut (
    idNewsletter INTEGER,
    idImage INTEGER,
    position INTEGER NOT NULL,
    -- Contraintes
    CONSTRAINT pk_inclut PRIMARY KEY (idNewsletter, idImage),
    CONSTRAINT fk_inclut_newsletter FOREIGN KEY (idNewsletter) 
        REFERENCES Newsletter(idNewsletter) ON DELETE CASCADE,
    CONSTRAINT fk_inclut_image FOREIGN KEY (idImage) 
        REFERENCES Image(idImage) ON DELETE CASCADE,
    CONSTRAINT ck_inclut_position CHECK (position > 0)
);

-- SEQUENCES pour les ID auto-incrémentés

CREATE SEQUENCE seq_utilisateur START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_categorie START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_label START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_album START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_image START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_image_archivee START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_newsletter START WITH 1 INCREMENT BY 1;