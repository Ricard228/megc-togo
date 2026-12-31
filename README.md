# Construire un MEGC à partir d’une MCS : le cas du Togo

Didacticiel pas à pas pour construire un modèle d’équilibre général calculable (MEGC) à partir d’une matrice de comptabilité sociale (MCS), sur un cas réel : la matrice du Togo pour 2022 (35 comptes) et le modèle MEGC-PROMAT (317 équations), écrit dans GAMS.

**Auteur : Kossi Nevame AGBENU**

**Page du didacticiel, avec la vidéo lisible dans le navigateur : https://ricard228.github.io/megc-togo/**

## Contenu

| Dossier | Fichier | Description |
|---|---|---|
| `Didacticiel/` | [Didacticiel_MEGC.pdf](Didacticiel/Didacticiel_MEGC.pdf), [.docx](Didacticiel/Didacticiel_MEGC.docx) | Le didacticiel : 51 pages, 14 chapitres, 32 équations, 34 tableaux, 16 figures |
| | [MCS_et_calibrage_MEGC.xlsx](Didacticiel/MCS_et_calibrage_MEGC.xlsx) | La matrice, la standardisation, le calibrage, la méthode RAS et le taux de rentabilité, en formules |
| `Video_et_presentation/` | [Video_MEGC.mp4](Video_et_presentation/Video_MEGC.mp4) | La vidéo animée (35 minutes, 1080p, version allégée pour le web) |
| | [Presentation_MEGC_commentee.pptx](Video_et_presentation/Presentation_MEGC_commentee.pptx) | Le PowerPoint animé avec la voix : il défile seul |
| | [Presentation_MEGC_a_presenter.pptx](Video_et_presentation/Presentation_MEGC_a_presenter.pptx) | Le même sans la voix, à présenter au clic ; commentaire dans les notes |
| | [Texte_du_commentaire.txt](Video_et_presentation/Texte_du_commentaire.txt) | Le texte dit dans la vidéo, avec le minutage |
| `Programme_GAMS/` | [megc_didactique.gms](Programme_GAMS/megc_didactique.gms) | Le programme, en dix étapes commentées |
| | [mcs_togo.inc](Programme_GAMS/mcs_togo.inc), [chocs_promat.inc](Programme_GAMS/chocs_promat.inc) | La matrice et les chocs du programme d’irrigation, lus par le programme |
| | [megc_didactique.lst](Programme_GAMS/megc_didactique.lst), [.gdx](Programme_GAMS/megc_didactique.gdx) | Le listing et les résultats de l’exécution de référence |

## Les dix étapes

1. Définir les comptes de la matrice
2. Lire la matrice et vérifier son équilibre
3. Standardiser : prix égaux à 1, volumes, taux, coefficients
4. Choisir les élasticités
5. Calibrer les paramètres
6. Écrire les équations
7. Boucler le modèle
8. Simuler un choc
9. Contrôler : matrice reproduite, loi de Walras, homogénéité
10. Interpréter les résultats et chiffrer la rentabilité

## Exécuter le modèle

Placer les trois fichiers `megc_didactique.gms`, `mcs_togo.inc` et `chocs_promat.inc` dans un même dossier, ouvrir le premier dans GAMS Studio, puis appuyer sur F9. L’exécution dure quelques secondes ; la licence de démonstration de GAMS suffit.

Le programme fait huit résolutions : la référence, le test d’homogénéité, trois exercices (droit de douane du riz supprimé ; prix mondial des produits de rente + 20 % ; productivité vivrière + 5 %) et trois simulations du programme d’irrigation. Il s’arrête si la matrice n’est pas équilibrée ou si un test de validation échoue.

## À savoir

- La matrice a été construite pour 2022. Ses agrégats reproduisent les comptes nationaux (série INSEED base 2016), la balance des paiements (BCEAO) et les recettes fiscales (OCDE). Une partie de sa structure interne repose sur des clés de répartition qui sont des hypothèses : le chapitre 4 du didacticiel dit ce qui est vérifié et ce qui ne l’est pas.
- Les exercices 1 à 3 sont des simulations d’apprentissage, pas des recommandations de politique économique.
- La vidéo utilise une voix de synthèse.
