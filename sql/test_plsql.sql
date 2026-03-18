-- SCRIPT DE TEST - Procédures, Fonctions et Triggers

SET SERVEROUTPUT ON
SET ECHO ON

-- TEST 1 : Fonction image_to_json

DECLARE
    v_json CLOB;
BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 1 : Fonction image_to_json ');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test avec l'image ID 1 (Champs de Lavande)
    v_json := image_to_json(1);
    DBMS_OUTPUT.PUT_LINE('JSON de l''image ID 1 :');
    DBMS_OUTPUT.PUT_LINE(v_json);
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test avec l'image ID 5 (Tokyo Tower)
    v_json := image_to_json(5);
    DBMS_OUTPUT.PUT_LINE('JSON de l''image ID 5 :');
    DBMS_OUTPUT.PUT_LINE(v_json);
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test avec une image inexistante
    v_json := image_to_json(9999);
    DBMS_OUTPUT.PUT_LINE('JSON de l''image ID 9999 (inexistante) :');
    DBMS_OUTPUT.PUT_LINE(v_json);
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/


-- TEST 2 : Procédure generer_newsletter

BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 2 : Procédure generer_newsletter ');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    generer_newsletter;
    
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/

-- Vérification du résultat
SELECT 
    n.idNewsletter,
    n.dateNewsletter,
    COUNT(i.idImage) AS nb_images
FROM Newsletter n
LEFT JOIN Inclut inc ON n.idNewsletter = inc.idNewsletter
LEFT JOIN Image i ON inc.idImage = i.idImage
WHERE n.idNewsletter = (SELECT MAX(idNewsletter) FROM Newsletter)
GROUP BY n.idNewsletter, n.dateNewsletter;


-- TEST 3 : Procédure suggerer_images

BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 3 : Procédure suggerer_images ');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test pour l'utilisateur Alice (ID 1) - préfère Nature et Portrait
    suggerer_images(1);
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test pour l'utilisateur Bob (ID 2) - préfère Voyage et Architecture
    suggerer_images(2);
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Test pour un utilisateur sans préférences (Emma, ID 5)
    suggerer_images(5);
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/


-- TEST 4 : Trigger trg_limite_albums

DECLARE
    v_error_occurred BOOLEAN := FALSE;
BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 4 : Trigger trg_limite_albums');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Créer 10 albums pour un nouvel utilisateur (ID 9)
    INSERT INTO Utilisateur VALUES (
        seq_utilisateur.NEXTVAL, 'test_user', 'pass', 'Test', 'User', 
        TO_DATE('1990-01-01', 'YYYY-MM-DD'), 'test@test.fr', 'France', 0
    );
    
    DBMS_OUTPUT.PUT_LINE('Création de 10 albums pour le test...');
    FOR i IN 1..10 LOOP
        INSERT INTO Album VALUES (
            seq_album.NEXTVAL, 'Album Test ' || i, 'Test', SYSDATE, 'publique', 9
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('10 albums créés avec succès');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Tentative de création d'un 11ème album (doit échouer)
    DBMS_OUTPUT.PUT_LINE('Tentative de création d''un 11ème album...');
    BEGIN
        INSERT INTO Album VALUES (
            seq_album.NEXTVAL, 'Album Test 11', 'Test', SYSDATE, 'publique', 9
        );
        DBMS_OUTPUT.PUT_LINE('ERREUR : Le trigger n''a pas bloqué la création !');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('SUCCESS : Le trigger a bien bloqué la création');
            DBMS_OUTPUT.PUT_LINE('Message : ' || SQLERRM);
            v_error_occurred := TRUE;
    END;
    
    -- Nettoyage
    DELETE FROM Album WHERE idAlbum IN (
        SELECT idAlbum FROM Album WHERE idUtilisateur = 9
    );
    DELETE FROM Utilisateur WHERE idUtilisateur = 9;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/


-- TEST 5 : Trigger trg_archivage_image

DECLARE
    v_nb_archives_avant INTEGER;
    v_nb_archives_apres INTEGER;
BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 5 : Trigger trg_archivage_image');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Compter les images archivées avant
    SELECT COUNT(*) INTO v_nb_archives_avant FROM ImageArchivee;
    DBMS_OUTPUT.PUT_LINE('Nombre d''images archivées avant : ' || v_nb_archives_avant);
    
    -- Créer une image de test
    INSERT INTO Image VALUES (
        seq_image.NEXTVAL, 'Image Test', 'Pour test', SYSDATE, 'jpg', 
        1000, 'publique', 'France', 1, '/test.jpg', 1, 1
    );
    
    DECLARE
        v_id_test INTEGER;
    BEGIN
        SELECT MAX(idImage) INTO v_id_test FROM Image;
        DBMS_OUTPUT.PUT_LINE('Image de test créée (ID: ' || v_id_test || ')');
        
        -- Supprimer l'image (doit déclencher l'archivage)
        DELETE FROM Image WHERE idImage = v_id_test;
        DBMS_OUTPUT.PUT_LINE('Image supprimée');
    END;
    
    -- Compter les images archivées après
    SELECT COUNT(*) INTO v_nb_archives_apres FROM ImageArchivee;
    DBMS_OUTPUT.PUT_LINE('Nombre d''images archivées après : ' || v_nb_archives_apres);
    
    IF v_nb_archives_apres = v_nb_archives_avant + 1 THEN
        DBMS_OUTPUT.PUT_LINE('SUCCESS : L''image a bien été archivée');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ERREUR : L''archivage n''a pas fonctionné');
    END IF;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/


