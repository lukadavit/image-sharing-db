-- FONCTIONS ET PROCEDURES PL/SQL

-- FONCTION 1 : Convertir les informations d'une image en JSON

CREATE OR REPLACE FUNCTION image_to_json(p_idImage IN INTEGER)
RETURN CLOB
IS
    v_json CLOB;
    v_titre Image.titre%TYPE;
    v_auteur Utilisateur.login%TYPE;
    v_categorie Categorie.nomCategorie%TYPE;
    v_nb_likes INTEGER;
    v_date_pub Image.datePublication%TYPE;
    v_format Image.format%TYPE;
    v_visibilite Image.visibilite%TYPE;
BEGIN
    -- Récupération des informations de l'image
    SELECT 
        i.titre,
        u.login,
        c.nomCategorie,
        i.datePublication,
        i.format,
        i.visibilite
    INTO 
        v_titre,
        v_auteur,
        v_categorie,
        v_date_pub,
        v_format,
        v_visibilite
    FROM Image i
    JOIN Album a ON i.idAlbum = a.idAlbum
    JOIN Utilisateur u ON a.idUtilisateur = u.idUtilisateur
    JOIN Categorie c ON i.idCategorie = c.idCategorie
    WHERE i.idImage = p_idImage;
    
    -- Calcul du nombre de likes
    SELECT COUNT(*)
    INTO v_nb_likes
    FROM LikeImage
    WHERE idImage = p_idImage;
    
    -- Construction du JSON (concaténation manuelle)
    v_json := '{' ||
        '"idImage":' || p_idImage || ',' ||
        '"titre":"' || v_titre || '",' ||
        '"auteur":"' || v_auteur || '",' ||
        '"categorie":"' || v_categorie || '",' ||
        '"datePublication":"' || TO_CHAR(v_date_pub, 'YYYY-MM-DD') || '",' ||
        '"format":"' || v_format || '",' ||
        '"visibilite":"' || v_visibilite || '",' ||
        '"nbLikes":' || v_nb_likes ||
    '}';
    
    RETURN v_json;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN '{"error":"Image non trouvée"}';
    WHEN OTHERS THEN
        RETURN '{"error":"Erreur lors de la conversion"}';
END image_to_json;
/


-- PROCEDURE 2 : Générer une newsletter hebdomadaire

CREATE OR REPLACE PROCEDURE generer_newsletter
IS
    v_idNewsletter INTEGER;
    v_texte CLOB;
    v_position INTEGER := 1;
    
    -- Curseur pour les 20 images les plus populaires de la semaine
    CURSOR cur_top_images IS
        SELECT 
            i.idImage,
            i.titre,
            COUNT(l.idUtilisateur) AS nb_likes
        FROM Image i
        LEFT JOIN LikeImage l ON i.idImage = l.idImage
        WHERE i.datePublication >= SYSDATE - 7
        GROUP BY i.idImage, i.titre
        ORDER BY COUNT(l.idUtilisateur) DESC
        FETCH FIRST 20 ROWS ONLY;
BEGIN
    -- Génération du texte de la newsletter
    v_texte := 'Newsletter du ' || TO_CHAR(SYSDATE, 'DD/MM/YYYY') || CHR(10) || CHR(10);
    v_texte := v_texte || 'Top 20 des images les plus populaires de la semaine :' || CHR(10) || CHR(10);
    
    -- Insertion de la newsletter
    INSERT INTO Newsletter (idNewsletter, dateNewsletter, texteNewsletter)
    VALUES (seq_newsletter.NEXTVAL, SYSDATE, v_texte)
    RETURNING idNewsletter INTO v_idNewsletter;
    
    -- Ajout des 20 images dans la table Inclut
    FOR rec IN cur_top_images LOOP
        INSERT INTO Inclut (idNewsletter, idImage, position)
        VALUES (v_idNewsletter, rec.idImage, v_position);
        
        v_position := v_position + 1;
    END LOOP;
    
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Newsletter créée avec succès (ID: ' || v_idNewsletter || ')');
    DBMS_OUTPUT.PUT_LINE('Nombre d''images incluses: ' || (v_position - 1));
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Erreur lors de la génération de la newsletter');
        RAISE;
