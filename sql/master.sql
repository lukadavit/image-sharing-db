-- Configurer l'environnement
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET DEFINE OFF

-- ETAPE 1 : Suppression des tables
@@suppression_tables.sql

-- ETAPE 2 : Création des tables
@@creation_tables.sql

-- ETAPE 3 : Création des index
@@index_requetes.sql

-- ETAPE 4 : Insertion des données
@@insertion_donnees.sql

-- ETAPE 5 : Création des fonctions, procédures et triggers PL/SQL
@@plsql.sql

-- VERIFICATION FINALE
SELECT 'Utilisateur' AS Table_Name, COUNT(*) AS Nb_Lignes FROM Utilisateur
UNION ALL
SELECT 'Categorie', COUNT(*) FROM Categorie
UNION ALL
SELECT 'Label', COUNT(*) FROM Label
UNION ALL
SELECT 'Album', COUNT(*) FROM Album
UNION ALL
SELECT 'Image', COUNT(*) FROM Image
UNION ALL
SELECT 'ImageArchivee', COUNT(*) FROM ImageArchivee
UNION ALL
SELECT 'Newsletter', COUNT(*) FROM Newsletter
UNION ALL
SELECT 'EstMarquee', COUNT(*) FROM EstMarquee
UNION ALL
SELECT 'Commente', COUNT(*) FROM Commente
UNION ALL
SELECT 'LikeImage', COUNT(*) FROM LikeImage
UNION ALL
SELECT 'Prefere', COUNT(*) FROM Prefere
UNION ALL
SELECT 'Inclut', COUNT(*) FROM Inclut;