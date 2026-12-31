# Trois didacticiels de modélisation économique : le cas du Togo

Trois didacticiels pas à pas, chacun avec un document, un classeur Excel, un programme GAMS exécuté, une vidéo animée et une présentation PowerPoint. Ils s’appuient sur trois modèles réels qui évaluent les actions d’irrigation du Programme de modernisation de l’agriculture au Togo (ProMAT).

**Auteur : Kossi Nevame AGBENU**

| Didacticiel | Page avec la vidéo lisible dans le navigateur | Dossier |
|---|---|---|
| Construire un modèle d’équilibre général calculable (MEGC) à partir d’une matrice de comptabilité sociale | https://ricard228.github.io/megc-togo/ | racine du dépôt |
| Construire un modèle de programmation mathématique agricole (modèle PROMAT-IRRIG) | https://ricard228.github.io/megc-togo/pm/ | [`pm/`](pm/) |
| Construire un modèle d’équilibre partiel multi-marchés (modèle PROMAT-EP) | https://ricard228.github.io/megc-togo/ep/ | [`ep/`](ep/) |

## 1. Équilibre général : construire un MEGC à partir d’une MCS

La matrice du Togo pour 2022 (35 comptes) et le modèle MEGC-PROMAT (317 équations), écrit dans GAMS.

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

Les dix étapes : définir les comptes ; lire la matrice et vérifier son équilibre ; standardiser ; choisir les élasticités ; calibrer ; écrire les équations ; boucler le modèle ; simuler un choc ; contrôler (matrice reproduite, loi de Walras, homogénéité) ; interpréter et chiffrer la rentabilité.

Pour exécuter : placer `megc_didactique.gms`, `mcs_togo.inc` et `chocs_promat.inc` dans un même dossier, ouvrir le premier dans GAMS Studio, puis F9.

## 2. Programmation mathématique : le modèle PROMAT-IRRIG

Cinq régions, cinq cultures, quatre systèmes de production, six scénarios. Les marges par hectare, le modèle linéaire naïf, le calibrage par programmation mathématique positive, les prix implicites, la valeur actuelle nette et le taux de rentabilité.

| Dossier | Fichier | Description |
|---|---|---|
| `pm/Didacticiel/` | [Didacticiel_PM.pdf](pm/Didacticiel/Didacticiel_PM.pdf), [.docx](pm/Didacticiel/Didacticiel_PM.docx) | Le didacticiel : 53 pages, 14 chapitres, 42 équations, 41 tableaux, 24 figures |
| | [Calculs_PM.xlsx](pm/Didacticiel/Calculs_PM.xlsx) | Les marges, le calibrage, la demande de légumes, les flux et le taux de rentabilité, en formules comparées à GAMS |
| `pm/Video_et_presentation/` | [Video_PM.mp4](pm/Video_et_presentation/Video_PM.mp4) | La vidéo animée (21 minutes, 1080p, version allégée pour le web) |
| | [Presentation_PM_commentee.pptx](pm/Video_et_presentation/Presentation_PM_commentee.pptx), [à présenter](pm/Video_et_presentation/Presentation_PM_a_presenter.pptx) | Le PowerPoint animé, avec ou sans la voix |
| | [Texte_du_commentaire.txt](pm/Video_et_presentation/Texte_du_commentaire.txt) | Le texte dit dans la vidéo |
| `pm/Programme_GAMS/` | [pm_didactique.gms](pm/Programme_GAMS/pm_didactique.gms) | Le modèle de l’article, inchangé, plus cinq étapes pédagogiques |
| | [pm_didactique.lst](pm/Programme_GAMS/pm_didactique.lst), [.gdx](pm/Programme_GAMS/pm_didactique.gdx) | Le listing et les résultats de l’exécution de référence |

Pour exécuter : ouvrir `pm_didactique.gms` dans GAMS Studio, puis F9 (environ 40 secondes, 1 582 résolutions).

## 3. Équilibre partiel : le modèle PROMAT-EP

Six produits vivriers, trois états du climat, vingt années, cinq scénarios, un problème de complémentarité de 821 équations résolu par PATH. Le mini-modèle à un marché, les élasticités et les pentes, le calibrage, le bien-être par agent.

| Dossier | Fichier | Description |
|---|---|---|
| `ep/Didacticiel/` | [Didacticiel_EP.pdf](ep/Didacticiel/Didacticiel_EP.pdf), [.docx](ep/Didacticiel/Didacticiel_EP.docx) | Le didacticiel : 58 pages, 13 chapitres, 46 équations, 48 tableaux, 21 figures |
| | [Calculs_EP.xlsx](ep/Didacticiel/Calculs_EP.xlsx) | Le mini-modèle, les pentes, le calibrage, les marchés, le bien-être et les flux, en formules comparées à GAMS |
| `ep/Video_et_presentation/` | [Video_EP.mp4](ep/Video_et_presentation/Video_EP.mp4) | La vidéo animée (21 minutes, 1080p, version allégée pour le web) |
| | [Presentation_EP_commentee.pptx](ep/Video_et_presentation/Presentation_EP_commentee.pptx), [à présenter](ep/Video_et_presentation/Presentation_EP_a_presenter.pptx) | Le PowerPoint animé, avec ou sans la voix |
| | [Texte_du_commentaire.txt](ep/Video_et_presentation/Texte_du_commentaire.txt) | Le texte dit dans la vidéo |
| `ep/Programme_GAMS/` | [ep_didactique.gms](ep/Programme_GAMS/ep_didactique.gms) | Le modèle de l’article, inchangé, plus quatre étapes pédagogiques |
| | [ep_didactique.lst](ep/Programme_GAMS/ep_didactique.lst), [.gdx](ep/Programme_GAMS/ep_didactique.gdx) | Le listing et les résultats de l’exécution de référence |

Pour exécuter : ouvrir `ep_didactique.gms` dans GAMS Studio, puis F9 (environ 1 minute 15 : 524 calibrages et 1 597 équilibres).

## À savoir

- La licence de démonstration de GAMS suffit pour les trois programmes.
- Les données portent un statut : lue dans la source primaire, source secondaire, dérivée par calcul, ou hypothèse. Les hypothèses sont signalées dans chaque didacticiel et testées en analyse de sensibilité.
- La matrice de comptabilité sociale a été construite pour 2022 : ses agrégats reproduisent les comptes nationaux, la balance des paiements et les recettes fiscales, mais une partie de sa structure interne repose sur des hypothèses (chapitre 4 du didacticiel MEGC).
- Les trois modèles donnent le même classement des scénarios : aucun n’atteint le seuil de rentabilité de 6 %, et le scénario tout en bas-fonds s’en approche le plus.
- Les exercices sont des simulations d’apprentissage, pas des recommandations de politique économique.
- Les vidéos utilisent une voix de synthèse.
