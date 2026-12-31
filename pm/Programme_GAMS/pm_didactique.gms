$title PROMAT-IRRIG, version didactique : construire pas a pas un modele de programmation mathematique agricole

$onText
PROGRAMME DIDACTIQUE - Auteur : Kossi Nevame AGBENU
C est le modele de l article, sans aucun changement dans ses equations ni dans ses
donnees. On y a ajoute cinq etapes pedagogiques, reperees par des lettres :
  A. les marges par hectare, puis un modele lineaire NAIF, sans calibrage
  B. la verification, culture par culture, que le modele calibre reproduit l annee
     de reference (condition du premier ordre ecrite a la main)
  C. un exercice : le prix du mais monte de 5 %
  D. les prix implicites (valeurs duales) de la terre amenagee et de l eau
  E. le tableau des flux annee par annee et la dichotomie du taux de rentabilite
Lire le didacticiel en parallele : chaque etape y est expliquee, chiffres a l appui.

Modele regional de programmation mathematique du secteur agricole togolais,
couple a une analyse couts-avantages, pour l evaluation ex ante des actions
d irrigation du Programme de Modernisation de l Agriculture au Togo
(ProMAT 2025-2034).

Etapes du programme
  1. Donnees : 5 regions, 5 cultures, 4 systemes, 2 saisons, 3 etats climatiques
  2. Calibrage par programmation mathematique positive (Howitt, 1995) : PL
  3. Modele de simulation (PNL) : surplus economique espere, demande de legumes
     a prix endogene, terres, eau, amenagements
  4. Scenarios : REF, P1 (phase 1 Banque mondiale), CN (cible nationale 2030),
     BF et IR (budget de P1 tout en bas-fonds / tout en irrigation), OPT
  5. Sensibilite (18 chocs) et simulations de Monte-Carlo (500 tirages)
  6. Analyse couts-avantages sur 20 ans : VAN, TRE, ratio avantages-couts

Unites : superficies en 1000 ha ; productions en 1000 t ; prix en FCFA/kg ;
charges en 1000 FCFA/ha ; valeurs en millions de FCFA ; eau en 1000 m3/ha.

Version 2 (31 decembre 2026) : toutes les donnees ont ete reverifiees dans leurs
sources. Chaque valeur porte son statut : [V] lue dans la source primaire,
[S] source secondaire ou compilateur officiel, [D] derivee par calcul de donnees
verifiees, [H] hypothese des auteurs testee en sensibilite. Le registre complet
(valeur, source, page, calcul) figure dans l annexe C de l article.
$offText

$eolCom //
$if not set NMC $set NMC 500
option limRow = 0, limCol = 0, solPrint = off, decimals = 3;
option nlp = conopt, lp = cplex;

* ----------------------------------------------------------------------------
* 1. ENSEMBLES
* ----------------------------------------------------------------------------
Sets
   r     'regions economiques'
         / MAR 'Maritime', PLA 'Plateaux', CEN 'Centrale', KAR 'Kara', SAV 'Savanes' /
   c     'cultures'
         / riz 'riz paddy', mais, sorgho, soja, legumes 'maraichage (tomate, oignon, piment)' /
   g(c)  'produits a prix exogene'            / riz, mais, sorgho, soja /
   t     'systemes de production'
         / plu 'pluvial strict', bft 'bas-fond traditionnel',
           bfa 'bas-fond amenage', irr 'irrigation a maitrise totale' /
   i(t)  'systemes amenages par le programme' / bfa, irr /
   s     'saisons'                            / hiv 'saison des pluies', cs 'contre-saison' /
   k     'etats climatiques'                  / sec 'annee seche', nor 'annee normale', hum 'annee humide' /
   a(c,t,s) 'activites possibles'
         / (riz,mais,sorgho,soja).plu.hiv
           riz.bft.hiv
           riz.bfa.hiv, (legumes,mais).bfa.cs
           (riz,mais,soja).irr.hiv, (riz,mais,legumes).irr.cs /
   pmp(c) 'cultures pluviales calibrees par PMP' / mais, sorgho, soja /
   sc    'scenarios'
         / REF 'sans programme'
           P1  'phase 1 : 1 200 ha irrigues + 6 000 ha de bas-fonds'
           CN  'cible nationale : 6 000 ha irrigues + 6 500 ha de bas-fonds'
           BF  'budget de P1 entierement en bas-fonds'
           IR  'budget de P1 entierement en irrigation'
           OPT 'budget de P1, repartition optimisee par le modele' /
   sx(sc) 'scenarios avec programme'           / P1, CN, BF, IR, OPT /
   y     'annees de l analyse couts-avantages' / y1*y20 /
   dr    'taux d actualisation'                / t06 '6 %', t10 '10 %', t12 '12 %' /
   u     'jeux de parametres'                  / base, s1*s18, n1*n%NMC% /
   us(u) 'analyses de sensibilite'             / s1*s18 /
   un(u) 'tirages de Monte-Carlo'              / n1*n%NMC% /
   it    'iterations de la dichotomie du TRE'  / it1*it60 /
   scu(u,sc) 'scenarios resolus pour chaque jeu de parametres' ;

Alias (y,yy), (r,rr);

Set ulab(us) 'libelle des chocs de sensibilite'
   / s1  'cout d investissement + 30 %'
     s2  'cout d investissement + 57 % (derive observee en basse vallee du Mono)'
     s3  'cout d investissement - 30 %'
     s4  'rendements des systemes amenages - 20 %'
     s5  'rendements des systemes amenages + 20 %'
     s6  'prix des legumes - 30 %'
     s7  'prix du riz - 20 %'
     s8  'taux de mise en valeur de 60 % au lieu de 80 %'
     s9  'retard supplementaire de 2 ans des travaux'
     s10 'travail valorise au salaire de marche'
     s11 'secheresses deux fois plus frequentes'
     s12 'demande de legumes moins elastique (-0,4)'
     s13 'demande de legumes plus elastique (-1,5)'
     s14 'bas-fonds deja cultives a 100 %'
     s15 'marche des legumes de 190 000 t (substitution aux importations d oignon)'
     s16 'charges des legumes + 30 %'
     s17 'entretien annuel double'
     s18 'riz de bas-fond amenage a 3,0 t/ha (niveau observe par le PADAT)' / ;

scu('base',sc) = yes;
scu(us,sc)$(sameas(sc,'REF') or sameas(sc,'P1') or sameas(sc,'BF') or sameas(sc,'IR')) = yes;
scu(un,sc)$(sameas(sc,'REF') or sameas(sc,'P1') or sameas(sc,'BF')) = yes;

