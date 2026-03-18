-- Script d'insertion de données de test
-- Base de données : Site de Partage d'Images
-- DATES MODIFIÉES : Images dans les 2 dernières semaines

-- INSERTION 1 : UTILISATEURS
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'alice_photo', 'pass123', 'Dupont', 'Alice', TO_DATE('1995-03-15', 'YYYY-MM-DD'), 'alice.dupont@email.fr', 'France', 1);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'bob_travel', 'pass456', 'Martin', 'Bob', TO_DATE('1988-07-22', 'YYYY-MM-DD'), 'bob.martin@email.fr', 'France', 0);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'clara_art', 'pass789', 'Dubois', 'Clara', TO_DATE('1992-11-08', 'YYYY-MM-DD'), 'clara.dubois@email.fr', 'Belgique', 1);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'david_nature', 'pass321', 'Moreau', 'David', TO_DATE('1990-05-30', 'YYYY-MM-DD'), 'david.moreau@email.fr', 'Suisse', 1);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'emma_city', 'pass654', 'Bernard', 'Emma', TO_DATE('1998-01-12', 'YYYY-MM-DD'), 'emma.bernard@email.fr', 'France', 0);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'frank_sport', 'pass987', 'Petit', 'Frank', TO_DATE('1985-09-25', 'YYYY-MM-DD'), 'frank.petit@email.fr', 'Canada', 1);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'grace_food', 'pass147', 'Roux', 'Grace', TO_DATE('1993-12-03', 'YYYY-MM-DD'), 'grace.roux@email.fr', 'France', 1);
INSERT INTO Utilisateur VALUES (seq_utilisateur.NEXTVAL, 'hugo_tech', 'pass258', 'Laurent', 'Hugo', TO_DATE('1991-06-18', 'YYYY-MM-DD'), 'hugo.laurent@email.fr', 'France', 0);


-- INSERTION 2 : CATEGORIES
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Nature');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Architecture');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Art');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Portrait');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Animaux');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Voyage');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Sport');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Gastronomie');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Technologie');
INSERT INTO Categorie VALUES (seq_categorie.NEXTVAL, 'Mode');


-- INSERTION 3 : LABELS
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'paysage');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'montagne');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'mer');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'urbain');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'moderne');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'vintage');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'couleur');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'noir_et_blanc');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'macro');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'panorama');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'nuit');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'lever_soleil');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'coucher_soleil');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'hiver');
INSERT INTO Label VALUES (seq_label.NEXTVAL, 'ete');

-- INSERTION 4 : ALBUMS
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Vacances en Provence', 'Photos de mes vacances', SYSDATE - 10, 'publique', 1);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Portraits Famille', 'Collection de portraits familiaux', SYSDATE - 15, 'privee', 1);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Tour du Monde', 'Mes voyages autour du monde', SYSDATE - 20, 'publique', 2);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Architecture Moderne', 'Batiments contemporains', SYSDATE - 18, 'publique', 2);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Galerie Artistique', 'Oeuvres d''art diverses', SYSDATE - 12, 'publique', 3);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Street Art', 'Art urbain et graffitis', SYSDATE - 8, 'publique', 3);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Faune Sauvage', 'Animaux dans leur habitat naturel', SYSDATE - 14, 'publique', 4);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Forets et Montagnes', 'Paysages naturels', SYSDATE - 5, 'publique', 4);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Paris by Night', 'Paris la nuit', SYSDATE - 25, 'publique', 5);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Sports Extremes', 'Action et adrenaline', SYSDATE - 11, 'publique', 6);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Cuisine du Monde', 'Plats et recettes', SYSDATE - 9, 'publique', 7);
INSERT INTO Album VALUES (seq_album.NEXTVAL, 'Tech & Innovation', 'Nouvelles technologies', SYSDATE - 7, 'publique', 8);