END generer_newsletter;
/


-- PROCEDURE 3 : Générer des suggestions d'images pour un utilisateur

CREATE OR REPLACE PROCEDURE suggerer_images(p_idUtilisateur IN INTEGER)
IS
    v_count INTEGER;
    
    -- Curseur pour les images suggérées
    CURSOR cur_suggestions IS
        SELECT 
            i.idImage,
            i.titre,
            c.nomCategorie,
            COUNT(l.idUtilisateur) AS popularite
        FROM Image i
        JOIN Categorie c ON i.idCategorie = c.idCategorie
        JOIN Prefere p ON c.idCategorie = p.idCategorie
        LEFT JOIN LikeImage l ON i.idImage = l.idImage 
            AND l.dateLike >= SYSDATE - 14
        WHERE p.idUtilisateur = p_idUtilisateur
        AND i.idImage NOT IN (
            SELECT idImage 
            FROM LikeImage 
            WHERE idUtilisateur = p_idUtilisateur
        )
        GROUP BY i.idImage, i.titre, c.nomCategorie
        ORDER BY COUNT(l.idUtilisateur) DESC
        FETCH FIRST 10 ROWS ONLY;
BEGIN
    -- Vérifier si l'utilisateur existe
    SELECT COUNT(*) INTO v_count
    FROM Utilisateur
    WHERE idUtilisateur = p_idUtilisateur;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Erreur : Utilisateur inexistant');
        RETURN;
    END IF;
    
    -- Vérifier si l'utilisateur a des préférences
    SELECT COUNT(*) INTO v_count
    FROM Prefere
    WHERE idUtilisateur = p_idUtilisateur;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Aucune catégorie préférée définie pour cet utilisateur');
        RETURN;
    END IF;
    
    -- Affichage des suggestions
    DBMS_OUTPUT.PUT_LINE('===== SUGGESTIONS POUR L''UTILISATEUR ID: ' || p_idUtilisateur || ' =====');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    v_count := 0;
    FOR rec IN cur_suggestions LOOP
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(v_count || '. ' || rec.titre || 
                           ' (' || rec.nomCategorie || ') - ' ||
                           rec.popularite || ' likes récents');
    END LOOP;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Aucune suggestion disponible pour le moment');
    ELSE
        DBMS_OUTPUT.PUT_LINE(' ');
        DBMS_OUTPUT.PUT_LINE('Total : ' || v_count || ' image(s) suggérée(s)');
    END IF;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur lors de la génération des suggestions');
        RAISE;
END suggerer_images;
/


-- TRIGGERS (DECLENCHEURS)

-- TRIGGER 1 : Limite de 10 albums par utilisateur

CREATE OR REPLACE TRIGGER trg_limite_albums
BEFORE INSERT ON Album
FOR EACH ROW
DECLARE
    v_nb_albums INTEGER;
BEGIN
    -- Compter le nombre d'albums existants pour cet utilisateur
    SELECT COUNT(*)
    INTO v_nb_albums
    FROM Album
    WHERE idUtilisateur = :NEW.idUtilisateur;
    
    -- Vérifier la limite
    IF v_nb_albums >= 10 THEN
        RAISE_APPLICATION_ERROR(-20001, 
            'Limite atteinte : un utilisateur ne peut pas créer plus de 10 albums');
    END IF;
END trg_limite_albums;
/


-- TRIGGER 2 : Archivage automatique des images supprimées

CREATE OR REPLACE TRIGGER trg_archivage_image
BEFORE DELETE ON Image
FOR EACH ROW
BEGIN
    -- Copier l'image dans la table ImageArchivee avant suppression
    INSERT INTO ImageArchivee (
        idImageArchivee,
        titre,
        description,
        datePublication,
        dateArchivage,
        format,
        taille,
        visibilite,
        paysOrigine,
        autorisationTelechargement,
        urlImage
    ) VALUES (
        seq_image_archivee.NEXTVAL,
        :OLD.titre,
        :OLD.description,
        :OLD.datePublication,
        SYSDATE,
        :OLD.format,
        :OLD.taille,
        :OLD.visibilite,
        :OLD.paysOrigine,
        :OLD.autorisationTelechargement,
        :OLD.urlImage
    );