* ----------------------------------------------------------------------------
* 2. DONNEES
* ----------------------------------------------------------------------------
Parameter anat(c) 'superficies nationales pluviales (1000 ha) [V] UEMOA-SIAR, moyenne des recoltes 2024 et 2025'
   / riz 70.77, mais 832.92, sorgho 350.12, soja 272.53 / ;
* riz : 110,57 milliers d ha au total, repartis selon la SNDR (pluvial 64 %, bas-fonds 34 %) [D]
Scalar abft 'riz de bas-fond non amenage, national (1000 ha) [D] 110,57 x 34 % - 2,578' / 35.02 / ;

Table shr(r,c) 'parts regionales [D] production par region 2020-2022 (APHLIS) ; soja [H]'
          riz     mais    sorgho   soja
   MAR    0.105   0.155   0.011    0.01
   PLA    0.191   0.499   0.267    0.27
   CEN    0.185   0.164   0.195    0.37
   KAR    0.117   0.073   0.221    0.05
   SAV    0.403   0.110   0.306    0.30 ;
shr(r,g) = shr(r,g)/sum(rr, shr(rr,g));

Parameter yobs(c,t,s) 'rendements (t/ha) : moyenne observee (plu, bft) ou annee normale (bfa, irr)'
   / riz.plu.hiv 0.88                         // [V] SNDR, tableau 3 (2016-2017)
     mais.plu.hiv 1.237, sorgho.plu.hiv 0.937, soja.plu.hiv 1.140   // [D] SIAR 2024-2025
     riz.bft.hiv 2.69                         // [V] SNDR, tableau 3 (2017)
     riz.bfa.hiv 3.69                         // [D] 2,69 + 1,0 t/ha (gain observe par le PADAT)
     riz.irr.hiv 4.50, riz.irr.cs 4.50        // [V] JICA 2021 (Kovie) ; SNDR : 9,16 t/ha sur deux cycles
     mais.irr.hiv 2.60, mais.irr.cs 2.60      // [S] cible du cadre de resultats du programme
     soja.irr.hiv 1.50                        // [S] idem
     mais.bfa.cs 1.80                         // [H]
     legumes.bfa.cs 8.00, legumes.irr.cs 10.00 / ;   // [H] bornes : oignon 20, tomate 8 a 11, agregat FAO 5,1

Table fk(t,s,k) 'coefficient de rendement selon l etat climatique : pluvial [D] FAOSTAT 1990-2015, autres [H]'
              sec    nor    hum
   plu.hiv    0.86   1.00   1.15
   bft.hiv    0.86   1.00   1.00
   bfa.hiv    0.93   1.00   1.00
   bfa.cs     0.86   1.00   1.00
   irr.hiv    0.97   1.00   1.00
   irr.cs     0.97   1.00   1.00 ;

Parameter prB(k) 'probabilite de reference des etats climatiques [D]' / sec 0.25, nor 0.50, hum 0.25 / ;

Parameter p0(c) 'prix bord-champ de reference (FCFA/kg) : [S] ANSAT 2022, prix planchers du soja ; legumes [D]'
   / riz 160, mais 180, sorgho 220, soja 223, legumes 237 / ;

Table pidx(r,g) 'indice regional des prix [D] prix de detail MAEP 2022-2024 (FAO-FPMA) ; soja : pas de releve'
          riz     mais    sorgho   soja
   MAR    1.044   1.045   1.095    1.000
   PLA    0.977   0.928   0.959    1.000
   CEN    1.000   1.022   1.000    1.000
   KAR    0.979   1.032   1.021    1.000
   SAV    1.000   0.973   0.925    1.000 ;
* moyenne nationale ponderee par la production = 1
pidx(r,g) = pidx(r,g)/sum(rr, shr(rr,g)*pidx(rr,g));

Parameter cst(c,t) 'charges hors main-d oeuvre (1000 FCFA/ha et par cycle)'
   / riz.irr 335.5                              // [V] JICA 2021, tableau 6a (Kovie)
     riz.bft 148.4, riz.bfa 203.6               // [D] 55,2 FCFA/kg (JICA 2021, Sadori) x rendement
     riz.plu 79.1                               // [D] JICA 2021 (Tagnamboul) ramene a 0,88 t/ha
     mais.plu 55.0, mais.bfa 120.0, mais.irr 150.0, sorgho.plu 20.0     // [H]
     soja.plu 35.0, soja.irr 60.0, legumes.bfa 350.0, legumes.irr 400.0 / ;   // [H]

Parameter lab(c,t) 'travail (jours par ha et par cycle)'
   / riz.plu 87                                 // [D] JICA 2021 : 152 950 FCFA / 1 750 FCFA par jour
     riz.bft 110                                // [H]
     riz.bfa 153                                // [V] PAD1870, type 1
     riz.irr 192                                // [V] enquete de Kovie (Botsoe, 2001)
     mais.plu 88, mais.bfa 95, mais.irr 100, sorgho.plu 88             // [H]
     soja.plu 80, soja.irr 90, legumes.bfa 280, legumes.irr 300 / ;    // [H]

Parameter wreq(c) 'besoin en eau de contre-saison (1000 m3/ha) [H]' / riz 12.0, mais 6.0, legumes 5.5 / ;

Table theta(i,s) 'part de la superficie amenagee cultivable par saison [H]'
          hiv    cs
   bfa    1.00   0.30
   irr    1.00   1.00 ;

Parameter rzx(s) 'part des perimetres existants en riz [V] double campagne sur 395 ha des 585,5 ha du PBVM' / hiv 1.00, cs 0.67 / ;

Table E0(r,i) 'amenagements existants (1000 ha) [V] JICA et CARD 2024, tableaux 6 et 7 et p. 16'
          bfa     irr
   MAR    0.122   1.5555
   PLA    0.453   0.060
   CEN    0.461   0
   KAR    0.397   0
   SAV    1.145   0.050 ;

Table Asc(sc,r,i) 'amenagements nouveaux par scenario (1000 ha) : totaux [V], repartition regionale [H]'
              bfa     irr
   P1.PLA     1.500   0.800
   P1.KAR     2.000   0.200
   P1.SAV     2.500   0.200
   CN.MAR     0.500   0.400
   CN.PLA     1.500   1.200
   CN.CEN     1.500   0.200
   CN.KAR     1.500   1.200
   CN.SAV     1.500   3.000 ;