-- INSERTION 5 : IMAGES (avec dates dans les 2 dernières semaines)
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Champs de Lavande', 'Magnifique champ de lavande en Provence', SYSDATE - 10, 'jpg', 2048000, 'publique', 'France', 1, '/images/lavande_provence.jpg', 1, 1);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Village Perche', 'Petit village provencal', SYSDATE - 9, 'jpg', 1856000, 'publique', 'France', 1, '/images/village_provence.jpg', 1, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Coucher de Soleil Calanques', 'Sunset sur les calanques', SYSDATE - 8, 'jpg', 2304000, 'publique', 'France', 1, '/images/calanques_sunset.jpg', 1, 1);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Portrait Grand-Mere', 'Portrait de ma grand-mere', SYSDATE - 15, 'png', 1024000, 'privee', 'France', 0, '/images/portrait_gm.png', 2, 4);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Tokyo Tower', 'Tour de Tokyo illuminee', SYSDATE - 7, 'jpg', 2560000, 'publique', 'Japon', 1, '/images/tokyo_tower.jpg', 3, 6);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Temple Angkor', 'Temple d''Angkor Wat au Cambodge', SYSDATE - 6, 'jpg', 3072000, 'publique', 'Cambodge', 1, '/images/angkor_temple.jpg', 3, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Plage Maldives', 'Plage paradisiaque aux Maldives', SYSDATE - 5, 'jpg', 2816000, 'publique', 'Maldives', 1, '/images/maldives_beach.jpg', 3, 1);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Burj Khalifa', 'Plus haute tour du monde', SYSDATE - 13, 'jpg', 1920000, 'publique', 'Emirats Arabes Unis', 1, '/images/burj_khalifa.jpg', 4, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Musee Guggenheim', 'Musee Guggenheim Bilbao', SYSDATE - 12, 'jpg', 2240000, 'publique', 'Espagne', 1, '/images/guggenheim.jpg', 4, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Abstract Colors', 'Composition abstraite coloree', SYSDATE - 11, 'png', 1536000, 'publique', 'Belgique', 1, '/images/abstract_colors.png', 5, 3);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Sculpture Moderne', 'Sculpture contemporaine', SYSDATE - 10, 'jpg', 1792000, 'publique', 'Belgique', 1, '/images/sculpture_moderne.jpg', 5, 3);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Graffiti Bruxelles', 'Street art a Bruxelles', SYSDATE - 8, 'jpg', 2048000, 'publique', 'Belgique', 1, '/images/graffiti_bxl.jpg', 6, 3);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Ours Brun', 'Ours dans la foret', SYSDATE - 4, 'jpg', 2560000, 'publique', 'Suisse', 1, '/images/ours_brun.jpg', 7, 5);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Aigle Royal', 'Aigle en vol', SYSDATE - 3, 'jpg', 2304000, 'publique', 'Suisse', 1, '/images/aigle_royal.jpg', 7, 5);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Renard Roux', 'Renard dans la neige', SYSDATE - 2, 'jpg', 1856000, 'publique', 'Suisse', 1, '/images/renard_roux.jpg', 7, 5);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Foret Automne', 'Foret en automne', SYSDATE - 5, 'jpg', 2816000, 'publique', 'Suisse', 1, '/images/foret_automne.jpg', 8, 1);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Mont Blanc', 'Sommet du Mont Blanc', SYSDATE - 4, 'jpg', 3072000, 'publique', 'Suisse', 1, '/images/mont_blanc.jpg', 8, 1);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Tour Eiffel Illuminee', 'Tour Eiffel la nuit', SYSDATE - 25, 'jpg', 2048000, 'publique', 'France', 1, '/images/eiffel_night.jpg', 9, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Champs Elysees', 'Avenue des Champs Elysees', SYSDATE - 24, 'jpg', 1920000, 'publique', 'France', 1, '/images/champs_elysees.jpg', 9, 2);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Snowboard Jump', 'Saut en snowboard', SYSDATE - 11, 'jpg', 2304000, 'publique', 'Canada', 1, '/images/snowboard_jump.jpg', 10, 7);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Escalade Falaise', 'Escalade en falaise', SYSDATE - 10, 'jpg', 2048000, 'publique', 'Canada', 1, '/images/climbing.jpg', 10, 7);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Ramen Japonais', 'Bowl de ramen', SYSDATE - 9, 'jpg', 1536000, 'publique', 'France', 1, '/images/ramen.jpg', 11, 8);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Macarons Parisiens', 'Assortiment de macarons', SYSDATE - 8, 'jpg', 1792000, 'publique', 'France', 1, '/images/macarons.jpg', 11, 8);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Circuit Imprime', 'Gros plan sur circuit', SYSDATE - 7, 'png', 2048000, 'publique', 'France', 1, '/images/circuit.png', 12, 9);
INSERT INTO Image VALUES (seq_image.NEXTVAL, 'Robot IA', 'Robot intelligent', SYSDATE - 6, 'jpg', 2304000, 'publique', 'France', 1, '/images/robot_ia.jpg', 12, 9);


-- INSERTION 6 : ASSOCIATIONS EST_MARQUEE
INSERT INTO EstMarquee VALUES (1, 1);
INSERT INTO EstMarquee VALUES (1, 7);
INSERT INTO EstMarquee VALUES (1, 15);
INSERT INTO EstMarquee VALUES (5, 4);
INSERT INTO EstMarquee VALUES (5, 11);
INSERT INTO EstMarquee VALUES (6, 1);
INSERT INTO EstMarquee VALUES (6, 6);
INSERT INTO EstMarquee VALUES (7, 3);
INSERT INTO EstMarquee VALUES (7, 13);
INSERT INTO EstMarquee VALUES (17, 2);
INSERT INTO EstMarquee VALUES (17, 10);
INSERT INTO EstMarquee VALUES (17, 14);