-- TEST 6 : Trigger trg_anti_spam_images

DECLARE
    v_id_album INTEGER;
    v_error_occurred BOOLEAN := FALSE;
BEGIN
    DBMS_OUTPUT.PUT_LINE(' TEST 6 : Trigger trg_anti_spam_images ');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    -- Utiliser l'album 1 (appartient à Alice)
    v_id_album := 1;
    
    DBMS_OUTPUT.PUT_LINE('Tentative d''ajout de 6 images en moins d''une seconde...');
    
    BEGIN
        FOR i IN 1..6 LOOP
            INSERT INTO Image VALUES (
                seq_image.NEXTVAL, 
                'Spam Test ' || i, 
                'Test anti-spam', 
                SYSDATE, 
                'jpg', 
                1000, 
                'publique', 
                'France', 
                1, 
                '/spam_test_' || i || '.jpg', 
                v_id_album, 
                1
            );
            
            IF i < 6 THEN
                DBMS_OUTPUT.PUT_LINE('  Image ' || i || ' insérée');
            END IF;
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('ERREUR : Le trigger n''a pas bloqué le spam !');
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('SUCCESS : Le trigger a détecté le spam à la 6ème image');
            DBMS_OUTPUT.PUT_LINE('Message : ' || SQLERRM);
            v_error_occurred := TRUE;
    END;
    
    -- Nettoyage
    DELETE FROM Image WHERE titre LIKE 'Spam Test%';
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE(' ');
END;
/


-- RESUME DES TESTS

DECLARE
    v_nb_functions INTEGER;
    v_nb_procedures INTEGER;
    v_nb_triggers INTEGER;
BEGIN
    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('RESUME DES TESTS');
    DBMS_OUTPUT.PUT_LINE(' ');
    
    SELECT COUNT(*) INTO v_nb_functions
    FROM USER_OBJECTS
    WHERE OBJECT_TYPE = 'FUNCTION' AND OBJECT_NAME = 'IMAGE_TO_JSON';
    
    SELECT COUNT(*) INTO v_nb_procedures
    FROM USER_OBJECTS
    WHERE OBJECT_TYPE = 'PROCEDURE' 
    AND OBJECT_NAME IN ('GENERER_NEWSLETTER', 'SUGGERER_IMAGES');
    
    SELECT COUNT(*) INTO v_nb_triggers
    FROM USER_TRIGGERS
    WHERE TRIGGER_NAME IN ('TRG_LIMITE_ALBUMS', 'TRG_ARCHIVAGE_IMAGE', 'TRG_ANTI_SPAM_IMAGES');
    
    DBMS_OUTPUT.PUT_LINE('Fonctions créées : ' || v_nb_functions || '/1');
    DBMS_OUTPUT.PUT_LINE('Procédures créées : ' || v_nb_procedures || '/2');
    DBMS_OUTPUT.PUT_LINE('Triggers créés : ' || v_nb_triggers || '/3');
    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('Tous les tests sont terminés !');
END;
/