Parameter
   inv(i)   'cout d investissement total (millions FCFA/ha)'        / bfa 2.142, irr 14.560 /   // [D] prix de decaissement du programme [V] x 655,957
   std(i)   'dont etudes, payees la premiere annee'                  / bfa 0.656, irr 1.968 /
   omr(i)   'entretien annuel en part de l investissement'           / bfa 0.03,  irr 0.02 /
   rpl(i)   'renouvellement des equipements a 10 ans (millions FCFA/ha)' / bfa 0, irr 5.0 /
   rate(dr) 'taux d actualisation'                                   / t06 0.06, t10 0.10, t12 0.12 /
   capA(r,i) 'plafond regional des amenagements du scenario OPT (1000 ha)' ;

Scalars
   wage   'salaire agricole journalier (1000 FCFA/jour) [D] salaire agricole moyen 45 683 FCFA par mois / 26 jours' / 1.75 /
   wsf0   'facteur de conversion du salaire (prix de reference)'  / 0.75 /
   utl0   'taux de mise en valeur des superficies equipees'       / 0.80 /
   duty   'dotation en eau de contre-saison (1000 m3/ha equipe)'  / 9.0 /
   p0v    'prix bord-champ des legumes (FCFA/kg) [D] 632 x 37,5 %' / 237 /
   Q0v    'offre nationale de legumes de reference (1000 t) [S] FAOSTAT' / 150 /
   ela0   'elasticite-prix de la demande de legumes (valeur absolue) [D] Lanie 2019' / 0.7 /
   dspb0  'part des bas-fonds amenages deja cultivee en riz traditionnel' / 0.5 /
   milr   'rendement a l usinage du paddy'                        / 0.62 / ;

capA('PLA','bfa') = 8;  capA('KAR','bfa') = 8;  capA('SAV','bfa') = 8;
capA('PLA','irr') = 1.5; capA('KAR','irr') = 1.5; capA('SAV','irr') = 1.5;

* Scenarios a budget egal a celui de P1 (memes regions, memes proportions)
Scalar budP1 'budget d investissement de P1 (millions FCFA)' ;
budP1 = sum((r,i), 1000*inv(i)*Asc('P1',r,i));
Asc('BF',r,'bfa') = Asc('P1',r,'bfa')/sum(rr, Asc('P1',rr,'bfa')) * budP1/(1000*inv('bfa'));
Asc('IR',r,'irr') = Asc('P1',r,'irr')/sum(rr, Asc('P1',rr,'irr')) * budP1/(1000*inv('irr'));

* Superficies de reference et rendements d annee normale
Parameters
   X0(r,c)     'superficies pluviales de reference (1000 ha)'
   Lplu(r)     'terres pluviales (1000 ha)'
   Lbft(r)     'bas-fonds traditionnels en riz (1000 ha)'
   Efk(t,s)    'esperance du coefficient climatique'
   ynor(c,t,s) 'rendement d annee normale (t/ha)' ;

X0(r,g)     = shr(r,g)*anat(g);
Lplu(r)     = sum(g, X0(r,g));
Lbft(r)     = shr(r,'riz')*abft;
Efk(t,s)    = sum(k, prB(k)*fk(t,s,k));
ynor(c,t,s)$a(c,t,s) = yobs(c,t,s);
ynor(c,'plu',s)$a(c,'plu',s) = yobs(c,'plu',s)/Efk('plu',s);
ynor(c,'bft',s)$a(c,'bft',s) = yobs(c,'bft',s)/Efk('bft',s);

* ----------------------------------------------------------------------------
* 3. JEUX DE PARAMETRES : REFERENCE, SENSIBILITE, MONTE-CARLO
* ----------------------------------------------------------------------------
Parameters
   mInv(u)  'multiplicateur du cout d investissement'
   mYld(u)  'multiplicateur des rendements des systemes amenages'
   mPv(u)   'multiplicateur du prix des legumes'
   mPr(u)   'multiplicateur du prix du riz'
   utlU(u)  'taux de mise en valeur'
   dlyU(u)  'retard des travaux (annees)'
   wsfU(u)  'facteur de conversion du salaire'
   elaU(u)  'elasticite de la demande de legumes'
   dspU(u)  'part des bas-fonds deja cultivee'
   prU(u,k) 'probabilites des etats climatiques'
   Q0vU(u)  'offre nationale de legumes de reference (1000 t)'
   mCv(u)   'multiplicateur des charges des legumes'
   mOm(u)   'multiplicateur de l entretien annuel'
   mYbf(u)  'multiplicateur du rendement du riz de bas-fond amenage' ;

mInv(u) = 1; mYld(u) = 1; mPv(u) = 1; mPr(u) = 1; utlU(u) = utl0;
* le rapport de suivi d octobre 2026 indique 0 ha realise : un an de retard dans la reference
dlyU(u) = 1; Q0vU(u) = Q0v; mCv(u) = 1; mOm(u) = 1; mYbf(u) = 1;
wsfU(u) = wsf0; elaU(u) = ela0; dspU(u) = dspb0; prU(u,k) = prB(k);

mInv('s1') = 1.30;   mInv('s2') = 1.57;   mInv('s3') = 0.70;
mYld('s4') = 0.80;   mYld('s5') = 1.20;   mPv('s6') = 0.70;   mPr('s7') = 0.80;
utlU('s8') = 0.60;   dlyU('s9') = 3;      wsfU('s10') = 1.00;
prU('s11','sec') = 0.50; prU('s11','nor') = 0.35; prU('s11','hum') = 0.15;
elaU('s12') = 0.40;  elaU('s13') = 1.50;  dspU('s14') = 1.00;
Q0vU('s15') = 190;   mCv('s16') = 1.30;   mOm('s17') = 2;   mYbf('s18') = 3.0/3.69;

* loi triangulaire (minimum, mode, maximum) par inversion de la fonction de repartition
$macro tri(a1,m1,b1,w) ((a1 + sqrt(w*(b1-a1)*(m1-a1)))$(w < (m1-a1)/(b1-a1)) + (b1 - sqrt((1-w)*(b1-a1)*(b1-m1)))$(w >= (m1-a1)/(b1-a1)))
Set v 'parametres aleatoires' / cout, rend, plegumes, priz, valeur / ;
Parameter rnd(u,v) 'tirages uniformes sur (0,1)' ;
execSeed = 20261231;
rnd(un,v) = uniform(0,1);
mInv(un) = tri(0.90, 1.00, 1.60, rnd(un,'cout'));
mYld(un) = tri(0.70, 1.00, 1.20, rnd(un,'rend'));
mPv(un)  = tri(0.60, 1.00, 1.30, rnd(un,'plegumes'));
mPr(un)  = tri(0.80, 1.00, 1.20, rnd(un,'priz'));
utlU(un) = tri(0.50, 0.80, 0.95, rnd(un,'valeur'));
dlyU(un) = uniformInt(1, 4);

