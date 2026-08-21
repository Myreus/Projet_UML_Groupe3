-- Nombre de candidatures reçues par offre active
SELECT o.Id_Offer,
       o.Title_Offer,
       COUNT(a.Id_Candidate) AS nb_candidatures
FROM Offers o
LEFT JOIN Apply a ON a.Id_Offer = o.Id_Offer
WHERE o.Archived_Offer = 0
GROUP BY o.Id_Offer, o.Title_Offer
ORDER BY nb_candidatures DESC;

-- Nombre de candidatures reçues par offre active ou archivée
SELECT o.Id_Offer,
       o.Title_Offer,
       COUNT(a.Id_Candidate) AS nb_candidatures
FROM Offers o
LEFT JOIN Apply a ON a.Id_Offer = o.Id_Offer
GROUP BY o.Id_Offer, o.Title_Offer
ORDER BY nb_candidatures DESC;

-- Nombre de candidatures reçues par offre archivée
SELECT o.Id_Offer,
       o.Title_Offer,
       COUNT(a.Id_Candidate) AS nb_candidatures
FROM Offers o
LEFT JOIN Apply a ON a.Id_Offer = o.Id_Offer
WHERE o.Archived_Offer = 1
GROUP BY o.Id_Offer, o.Title_Offer
ORDER BY nb_candidatures DESC;

-- Nombre moyen d’entretiens par candidat
SELECT AVG(COALESCE(t.nb_entretiens, 0)) AS nb_moyen_entretiens_par_candidat
FROM Candidates c
LEFT JOIN (
    SELECT Id_Candidate,
           COUNT(*) AS nb_entretiens
    FROM Participate
    GROUP BY Id_Candidate
) t ON t.Id_Candidate = c.Id_Candidate;

-- Répartition des candidats par statut de recrutement
SELECT rs.Name_Recruitment_Status,
       COUNT(c.Id_Candidate) AS nb_candidats
FROM Candidates c
JOIN Recruitment_Status rs
  ON rs.Id_Recruitment_Status = c.Id_Recruitment_Status
GROUP BY rs.Id_Recruitment_Status, rs.Name_Recruitment_Status
ORDER BY nb_candidats DESC;

-- Taux de candidats ayant passé au moins un entretien
SELECT ROUND(
         100 * COUNT(DISTINCT p.Id_Candidate)
         / NULLIF(COUNT(DISTINCT c.Id_Candidate), 0),
         2
       ) AS taux_candidats_avec_entretien_pct
FROM Candidates c
LEFT JOIN Participate p ON p.Id_Candidate = c.Id_Candidate;

-- Nombre d’offres publiées par département
SELECT d.Name_Department,
       COUNT(o.Id_Offer) AS nb_offres
FROM Offers o
JOIN Department d ON d.Id_Department = o.Id_Department
GROUP BY d.Id_Department, d.Name_Department
ORDER BY nb_offres DESC;

-- Taux de conversion "reçue" à "validé" par offre
SELECT o.Id_Offer,
       o.Title_Offer,
       COUNT(DISTINCT a.Id_Candidate) AS nb_recus,
       COUNT(DISTINCT CASE WHEN rs.Name_Recruitment_Status = 'validé' THEN c.Id_Candidate END) AS nb_valides,
       ROUND(
         100 * COUNT(DISTINCT CASE WHEN rs.Name_Recruitment_Status = 'validé' THEN c.Id_Candidate END)
         / NULLIF(COUNT(DISTINCT a.Id_Candidate), 0),
         2
       ) AS taux_conversion_pct
FROM Offers o
LEFT JOIN Apply a ON a.Id_Offer = o.Id_Offer
LEFT JOIN Candidates c ON c.Id_Candidate = a.Id_Candidate
LEFT JOIN Recruitment_Status rs ON rs.Id_Recruitment_Status = c.Id_Recruitment_Status
GROUP BY o.Id_Offer, o.Title_Offer
ORDER BY taux_conversion_pct DESC;

-- Nombre de candidatures par type d'offre et par mois
SELECT ot.Name_Offer_Type,
       DATE_FORMAT(a.Applied_Date, '%Y-%m') AS mois,
       COUNT(*) AS nb_candidatures
FROM Apply a
JOIN Offers o ON o.Id_Offer = a.Id_Offer
JOIN Offer_Type ot ON ot.Id_Offer_Type = o.Id_Offer_Type
GROUP BY ot.Id_Offer_Type, ot.Name_Offer_Type, DATE_FORMAT(a.Applied_Date, '%Y-%m')
ORDER BY ot.Name_Offer_Type, mois;