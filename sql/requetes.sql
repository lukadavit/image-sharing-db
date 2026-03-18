-- REQUÊTES SQL
-- Base de données : Site de Partage d'Images

-- Configuration de l'affichage
SET LINESIZE 200
SET PAGESIZE 100
COL "Utilisateur" FORMAT A20
COL "Image" FORMAT A40
COL "Catégorie" FORMAT A20
COL "Image 1" FORMAT A40
COL "Image 2" FORMAT A40
COL "Catégorie Image 1" FORMAT A20
COL "Catégorie Image 2" FORMAT A20
COL "Observation" FORMAT A25


-- REQUETE 1 : Nombre d'images publiées par catégorie (2 dernières semaines)

SELECT 
    c.nomCategorie AS "Catégorie",
    COUNT(i.idImage) AS "Nombre d'images",
    ROUND(COUNT(i.idImage) * 100.0 / NULLIF(SUM(COUNT(i.idImage)) OVER(), 0), 2) AS "Pourcentage (%)"
FROM Categorie c
LEFT JOIN Image i ON c.idCategorie = i.idCategorie
    AND i.datePublication >= SYSDATE - 14
GROUP BY c.nomCategorie
ORDER BY COUNT(i.idImage) DESC, c.nomCategorie;

-- REQUETE 2 : Par utilisateur - nb albums, nb images, likes donnés/reçus

SELECT 
    u.login AS "Utilisateur",
    COUNT(DISTINCT a.idAlbum) AS "Nb Albums",
    COUNT(DISTINCT i.idImage) AS "Nb Images",
    COUNT(DISTINCT ld.idImage) AS "Likes Donnés",
    COUNT(DISTINCT lr.idUtilisateur) AS "Likes Reçus"
FROM Utilisateur u
LEFT JOIN Album a ON u.idUtilisateur = a.idUtilisateur
LEFT JOIN Image i ON a.idAlbum = i.idAlbum
LEFT JOIN LikeImage ld ON u.idUtilisateur = ld.idUtilisateur
LEFT JOIN LikeImage lr ON i.idImage = lr.idImage
GROUP BY u.idUtilisateur, u.login
ORDER BY COUNT(DISTINCT i.idImage) DESC;

-- REQUETE 3 : Likes par pays pour chaque image (différence max/min)

WITH LikesParPays AS (
    SELECT 
        i.idImage,
        i.titre,
        u.pays,
        COUNT(*) AS nb_likes
    FROM Image i
    JOIN LikeImage l ON i.idImage = l.idImage
    JOIN Utilisateur u ON l.idUtilisateur = u.idUtilisateur
    GROUP BY i.idImage, i.titre, u.pays
),
StatsParImage AS (
    SELECT 
        idImage,
        titre,
        MAX(nb_likes) AS max_likes,
        MIN(nb_likes) AS min_likes,
        MAX(nb_likes) - MIN(nb_likes) AS difference
    FROM LikesParPays
    GROUP BY idImage, titre
    HAVING COUNT(DISTINCT pays) > 1
)
SELECT 
    s.titre AS "Image",
    s.max_likes AS "Max Likes (pays)",
    s.min_likes AS "Min Likes (pays)",
    s.difference AS "Différence"
FROM StatsParImage s
WHERE s.difference > 0
ORDER BY s.difference DESC;

-- REQUETE 4 : Images ayant >= 2x la moyenne de leur catégorie

WITH LikesParImage AS (
    SELECT 
        i.idImage,
        i.titre,
        i.idCategorie,
        c.nomCategorie,
        COUNT(l.idUtilisateur) AS nb_likes
    FROM Image i
    LEFT JOIN LikeImage l ON i.idImage = l.idImage
    JOIN Categorie c ON i.idCategorie = c.idCategorie
    GROUP BY i.idImage, i.titre, i.idCategorie, c.nomCategorie
),
MoyenneParCategorie AS (
    SELECT 
        idCategorie,
        AVG(nb_likes) AS moyenne_likes
    FROM LikesParImage
    GROUP BY idCategorie
)
SELECT 
    l.titre AS "Image",
    l.nomCategorie AS "Catégorie",
    l.nb_likes AS "Nb Likes",
    ROUND(m.moyenne_likes, 2) AS "Moyenne Catégorie",
    ROUND(l.nb_likes / NULLIF(m.moyenne_likes, 0), 2) AS "Ratio (x fois moyenne)"
FROM LikesParImage l
JOIN MoyenneParCategorie m ON l.idCategorie = m.idCategorie
WHERE l.nb_likes >= 2 * m.moyenne_likes
AND l.nb_likes > 0
ORDER BY l.nb_likes DESC;

-- REQUETE 5 : Top 10 couples d'images likées ensemble

WITH CouplesLikes AS (
    SELECT 
        l1.idImage AS image1,
        l2.idImage AS image2,
        COUNT(DISTINCT l1.idUtilisateur) AS nb_utilisateurs_communs
    FROM LikeImage l1
    JOIN LikeImage l2 ON l1.idUtilisateur = l2.idUtilisateur
        AND l1.idImage < l2.idImage  -- Éviter les doublons (A,B) et (B,A)
    GROUP BY l1.idImage, l2.idImage
)
SELECT 
    i1.titre AS "Image 1",
    i2.titre AS "Image 2",
    cl.nb_utilisateurs_communs AS "Nb Utilisateurs",
    c1.nomCategorie AS "Catégorie Image 1",
    c2.nomCategorie AS "Catégorie Image 2",
    CASE 
        WHEN c1.idCategorie = c2.idCategorie 
        THEN 'Même catégorie' 
        ELSE 'Catégories différentes' 
    END AS "Observation"
FROM CouplesLikes cl
JOIN Image i1 ON cl.image1 = i1.idImage
JOIN Image i2 ON cl.image2 = i2.idImage
JOIN Categorie c1 ON i1.idCategorie = c1.idCategorie
JOIN Categorie c2 ON i2.idCategorie = c2.idCategorie
ORDER BY cl.nb_utilisateurs_communs DESC
FETCH FIRST 10 ROWS ONLY;