* ----------------------------------------------------------------------------
* 4. MODELE
* ----------------------------------------------------------------------------
Parameters
   pr(k)        'probabilites courantes'
   yk(c,t,s,k)  'rendement par etat climatique (t/ha)'
   ybar(c,t,s)  'rendement espere (t/ha)'
   pg(r,g)      'prix regional (FCFA/kg)'
   dsp(i)       'terres deplacees par ha amenage'
   dspr(r)      'riz traditionnel deplace par ha de bas-fond amenage, plafonne par la superficie existante'
   lam(r,c)     'valeurs duales des contraintes de calibrage (1000 FCFA/ha)'
   annc(i)      'cout annuel d entretien et de renouvellement (millions FCFA par 1000 ha)'
   cc(c,t)      'charges hors main-d oeuvre courantes (1000 FCFA/ha)' ;
Scalar qext0 'offre de legumes hors modele en reference (1000 t)' ;
Scalars
   utl 'taux de mise en valeur courant', wsh 'salaire de reference courant (1000 FCFA/jour)'
   alpha 'ordonnee a l origine de la demande inverse de legumes'
   beta  'pente de la demande inverse de legumes'
   qext  'offre de legumes hors modele (1000 t)' / 0 /
   budget 'budget d investissement (millions FCFA)' / 1e9 / ;

lam(r,c) = 0;
dsp('irr') = 1;
* annuite du renouvellement : valeur actuelle a 10 ans repartie sur 20 ans a 6 %
annc(i) = 1000*( omr(i)*inv(i) + rpl(i)/power(1.06,10) * 0.06/(1 - power(1.06,-20)) );

Positive Variables
   X(r,c,t,s) 'superficie cultivee (1000 ha)'
   AV(r,i)    'superficie nouvellement amenagee (1000 ha)' ;
Variables
   QV(k)      'offre nationale de legumes par etat climatique (1000 t)'
   Z          'surplus economique espere (millions FCFA)'
   ZL         'marge esperee du modele de calibrage (millions FCFA)' ;

Equations
   eLandPlu(r)     'terres pluviales'
   eLandBft(r)     'bas-fonds traditionnels'
   eLandAm(r,i,s)  'superficies amenagees par saison'
   eWater(r)       'eau de contre-saison des perimetres irrigues'
   eRizEx(r,s)     'les perimetres existants restent rizicoles'
   eCal(r,c)       'contraintes de calibrage PMP'
   eProdV(k)       'offre de legumes'
   eBudget         'budget d investissement'
   eObjL           'objectif lineaire (calibrage)'
   eObj            'surplus economique espere' ;

eLandPlu(r)..    sum(g, X(r,g,'plu','hiv')) =l= Lplu(r) - dsp('irr')*AV(r,'irr');

eLandBft(r)..    X(r,'riz','bft','hiv') =l= Lbft(r) - dspr(r)*AV(r,'bfa');

eLandAm(r,i,s).. sum(c$a(c,i,s), X(r,c,i,s)) =l= theta(i,s)*utl*(E0(r,i) + AV(r,i));

eWater(r)..      sum(c$a(c,'irr','cs'), wreq(c)*X(r,c,'irr','cs')) =l= duty*utl*(E0(r,'irr') + AV(r,'irr'));

eRizEx(r,s)$E0(r,'irr')..  X(r,'riz','irr',s) =g= rzx(s)*utl*E0(r,'irr');

eCal(r,pmp)..    X(r,pmp,'plu','hiv') =l= 1.0001*X0(r,pmp);

eProdV(k)..      QV(k) =e= qext + sum((r,t,s)$a('legumes',t,s), yk('legumes',t,s,k)*X(r,'legumes',t,s));

eBudget..        sum((r,i), 1000*inv(i)*AV(r,i)) =l= budget;

eObjL..  ZL =e= sum((r,g,t,s)$a(g,t,s), pg(r,g)*ybar(g,t,s)*X(r,g,t,s))
              + sum((r,t,s)$a('legumes',t,s), p0v*ybar('legumes',t,s)*X(r,'legumes',t,s))
              - sum((r,c,t,s)$a(c,t,s), (cc(c,t) + wsh*lab(c,t))*X(r,c,t,s));

eObj..   Z  =e= sum((r,g,t,s)$a(g,t,s), pg(r,g)*ybar(g,t,s)*X(r,g,t,s))
              + sum(k, pr(k)*(alpha*QV(k) - 0.5*beta*sqr(QV(k))))
              - sum((r,c,t,s)$a(c,t,s), (cc(c,t) + wsh*lab(c,t))*X(r,c,t,s))
              - sum((r,pmp), lam(r,pmp)*(sqr(X(r,pmp,'plu','hiv'))/X0(r,pmp) - X(r,pmp,'plu','hiv')))
              - sum((r,i), annc(i)*AV(r,i));

Model calib  'calibrage PMP (PL)'   / eLandPlu, eLandBft, eLandAm, eWater, eRizEx, eCal, eObjL / ;
Model promat 'modele de simulation' / eLandPlu, eLandBft, eLandAm, eWater, eRizEx, eProdV, eBudget, eObj / ;

X.fx(r,c,t,s)$(not a(c,t,s)) = 0;
* le riz pluvial strict, dont la marge est negative aux prix economiques, garde sa superficie observee
X.fx(r,'riz','plu','hiv') = X0(r,'riz');

* ----------------------------------------------------------------------------
* 5. CALIBRAGE PAR PROGRAMMATION MATHEMATIQUE POSITIVE
* ----------------------------------------------------------------------------
pr(k) = prB(k);  utl = utl0;  wsh = wage*wsf0;  dsp('bfa') = dspb0;  dspr(r) = dspb0;  cc(c,t) = cst(c,t);
yk(c,t,s,k)$a(c,t,s) = ynor(c,t,s)*fk(t,s,k);
ybar(c,t,s) = sum(k, pr(k)*yk(c,t,s,k));
pg(r,g) = p0(g)*pidx(r,g);
AV.fx(r,i) = 0;