END trg_archivage_image;
/


-- TRIGGER 3 : Anti-spam - Maximum 5 images par seconde

CREATE OR REPLACE TRIGGER trg_anti_spam_images
BEFORE INSERT ON Image
FOR EACH ROW
DECLARE
    v_nb_images INTEGER;
    v_id_utilisateur INTEGER;
BEGIN
    -- Trouver l'utilisateur propriétaire de l'album
    SELECT idUtilisateur
    INTO v_id_utilisateur
    FROM Album
    WHERE idAlbum = :NEW.idAlbum;
    
    -- Compter les images insérées dans la dernière seconde
    SELECT COUNT(*)
    INTO v_nb_images
    FROM Image i
    JOIN Album a ON i.idAlbum = a.idAlbum
    WHERE a.idUtilisateur = v_id_utilisateur
    AND i.datePublication >= SYSDATE - (1/86400); -- 1 seconde en jours
    
    -- Vérifier la limite
    IF v_nb_images >= 5 THEN
        RAISE_APPLICATION_ERROR(-20002, 
            'Anti-spam : vous ne pouvez pas ajouter plus de 5 images par seconde');
    END IF;
END trg_anti_spam_images;
/


-- TRIGGERS SUPPLEMENTAIRES : CONTRAINTES DE DATES

-- TRIGGER 4 : Vérifier date de naissance < date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_naissance
BEFORE INSERT OR UPDATE ON Utilisateur
FOR EACH ROW
BEGIN
    IF :NEW.dateNaissance >= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20010, 
            'La date de naissance doit être antérieure à la date actuelle');
    END IF;
END trg_check_date_naissance;
/


-- TRIGGER 5 : Vérifier date création album <= date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_album
BEFORE INSERT OR UPDATE ON Album
FOR EACH ROW
BEGIN
    IF :NEW.dateCreation > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20011, 
            'La date de création de l''album ne peut pas être dans le futur');
    END IF;
END trg_check_date_album;
/


-- TRIGGER 6 : Vérifier date publication image <= date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_image
BEFORE INSERT OR UPDATE ON Image
FOR EACH ROW
BEGIN
    IF :NEW.datePublication > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20012, 
            'La date de publication de l''image ne peut pas être dans le futur');
    END IF;
END trg_check_date_image;
/


-- TRIGGER 7 : Vérifier dates cohérentes pour image archivée

CREATE OR REPLACE TRIGGER trg_check_date_archive
BEFORE INSERT OR UPDATE ON ImageArchivee
FOR EACH ROW
BEGIN
    IF :NEW.dateArchivage > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20013, 
            'La date d''archivage ne peut pas être dans le futur');
    END IF;
    
    IF :NEW.dateArchivage < :NEW.datePublication THEN
        RAISE_APPLICATION_ERROR(-20014, 
            'La date d''archivage doit être postérieure à la date de publication');
    END IF;
END trg_check_date_archive;
/


-- TRIGGER 8 : Vérifier date newsletter <= date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_newsletter
BEFORE INSERT OR UPDATE ON Newsletter
FOR EACH ROW
BEGIN
    IF :NEW.dateNewsletter > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20015, 
            'La date de la newsletter ne peut pas être dans le futur');
    END IF;
END trg_check_date_newsletter;
/


-- TRIGGER 9 : Vérifier date commentaire <= date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_commentaire
BEFORE INSERT OR UPDATE ON Commente
FOR EACH ROW
BEGIN
    IF :NEW.dateCommentaire > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20016, 
            'La date du commentaire ne peut pas être dans le futur');
    END IF;
END trg_check_date_commentaire;
/


-- TRIGGER 10 : Vérifier date like <= date actuelle

CREATE OR REPLACE TRIGGER trg_check_date_like
BEFORE INSERT OR UPDATE ON LikeImage
FOR EACH ROW
BEGIN
    IF :NEW.dateLike > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20017, 
            'La date du like ne peut pas être dans le futur');
    END IF;
END trg_check_date_like;
/