-- INSERTION 7 : COMMENTAIRES (dates récentes)
INSERT INTO Commente VALUES (2, 1, 'Magnifique photo ! Les couleurs sont superbes.', SYSDATE - 9);
INSERT INTO Commente VALUES (3, 1, 'J''adore la Provence, cette photo me donne envie d''y retourner !', SYSDATE - 8);
INSERT INTO Commente VALUES (4, 1, 'Quelle belle lumiere !', SYSDATE - 7);
INSERT INTO Commente VALUES (1, 5, 'Tokyo de nuit, c''est magique !', SYSDATE - 6);
INSERT INTO Commente VALUES (5, 5, 'J''aimerais tellement visiter le Japon !', SYSDATE - 5);
INSERT INTO Commente VALUES (1, 7, 'Le paradis sur terre...', SYSDATE - 4);
INSERT INTO Commente VALUES (7, 7, 'Incroyable ! Quelle eau turquoise !', SYSDATE - 3);
INSERT INTO Commente VALUES (5, 13, 'Impressionnant ! Tu etais a quelle distance ?', SYSDATE - 3);
INSERT INTO Commente VALUES (6, 13, 'Magnifique cliche de la faune sauvage', SYSDATE - 2);


-- INSERTION 8 : LIKES (dates récentes)
INSERT INTO LikeImage VALUES (2, 1, SYSDATE - 9);
INSERT INTO LikeImage VALUES (3, 1, SYSDATE - 8);
INSERT INTO LikeImage VALUES (4, 1, SYSDATE - 7);
INSERT INTO LikeImage VALUES (5, 1, SYSDATE - 6);
INSERT INTO LikeImage VALUES (6, 1, SYSDATE - 5);
INSERT INTO LikeImage VALUES (1, 5, SYSDATE - 7);
INSERT INTO LikeImage VALUES (3, 5, SYSDATE - 6);
INSERT INTO LikeImage VALUES (5, 5, SYSDATE - 5);
INSERT INTO LikeImage VALUES (1, 7, SYSDATE - 5);
INSERT INTO LikeImage VALUES (3, 7, SYSDATE - 4);
INSERT INTO LikeImage VALUES (4, 7, SYSDATE - 3);
INSERT INTO LikeImage VALUES (7, 7, SYSDATE - 2);
INSERT INTO LikeImage VALUES (1, 13, SYSDATE - 4);
INSERT INTO LikeImage VALUES (2, 13, SYSDATE - 3);
INSERT INTO LikeImage VALUES (5, 13, SYSDATE - 2);
INSERT INTO LikeImage VALUES (6, 13, SYSDATE - 1);
INSERT INTO LikeImage VALUES (1, 17, SYSDATE - 4);
INSERT INTO LikeImage VALUES (2, 17, SYSDATE - 3);
INSERT INTO LikeImage VALUES (3, 17, SYSDATE - 2);
INSERT INTO LikeImage VALUES (1, 3, SYSDATE - 8);
INSERT INTO LikeImage VALUES (4, 6, SYSDATE - 6);
INSERT INTO LikeImage VALUES (6, 20, SYSDATE - 11);
INSERT INTO LikeImage VALUES (7, 22, SYSDATE - 9);


-- INSERTION 9 : PREFERENCES
INSERT INTO Prefere VALUES (1, 1);
INSERT INTO Prefere VALUES (1, 4);
INSERT INTO Prefere VALUES (2, 6);
INSERT INTO Prefere VALUES (2, 2);
INSERT INTO Prefere VALUES (3, 3);
INSERT INTO Prefere VALUES (4, 1);
INSERT INTO Prefere VALUES (4, 5);
INSERT INTO Prefere VALUES (5, 2);
INSERT INTO Prefere VALUES (6, 7);
INSERT INTO Prefere VALUES (7, 8);
INSERT INTO Prefere VALUES (8, 9);


-- INSERTION 10 : NEWSLETTERS (dates récentes)
INSERT INTO Newsletter VALUES (seq_newsletter.NEXTVAL, SYSDATE - 3, 'Newsletter Semaine - Les meilleures photos Nature de la semaine ! Decouvrez les 20 images les plus likees.');
INSERT INTO Newsletter VALUES (seq_newsletter.NEXTVAL, SYSDATE - 1, 'Newsletter Semaine - Special Voyage ! Les destinations les plus populaires cette semaine.');


-- INSERTION 11 : INCLUT (Newsletter - Images)
INSERT INTO Inclut VALUES (1, 1, 1);
INSERT INTO Inclut VALUES (1, 7, 2);
INSERT INTO Inclut VALUES (1, 17, 3);
INSERT INTO Inclut VALUES (1, 16, 4);
INSERT INTO Inclut VALUES (1, 3, 5);
INSERT INTO Inclut VALUES (2, 5, 1);
INSERT INTO Inclut VALUES (2, 6, 2);
INSERT INTO Inclut VALUES (2, 7, 3);


COMMIT;