* ============================================================================
* ETAPE A (didactique) : MARGES PAR HECTARE ET MODELE LINEAIRE NAIF
* ============================================================================
* La marge d un hectare = prix x rendement espere - charges - travail au salaire de
* reference. Unites : FCFA/kg x t/ha = 1000 FCFA/ha.
Set dm 'decomposition de la marge' / rendement, prix, produit, charges, travail, marge / ;
Parameters
   mrg(r,c,t,s)   'marge economique esperee par hectare et par region (1000 FCFA/ha)'
   mrgN(c,t,s,dm) 'marge par hectare au prix national (rendement en t/ha, prix en FCFA/kg, le reste en 1000 FCFA/ha)' ;
mrg(r,g,t,s)$a(g,t,s) = pg(r,g)*ybar(g,t,s) - cc(g,t) - wsh*lab(g,t);
mrg(r,'legumes',t,s)$a('legumes',t,s) = p0v*ybar('legumes',t,s) - cc('legumes',t) - wsh*lab('legumes',t);
mrgN(c,t,s,'rendement')$a(c,t,s) = ybar(c,t,s);
mrgN(g,t,s,'prix')$a(g,t,s)      = p0(g);
mrgN('legumes',t,s,'prix')$a('legumes',t,s) = p0v;
mrgN(c,t,s,'produit')$a(c,t,s)   = mrgN(c,t,s,'prix')*mrgN(c,t,s,'rendement');
mrgN(c,t,s,'charges')$a(c,t,s)   = cc(c,t);
mrgN(c,t,s,'travail')$a(c,t,s)   = wsh*lab(c,t);
mrgN(c,t,s,'marge')$a(c,t,s)     = mrgN(c,t,s,'produit') - mrgN(c,t,s,'charges') - mrgN(c,t,s,'travail');
option mrgN:1:3:1, mrg:1:1:3;
display "=== ETAPE A1 : MARGES PAR HECTARE ===", mrgN, mrg;

* Le modele naif : memes contraintes de terre et d eau, meme objectif lineaire,
* mais SANS les contraintes de calibrage. Il met toute la terre pluviale de chaque
* region dans la culture a la plus forte marge : c est la sur-specialisation.
Model naif 'modele lineaire sans calibrage' / eLandPlu, eLandBft, eLandAm, eWater, eRizEx, eObjL / ;
option limRow = 3, limCol = 2;
solve naif using lp maximizing ZL;
option limRow = 0, limCol = 0;
Set cmp 'comparaison' / observe, naif, ecart_pct / ;
Parameters
   tabNaif(r,c,cmp) 'terres pluviales : superficies observees et superficies du modele naif (1000 ha)'
   zNaif            'marge totale du modele naif (millions FCFA)'
   zObs             'marge totale aux superficies observees (millions FCFA)' ;
tabNaif(r,g,'observe')   = X0(r,g);
tabNaif(r,g,'naif')      = X.l(r,g,'plu','hiv');
tabNaif(r,g,'ecart_pct') = 100*(X.l(r,g,'plu','hiv')/X0(r,g) - 1);
zNaif = ZL.l;
option tabNaif:1:2:1;
display "=== ETAPE A2 : LE MODELE NAIF SE SPECIALISE ===", tabNaif, zNaif;

solve calib using lp maximizing ZL;
zObs = ZL.l;

lam(r,pmp) = eCal.m(r,pmp);
qext = Q0v - sum((r,t,s)$a('legumes',t,s), ybar('legumes',t,s)*X.l(r,'legumes',t,s));

Parameter repCal(r,*) 'calibrage : valeurs duales (1000 FCFA/ha) et valeur de la terre' ;
repCal(r,pmp)     = lam(r,pmp);
repCal(r,'terre') = eLandPlu.m(r);
qext0 = qext;
display "=== ETAPE 1 : CALIBRAGE PMP ===", X0, repCal, qext, zObs;

* ============================================================================
* ETAPE B (didactique) : LE MODELE CALIBRE REPRODUIT-IL L ANNEE DE REFERENCE ?
* ============================================================================
* On resout le modele de simulation sans aucun amenagement nouveau. A l optimum, pour
* chaque culture calibree : recette marginale = cout + cout marginal PMP + rente de la terre.
alpha = p0v*(1 + 1/ela0);  beta = p0v/(ela0*Q0v);  budget = 1e9;
display "=== ETAPE B1 : DEMANDE INVERSE DE LEGUMES, P = alpha - beta x Q ===", alpha, beta;
solve promat using nlp maximizing Z;
Set fo 'termes de la condition du premier ordre' / recette, cout, coutPMP, terre, ecart / ;
Parameters
   ctlFOC(r,c,fo)  'condition du premier ordre a l optimum (1000 FCFA/ha)'
   ctlRef(r,c,cmp) 'superficies observees et superficies du modele calibre (1000 ha)' ;
ctlFOC(r,pmp,'recette') = sum(g$sameas(g,pmp), pg(r,g))*ybar(pmp,'plu','hiv');
ctlFOC(r,pmp,'cout')    = cc(pmp,'plu') + wsh*lab(pmp,'plu');
ctlFOC(r,pmp,'coutPMP') = lam(r,pmp)*(2*X.l(r,pmp,'plu','hiv')/X0(r,pmp) - 1);
ctlFOC(r,pmp,'terre')   = eLandPlu.m(r);
ctlFOC(r,pmp,'ecart')   = ctlFOC(r,pmp,'recette') - ctlFOC(r,pmp,'cout') - ctlFOC(r,pmp,'coutPMP') - ctlFOC(r,pmp,'terre');
ctlRef(r,pmp,'observe')   = X0(r,pmp);
ctlRef(r,pmp,'naif')      = X.l(r,pmp,'plu','hiv');
ctlRef(r,pmp,'ecart_pct') = 100*(X.l(r,pmp,'plu','hiv')/X0(r,pmp) - 1);
option ctlFOC:3:2:1, ctlRef:3:2:1;
display "=== ETAPE B2 : CONDITION DU PREMIER ORDRE (colonne naif = modele calibre) ===", ctlFOC, ctlRef;

* ============================================================================
* ETAPE C (didactique) : EXERCICE - LE PRIX DU MAIS MONTE DE 5 %
* ============================================================================
* Plus de bascule totale : le mais gagne sur le sorgho et le soja. Mais la reaction reste tres forte (limite de la methode).
Set ex 'exercice' / avant, apres, var_pct / ;
Parameter tabEx(r,c,ex) 'superficies pluviales avant et apres la hausse de 5 % du prix du mais (1000 ha)' ;
Parameter tabExN(c,ex)  'idem, total national (1000 ha)' ;
tabEx(r,pmp,'avant') = X.l(r,pmp,'plu','hiv');
pg(r,'mais') = 1.05*pg(r,'mais');
solve promat using nlp maximizing Z;
tabEx(r,pmp,'apres')   = X.l(r,pmp,'plu','hiv');
tabEx(r,pmp,'var_pct') = 100*(tabEx(r,pmp,'apres')/tabEx(r,pmp,'avant') - 1);
tabExN(pmp,'avant')    = sum(r, tabEx(r,pmp,'avant'));
tabExN(pmp,'apres')    = sum(r, tabEx(r,pmp,'apres'));
tabExN(pmp,'var_pct')  = 100*(tabExN(pmp,'apres')/tabExN(pmp,'avant') - 1);
pg(r,'mais') = pg(r,'mais')/1.05;
option tabEx:2:2:1, tabExN:2:1:1;
display "=== ETAPE C : EXERCICE, PRIX DU MAIS + 5 % ===", tabEx, tabExN;


* ----------------------------------------------------------------------------
* 6. SIMULATIONS : REFERENCE, SENSIBILITE ET MONTE-CARLO
* ----------------------------------------------------------------------------
Parameters
   resW(u,sc)       'surplus economique espere hors couts d amenagement (millions FCFA)'
   resA(u,sc,r,i)   'superficies amenagees (1000 ha)'
   resMS(u,sc)      'statut du modele (1 ou 2 = optimum)'
   resX(sc,r,c,t,s) 'assolement (1000 ha)'
   resQ(sc,c)       'production esperee (1000 t)'
   resQk(sc,c,k)    'production par etat climatique (1000 t)'
   resPv(sc,k)      'prix des legumes par etat climatique (FCFA/kg)'
   resInc(sc,k)     'revenu agricole net par etat climatique (millions FCFA)'
   resEmp(sc)       'travail agricole (1000 jours)'
   resWat(sc)       'eau de contre-saison (millions de m3)'
   resCS(sc)        'surplus espere des consommateurs de legumes (millions FCFA)'
   resDev(sc)       'ecart maximal au calibrage en reference (%)'
   resRente(sc,r,i,s) 'prix implicite de la terre amenagee : valeur duale (1000 FCFA/ha)'
   resEau(sc,r)     'prix implicite de l eau de contre-saison : valeur duale (FCFA/m3)'
   resTerre(sc,r)   'prix implicite de la terre pluviale : valeur duale (1000 FCFA/ha)'
   resZ(sc)         'surplus economique espere, hors couts d amenagement (millions FCFA)' ;

promat.solveLink = 5;

loop(u,
   pr(k) = prU(u,k);  utl = utlU(u);  wsh = wage*wsfU(u);  dsp('bfa') = dspU(u);
   yk(c,t,s,k)$a(c,t,s) = ynor(c,t,s)*fk(t,s,k)*(1 + (mYld(u) - 1)$i(t));
   yk('riz','bfa',s,k)$a('riz','bfa',s) = yk('riz','bfa',s,k)*mYbf(u);
   cc(c,t) = cst(c,t)*(1 + (mCv(u) - 1)$sameas(c,'legumes'));
   qext = qext0 + Q0vU(u) - Q0v;
   ybar(c,t,s) = sum(k, pr(k)*yk(c,t,s,k));
   pg(r,g)     = p0(g)*pidx(r,g)*(1 + (mPr(u) - 1)$sameas(g,'riz'));
   alpha       = mPv(u)*p0v*(1 + 1/elaU(u));
   beta        = mPv(u)*p0v/(elaU(u)*Q0vU(u));
   promat.solPrint = 2$(not sameas(u,'base'));

   loop(sc$scu(u,sc),
      AV.lo(r,i) = 0;
      if(sameas(sc,'OPT'),
         AV.up(r,i) = capA(r,i);  budget = budP1;  dspr(r) = dsp('bfa');
      else
         AV.fx(r,i) = Asc(sc,r,i);  budget = 1e9;
         dspr(r)$Asc(sc,r,'bfa') = min(dsp('bfa'), Lbft(r)/Asc(sc,r,'bfa'));
      );
      solve promat using nlp maximizing Z;

      resMS(u,sc)    = promat.modelStat;
      resA(u,sc,r,i) = AV.l(r,i);
      resW(u,sc)     = Z.l + sum((r,i), annc(i)*AV.l(r,i));

      if(sameas(u,'base'),
         resX(sc,r,c,t,s)$a(c,t,s) = X.l(r,c,t,s);
         resQk(sc,c,k)  = sum((r,t,s)$a(c,t,s), yk(c,t,s,k)*X.l(r,c,t,s));
         resQ(sc,c)     = sum(k, pr(k)*resQk(sc,c,k));
         resPv(sc,k)    = alpha - beta*QV.l(k);
         resInc(sc,k)   = sum((r,g,t,s)$a(g,t,s), pg(r,g)*yk(g,t,s,k)*X.l(r,g,t,s))
                        + resPv(sc,k)*resQk(sc,'legumes',k)
                        - sum((r,c,t,s)$a(c,t,s), cc(c,t)*X.l(r,c,t,s));
         resEmp(sc)     = sum((r,c,t,s)$a(c,t,s), lab(c,t)*X.l(r,c,t,s));
         resWat(sc)     = sum((r,c,i)$a(c,i,'cs'), wreq(c)*X.l(r,c,i,'cs'));
         resCS(sc)      = sum(k, pr(k)*0.5*beta*sqr(QV.l(k)));
         resDev(sc)$sameas(sc,'REF') = 100*smax((r,pmp), abs(X.l(r,pmp,'plu','hiv') - X0(r,pmp))/X0(r,pmp));
*        ETAPE D (didactique) : prix implicites
         resRente(sc,r,i,s) = eLandAm.m(r,i,s);
         resEau(sc,r)       = eWater.m(r);
         resTerre(sc,r)     = eLandPlu.m(r);
         resZ(sc)           = resW(u,sc);
      );
   );
);

* ----------------------------------------------------------------------------
* 7. ANALYSE COUTS-AVANTAGES
* ----------------------------------------------------------------------------
Parameters
   wk(sc,y)       'calendrier des travaux (part realisee dans l annee)'
   GB(u,sc)       'avantage economique annuel en regime de croisiere (millions FCFA)'
   invS(u,sc)     'etudes (millions FCFA)'
   invW(u,sc)     'travaux et equipements (millions FCFA)'
   omA(u,sc)      'entretien annuel en regime de croisiere (millions FCFA)'
   rpA(u,sc)      'renouvellement des equipements (millions FCFA)'
   eff(u,sc,y)    'part des avantages de croisiere atteinte dans l annee'
   done(u,sc,y)   'part des amenagements achevee avant l annee'
   CFb(u,sc,y)    'avantages (millions FCFA)'
   CFc(u,sc,y)    'couts (millions FCFA)'
   CF(u,sc,y)     'flux net (millions FCFA)'
   NPV(u,sc,dr)   'valeur actuelle nette (millions FCFA)'
   PVB(u,sc)      'valeur actuelle des avantages a 6 % (millions FCFA)'
   PVC(u,sc)      'valeur actuelle des couts a 6 % (millions FCFA)'
   PVI(u,sc)      'valeur actuelle de l investissement a 6 % (millions FCFA)'
   BCR(u,sc)      'ratio avantages-couts a 6 %'
   EIRR(u,sc)     'taux de rentabilite economique'
   svB(u,sc)      'valeur critique : baisse des avantages annulant la VAN (%)'
   svC(u,sc)      'valeur critique : hausse des couts annulant la VAN (%)'
   lo(u,sc), hi(u,sc), mid(u,sc), fmid(u,sc) ;

* P1, BF, IR, OPT : moitie des travaux en annee 2, moitie en annee 3 ; CN : cinq tranches
wk(sx,'y2') = 0.5;  wk(sx,'y3') = 0.5;
wk('CN',y)  = 0;    wk('CN',y)$(ord(y) >= 2 and ord(y) <= 6) = 0.2;

GB(u,sx)$scu(u,sx)   = resW(u,sx) - resW(u,'REF');
invS(u,sx)$scu(u,sx) = mInv(u)*sum((r,i), 1000*std(i)*resA(u,sx,r,i));
invW(u,sx)$scu(u,sx) = mInv(u)*sum((r,i), 1000*(inv(i) - std(i))*resA(u,sx,r,i));
omA(u,sx)$scu(u,sx)  = mOm(u)*sum((r,i), 1000*omr(i)*inv(i)*resA(u,sx,r,i));
rpA(u,sx)$scu(u,sx)  = sum((r,i), 1000*rpl(i)*resA(u,sx,r,i));

* montee en puissance : 50 %, 75 % puis 100 % a partir de l annee suivant les travaux
eff(u,sx,y)$scu(u,sx)  = sum(yy$(wk(sx,yy) and ord(y) - ord(yy) - dlyU(u) >= 1),
                             wk(sx,yy)*min(1, 0.25 + 0.25*(ord(y) - ord(yy) - dlyU(u))));
done(u,sx,y)$scu(u,sx) = sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) < ord(y)), wk(sx,yy));

CFb(u,sx,y)$scu(u,sx) = GB(u,sx)*eff(u,sx,y);
CFc(u,sx,y)$scu(u,sx) = invS(u,sx)$(ord(y) = 1)
                      + invW(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) = ord(y)), wk(sx,yy))
                      + omA(u,sx)*done(u,sx,y)
                      + rpA(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) + 10 = ord(y)), wk(sx,yy));
CF(u,sx,y)$scu(u,sx)  = CFb(u,sx,y) - CFc(u,sx,y);

NPV(u,sx,dr)$scu(u,sx) = sum(y, CF(u,sx,y)/power(1 + rate(dr), ord(y)));
PVB(u,sx)$scu(u,sx)    = sum(y, CFb(u,sx,y)/power(1.06, ord(y)));
PVC(u,sx)$scu(u,sx)    = sum(y, CFc(u,sx,y)/power(1.06, ord(y)));
PVI(u,sx)$scu(u,sx)    = sum(y, (invS(u,sx)$(ord(y) = 1)
                         + invW(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) = ord(y)), wk(sx,yy)))/power(1.06, ord(y)));
BCR(u,sx)$(scu(u,sx) and PVC(u,sx) > 0) = PVB(u,sx)/PVC(u,sx);
svB(u,sx)$(scu(u,sx) and PVB(u,sx) > 0) = 100*NPV(u,sx,'t06')/PVB(u,sx);
svC(u,sx)$(scu(u,sx) and PVC(u,sx) > 0) = 100*NPV(u,sx,'t06')/PVC(u,sx);

* taux de rentabilite economique par dichotomie
lo(u,sx)$scu(u,sx) = -0.90;  hi(u,sx)$scu(u,sx) = 2.00;
loop(it,
   mid(u,sx)$scu(u,sx)  = (lo(u,sx) + hi(u,sx))/2;
   fmid(u,sx)$scu(u,sx) = sum(y, CF(u,sx,y)/power(1 + mid(u,sx), ord(y)));
   lo(u,sx)$(scu(u,sx) and fmid(u,sx) >  0) = mid(u,sx);
   hi(u,sx)$(scu(u,sx) and fmid(u,sx) <= 0) = mid(u,sx);
);
EIRR(u,sx)$scu(u,sx) = 100*mid(u,sx);

* ============================================================================
* ETAPE E (didactique) : LES FLUX ANNEE PAR ANNEE ET LA DICHOTOMIE DU TAUX DE RENTABILITE
* ============================================================================
Set fl 'colonnes du tableau des flux' / montee, avantages, couts, net, facteur, actualise / ;
Parameter tabFlux(sc,y,fl) 'flux du jeu de reference (millions FCFA) ; facteur = 1/1,06^t' ;
tabFlux(sx,y,'montee')    = eff('base',sx,y);
tabFlux(sx,y,'avantages') = CFb('base',sx,y);
tabFlux(sx,y,'couts')     = CFc('base',sx,y);
tabFlux(sx,y,'net')       = CF('base',sx,y);
tabFlux(sx,y,'facteur')   = 1/power(1.06, ord(y));
tabFlux(sx,y,'actualise') = CF('base',sx,y)/power(1.06, ord(y));
Set tr 'colonnes de la dichotomie' / bas, haut, milieu, VAN / ;
Parameter trace(it,tr) 'dichotomie du taux de rentabilite de P1 : quinze premieres iterations (taux en %, VAN en millions FCFA)' ;
Scalars tlo / -0.90 /, thi / 2.00 /, tmid, tf ;
loop(it$(ord(it) <= 15),
   tmid = (tlo + thi)/2;
   tf   = sum(y, CF('base','P1',y)/power(1 + tmid, ord(y)));
   trace(it,'bas') = 100*tlo;  trace(it,'haut') = 100*thi;  trace(it,'milieu') = 100*tmid;  trace(it,'VAN') = tf;
   if(tf > 0, tlo = tmid; else thi = tmid; );
);

* ----------------------------------------------------------------------------
* 8. TABLEAUX DE RESULTATS
* ----------------------------------------------------------------------------
Parameters
   tabSc(sc,*)   'synthese des scenarios (reference des parametres)'
   tabProd(sc,c) 'production esperee (1000 t)'
   tabDq(sc,c)   'variation de production par rapport a REF (1000 t)'
   tabSec(sc,*)  'resultats en annee seche et variabilite'
   tabSens(u,*)  'sensibilite : VAN a 6 % (millions FCFA) et TRE (%)'
   tabHa(sc,*)   'indicateurs par hectare amenage'
   tabCF(sc,y)   'flux nets de reference (millions FCFA)' ;

tabSc(sx,'BF_ha')    = 1000*sum(r, resA('base',sx,r,'bfa'));
tabSc(sx,'IRR_ha')   = 1000*sum(r, resA('base',sx,r,'irr'));
tabSc(sx,'Invest')   = invS('base',sx) + invW('base',sx);
tabSc(sx,'AvAnnuel') = GB('base',sx);
tabSc(sx,'VAN_6')    = NPV('base',sx,'t06');
tabSc(sx,'VAN_10')   = NPV('base',sx,'t10');
tabSc(sx,'VAN_12')   = NPV('base',sx,'t12');
tabSc(sx,'TRE_pct')  = EIRR('base',sx);
tabSc(sx,'RatioAC')  = BCR('base',sx);
tabSc(sx,'CritAv')   = svB('base',sx);
tabSc(sx,'CritCout') = svC('base',sx);

tabProd(sc,c) = resQ(sc,c);
tabDq(sx,c)   = resQ(sx,c) - resQ('REF',c);

tabSec(sc,'RizSec')    = resQk(sc,'riz','sec');
tabSec(sc,'RizNor')    = resQk(sc,'riz','nor');
tabSec(sc,'RevSec')    = resInc(sc,'sec');
tabSec(sc,'RevEsp')    = sum(k, prB(k)*resInc(sc,k));
tabSec(sc,'PrixLeg')   = sum(k, prB(k)*resPv(sc,k));
tabSec(sc,'Emploi')    = resEmp(sc);
tabSec(sc,'Eau_Mm3')   = resWat(sc);
tabSec(sx,'RizUsine')  = milr*(resQ(sx,'riz') - resQ('REF','riz'));
tabSec(sx,'EmploisEq') = 1000*(resEmp(sx) - resEmp('REF'))/250;
tabSec(sx,'dSurpCons') = resCS(sx) - resCS('REF');
tabSec(sx,'dSurpProd') = GB('base',sx) - (resCS(sx) - resCS('REF'));

tabHa(sx,'InvHa')    = tabSc(sx,'Invest')/(tabSc(sx,'BF_ha') + tabSc(sx,'IRR_ha'));
tabHa(sx,'AvHaAn')   = GB('base',sx)/(tabSc(sx,'BF_ha') + tabSc(sx,'IRR_ha'));
tabHa(sx,'VANfranc') = NPV('base',sx,'t06')/tabSc(sx,'Invest');
tabHa(sx,'CoutCrit') = 1 + NPV('base',sx,'t06')/PVI('base',sx);

tabCF(sx,y) = CF('base',sx,y);

tabSens('base','VAN_P1') = NPV('base','P1','t06');  tabSens('base','TRE_P1') = EIRR('base','P1');
tabSens('base','VAN_BF') = NPV('base','BF','t06');  tabSens('base','TRE_BF') = EIRR('base','BF');
tabSens('base','VAN_IR') = NPV('base','IR','t06');  tabSens('base','TRE_IR') = EIRR('base','IR');
tabSens(us,'VAN_P1') = NPV(us,'P1','t06');  tabSens(us,'TRE_P1') = EIRR(us,'P1');
tabSens(us,'VAN_BF') = NPV(us,'BF','t06');  tabSens(us,'TRE_BF') = EIRR(us,'BF');
tabSens(us,'VAN_IR') = NPV(us,'IR','t06');  tabSens(us,'TRE_IR') = EIRR(us,'IR');

Scalar nmc 'nombre de tirages' ;
nmc = card(un);
Set mcs(sc) 'scenarios soumis au tirage aleatoire' / P1, BF / ;
Parameter tabMC(sc,*) 'Monte-Carlo : VAN a 6 % (millions FCFA) et TRE (%)' ;
tabMC(mcs,'Tirages')  = nmc;
tabMC(mcs,'VANmoy')   = sum(un, NPV(un,mcs,'t06'))/nmc;
tabMC(mcs,'VANect')   = sqrt(sum(un, sqr(NPV(un,mcs,'t06') - tabMC(mcs,'VANmoy')))/(nmc - 1));
tabMC(mcs,'VANmin')   = smin(un, NPV(un,mcs,'t06'));
tabMC(mcs,'VANmax')   = smax(un, NPV(un,mcs,'t06'));
tabMC(mcs,'P_VANneg') = 100*sum(un$(NPV(un,mcs,'t06') < 0), 1)/nmc;
tabMC(mcs,'TREmoy')   = sum(un, EIRR(un,mcs))/nmc;
tabMC(mcs,'P_TRE_6')  = 100*sum(un$(EIRR(un,mcs) < 6), 1)/nmc;
tabMC(mcs,'P_TRE_12') = 100*sum(un$(EIRR(un,mcs) < 12), 1)/nmc;
tabMC(mcs,'Optimums') = 100*sum(un$(resMS(un,mcs) <= 2 and resMS(un,'REF') <= 2), 1)/nmc;

option tabSc:1:1:1, tabProd:1:1:1, tabDq:2:1:1, tabSec:1:1:1, tabSens:1:1:1, tabMC:1:1:1, tabHa:3:1:1;
display "=== ETAPE 2 : VERIFICATION DU CALIBRAGE (ecart maximal en %) ===", resDev;
display "=== ETAPE 3 : RESULTATS PAR SCENARIO (millions FCFA) ===", tabSc, tabHa;
display "=== PRODUCTION (1000 t) ===", tabProd, tabDq, tabSec;
display "=== ETAPE 4 : SENSIBILITE ===", tabSens;
display "=== ETAPE 5 : MONTE-CARLO (%NMC% tirages) ===", tabMC;
option resRente:1:2:2, resEau:1:1:1, resTerre:1:1:1, tabFlux:1:2:1, trace:3:1:1;
display "=== ETAPE D : PRIX IMPLICITES (valeurs duales) ===", resRente, resEau, resTerre, resZ;
display "=== ETAPE E : FLUX ET DICHOTOMIE ===", tabFlux, trace;

execute_unload 'pm_didactique.gdx';
