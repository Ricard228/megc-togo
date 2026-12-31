$title PROMAT-EP, version didactique : construire pas a pas un modele d equilibre partiel multi-marches

$onText
PROGRAMME DIDACTIQUE - Auteur : Kossi Nevame AGBENU
C est le modele de l article, sans aucun changement dans ses equations ni dans ses
donnees. On y a ajoute quatre etapes pedagogiques, reperees par des lettres :
  A. un mini-modele a UN seul marche (les legumes), pour comprendre la
     complementarite : un prix libre entre un plancher et un plafond
  B. le passage des elasticites aux pentes, verifie sur deux cellules
  C. le marche des legumes de l annee 10 decompose : offre, demande, prix, et le
     gain des consommateurs recalcule par la regle du trapeze
  D. le tableau des flux par agent, annee par annee, et la dichotomie du taux de
     rentabilite
Lire le didacticiel en parallele : chaque etape y est expliquee, chiffres a l appui.

Modele d equilibre partiel multi-marches des produits vivriers du Togo, ecrit comme
un probleme de complementarite mixte (MCP) et resolu par PATH. Il evalue ex ante les
actions d irrigation du Programme de Modernisation de l Agriculture au Togo
(ProMAT 2025-2034).

Etapes du programme
  1. Donnees : 6 produits, 3 etats climatiques, 20 annees, 2 systemes amenages
  2. Calibrage : un systeme carre fixe les constantes de la demande pour que le
     modele reproduise en esperance les prix et les quantites observes
  3. Modele : demande et offre lineaires a effets croises symetriques, anticipations
     rationnelles des producteurs, bandes de prix a l importation et a l exportation,
     riz importe substitut imparfait du riz local, assolement des perimetres choisi
     par les exploitants (analyse d activites)
  4. Scenarios : REF, P1, BF, IR, CN ; resolution annee par annee sur 20 ans
  5. Bien-etre par agent, analyse couts-avantages : VAN, TRE, ratio avantages-couts
  6. Sensibilite (23 chocs) et simulations de Monte-Carlo (500 tirages)

Unites : quantites en 1000 t ; superficies en 1000 ha ; prix en FCFA/kg ; charges et
rentes en 1000 FCFA/ha ; valeurs en millions de FCFA ; eau en 1000 m3/ha.
Le riz est compte en equivalent paddy (1 kg de riz usine = 1/0,62 kg de paddy).

Les donnees techniques des amenagements et leurs couts sont ceux du modele sectoriel
PROMAT-IRRIG (promat_irrig.gms). Sources : voir la section 4 de l article.
$offText

$eolCom //
$if not set NMC $set NMC 500
option limRow = 0, limCol = 0, solPrint = off, decimals = 3, mcp = path;

* ----------------------------------------------------------------------------
* 1. ENSEMBLES
* ----------------------------------------------------------------------------
Sets
   i     'produits'
         / rizl 'riz local (paddy)', rizm 'riz importe (equivalent paddy)',
           mais, sorgho, soja, leg 'legumes (tomate, oignon, piment)' /
   e(i)  'produits a prix endogene'                     / rizl, mais, sorgho, leg /
   b(i)  'produits echangeables entre deux prix de parite' / mais, sorgho, leg /
   o(i)  'produits offerts par les producteurs en place' / rizl, mais, sorgho, soja, leg /
   r     'regions economiques (pour les ecarts regionaux de prix)'
         / MAR 'Maritime', PLA 'Plateaux', CEN 'Centrale', KAR 'Kara', SAV 'Savanes' /
   n     'systemes amenages par le programme'
         / bfa 'bas-fond amenage', irr 'irrigation a maitrise totale' /
   s     'saisons'                       / hiv 'saison des pluies', cs 'contre-saison' /
   k     'etats climatiques'             / sec 'annee seche', nor 'annee normale', hum 'annee humide' /
   a(i,n,s) 'activites possibles sur les amenagements'
         / rizl.bfa.hiv, (leg,mais).bfa.cs, (rizl,mais).irr.hiv, (rizl,mais,leg).irr.cs /
   sc    'scenarios'
         / REF 'sans programme'
           P1  'phase 1 : 1 200 ha irrigues + 6 000 ha de bas-fonds'
           BF  'budget de P1 entierement en bas-fonds'
           IR  'budget de P1 entierement en irrigation'
           CN  'cible nationale : 6 000 ha irrigues + 6 500 ha de bas-fonds' /
   sx(sc) 'scenarios avec programme'      / P1, BF, IR, CN /
   y     'annees'                         / y1*y20 /
   dr    'taux d actualisation'           / t06 '6 %', t10 '10 %', t12 '12 %' /
   u     'jeux de parametres'             / base, s1*s23, n1*n%NMC% /
   us(u) 'analyses de sensibilite'        / s1*s23 /
   un(u) 'tirages de Monte-Carlo'         / n1*n%NMC% /
   it    'iterations de la dichotomie du TRE' / it1*it60 /
   ag    'agents'
         / cons 'consommateurs', prod 'producteurs en place', peri 'exploitants des perimetres',
           etat 'Etat : recettes de porte sur le riz' /
   scu(u,sc) 'scenarios resolus pour chaque jeu de parametres' ;

Alias (i,j), (o,oo), (k,kk), (y,yy), (e,ee);

Set ulab(us) 'libelle des chocs de sensibilite'
   / s1  'cout d investissement + 30 %'
     s2  'cout d investissement + 57 % (derive observee en basse vallee du Mono)'
     s3  'cout d investissement - 30 %'
     s4  'rendements des systemes amenages - 20 %'
     s5  'rendements des systemes amenages + 20 %'
     s6  'taux de mise en valeur de 60 % au lieu de 80 %'
     s7  'retard supplementaire de 2 ans des travaux'
     s8  'travail valorise au salaire de marche'
     s9  'secheresses deux fois plus frequentes'
     s10 'bas-fonds deja cultives a 100 %'
     s11 'demande deux fois moins elastique'
     s12 'demande 1,5 fois plus elastique'
     s13 'offre des producteurs en place rigide'
     s14 'offre des producteurs en place deux fois plus elastique'
     s15 'marche sans croissance'
     s16 'croissance du marche reduite d un point'
     s17 'prix mondial du riz + 20 %'
     s18 'prix mondial du riz - 20 %'
     s19 'droits de porte sur le riz portes a 35 %'
     s20 'debouche regional des legumes (prix plancher a - 10 %)'
     s21 'riz local substitut parfait du riz importe (prix du riz fixe)'
     s22 'hypotheses du modele sectoriel : offre rigide, marche statique, riz a prix fixe'
     s23 'riz local et riz importe non substituables' / ;

scu('base',sc) = yes;
scu(us,sc)$(not sameas(sc,'CN')) = yes;
scu(un,sc)$(sameas(sc,'REF') or sameas(sc,'P1') or sameas(sc,'BF')) = yes;

* ----------------------------------------------------------------------------
* 2. DONNEES
* ----------------------------------------------------------------------------
* --- 2.1 Marches : situation de reference (esperance sur les etats climatiques)
Scalar milr 'rendement a l usinage du paddy' / 0.62 / ;

* Statuts : [V] lu dans la source primaire, [S] source secondaire, [D] derive par calcul, [H] hypothese (annexe C)
Parameter q0(i) 'offre nationale esperee (1000 t) [D] reference du modele sectoriel, calee sur UEMOA-SIAR 2024-2025'
   / rizl 173.90, mais 1030.32, sorgho 328.06, soja 310.68, leg 150.00 / ;
Parameter p0(i) 'prix bord-champ ou equivalent (FCFA/kg) : [S] ANSAT 2022, planchers du soja ; riz importe et legumes [D]'
   / rizl 160, rizm 207, mais 180, sorgho 220, soja 223, leg 237 / ;
Parameter d0(i) 'demande nationale esperee (1000 t)' ;
d0(e)      = q0(e);
d0('rizm') = 200/milr;             // 200 000 t de riz usine importees par an
d0('soja') = 0.20*q0('soja');      // le reste de la recolte est exporte

Table elaD(i,j) 'elasticites-prix de la demande [D] Lanie 2019 (QUAIDS, Togo), Kombate 2008 (riz local et importe)'
            rizl    rizm    mais    sorgho   soja    leg
   rizl    -1.29    0.91
   rizm            -0.77    0.05
   mais                    -0.93    0.10
   sorgho                          -0.42
   soja                                     -0.75
   leg                                              -0.70 ;

Table elaS(i,j) 'elasticites-prix de l offre des producteurs en place [S] estimations regionales ; soja, legumes, croisees [H]'
            rizl    mais    sorgho   soja    leg
   rizl     0.23
   mais             0.20   -0.05    -0.05
   sorgho                   0.20
   soja                              0.30
   leg                                       0.30 ;

Parameter
   elaY(i) 'elasticite-revenu de la demande [V] Lanie 2019'
           / rizl 0.37, rizm 0.37, mais 0.33, sorgho 0.33, soja 0.30, leg 0.49 /
   gr(i)   'croissance annuelle du marche' ;
Scalars
   gpop 'croissance demographique annuelle [S] recensements 2010 et 2022'  / 0.023 /
   ginc 'croissance annuelle du revenu par habitant [D] WDI 2015-2024' / 0.030 / ;
gr(i) = gpop + elaY(i)*ginc;

Parameter
   pmM(b) 'prix de parite a l importation, en multiple du prix de reference' / mais 1.30, sorgho 1.35, leg 1.40 /
   pxM(b) 'prix de parite a l exportation, en multiple du prix de reference' / mais 0.80, sorgho 0.75, leg 0.65 / ;
Scalars
   cif0 'prix CAF du riz importe (FCFA/kg d equivalent paddy) [D] 296 x 0,62' / 183.5 /
   tau0 'droits et taxes de porte sur le riz (part du prix CAF)' / 0.13 / ;

* --- 2.2 Climat
Parameter prB(k) 'probabilite de reference des etats climatiques' / sec 0.25, nor 0.50, hum 0.25 / ;
Parameter fN(k)  'coefficient national des recoltes pluviales [D] rendements du mais et du sorgho 1990-2015 (FAOSTAT)'
   / sec 0.86, nor 1.00, hum 1.15 / ;
Parameter phi(i,k) 'recolte realisee en part de la recolte attendue' ;
phi(o,k)     = fN(k)/sum(kk, prB(kk)*fN(kk));
phi('leg',k) = 1;

* --- 2.3 Amenagements : donnees techniques du modele sectoriel PROMAT-IRRIG
Parameter ynor(i,n,s) 'rendement d annee normale (t/ha)'
   / rizl.bfa.hiv 3.69, leg.bfa.cs 8.00, mais.bfa.cs 1.80
     rizl.irr.hiv 4.50, rizl.irr.cs 4.50, mais.irr.hiv 2.60, mais.irr.cs 2.60, leg.irr.cs 10.00 / ;
Table fk(n,s,k) 'coefficient de rendement des amenagements selon l etat climatique'
              sec    nor    hum
   bfa.hiv    0.93   1.00   1.00
   bfa.cs     0.86   1.00   1.00
   irr.hiv    0.97   1.00   1.00
   irr.cs     0.97   1.00   1.00 ;
Parameter cst(i,n) 'charges hors main-d oeuvre (1000 FCFA/ha et par cycle)'
   / rizl.bfa 203.6, rizl.irr 335.5, mais.bfa 120.0, mais.irr 150.0, leg.bfa 350.0, leg.irr 400.0 / ;
Parameter lab(i,n) 'travail (jours par ha et par cycle)'
   / rizl.bfa 153, rizl.irr 192, mais.bfa 95, mais.irr 100, leg.bfa 280, leg.irr 300 / ;
Parameter wreq(i) 'besoin en eau de contre-saison (1000 m3/ha)' / rizl 12.0, mais 6.0, leg 5.5 / ;
Table theta(n,s) 'part de la superficie amenagee cultivable par saison'
          hiv    cs
   bfa    1.00   0.30
   irr    1.00   1.00 ;

Table Areg(sc,r,n) 'amenagements nouveaux par scenario et par region (1000 ha)'
              bfa     irr
   P1.PLA     1.500   0.800
   P1.KAR     2.000   0.200
   P1.SAV     2.500   0.200
   CN.MAR     0.500   0.400
   CN.PLA     1.500   1.200
   CN.CEN     1.500   0.200
   CN.KAR     1.500   1.200
   CN.SAV     1.500   3.000 ;
Parameter Asc(sc,n) 'amenagements nouveaux par scenario (1000 ha)' ;
Asc(sc,n) = sum(r, Areg(sc,r,n));

Table pidx(r,i) 'indice regional des prix [D] prix de detail MAEP 2022-2024 (FAO-FPMA), moyenne ponderee = 1'
          rizl     mais     sorgho   soja    leg
   MAR    1.0463   1.0728   1.1268   1       1
   PLA    0.9792   0.9527   0.9868   1       1
   CEN    1.0022   1.0492   1.0290   1       1
   KAR    0.9812   1.0595   1.0506   1       1
   SAV    1.0022   0.9989   0.9519   1       1 ;

Parameter
   inv(n)   'cout d investissement total (millions FCFA/ha)'           / bfa 2.142, irr 14.560 /
   std(n)   'dont etudes, payees la premiere annee'                    / bfa 0.656, irr 1.968 /
   omr(n)   'entretien annuel en part de l investissement'             / bfa 0.03,  irr 0.02 /
   rpl(n)   'renouvellement des equipements a 10 ans (millions FCFA/ha)' / bfa 0, irr 5.0 /
   rate(dr) 'taux d actualisation'                                     / t06 0.06, t10 0.10, t12 0.12 / ;

Scalar budP1 'budget d investissement de P1 (millions FCFA)' ;
budP1 = sum(n, 1000*inv(n)*Asc('P1',n));
Asc('BF','bfa') = budP1/(1000*inv('bfa'));
Asc('IR','irr') = budP1/(1000*inv('irr'));
* BF et IR gardent la repartition regionale de P1
Areg('BF',r,'bfa') = Areg('P1',r,'bfa');
Areg('IR',r,'irr') = Areg('P1',r,'irr');
Parameter wreg(sc,n,i) 'prix bord-champ des zones amenagees en part du prix national' ;
wreg(sx,n,o)$sum(r, Areg(sx,r,n)) = sum(r, Areg(sx,r,n)*pidx(r,o))/sum(r, Areg(sx,r,n));

* --- 2.4 Productions deplacees par les amenagements
Parameter
   aplu(o)  'superficies pluviales (1000 ha)'  / rizl 70.77, mais 832.92, sorgho 350.12, soja 272.53 /
   yplu(o)  'rendement pluvial moyen (t/ha)'   / rizl 0.88,  mais 1.237,  sorgho 0.937,  soja 1.140 /
   cplu(o)  'charges pluviales hors travail (1000 FCFA/ha)' / rizl 79.1, mais 55, sorgho 20, soja 35 /
   lplu(o)  'travail pluvial (jours/ha)'       / rizl 87, mais 88, sorgho 88, soja 80 /
   shp(o)   'part de chaque culture dans les terres pluviales' ;
shp(o) = aplu(o)/sum(oo, aplu(oo));
Scalars
   ybft  'rendement moyen du riz de bas-fond traditionnel (t/ha)'    / 2.69 /
   cbft  'charges du riz de bas-fond traditionnel (1000 FCFA/ha)'    / 148.4 /
   lbft  'travail du riz de bas-fond traditionnel (jours/ha)'        / 110 /
   wage  'salaire agricole journalier (1000 FCFA/jour)'              / 1.75 /
   wsf0  'facteur de conversion du salaire (prix de reference)'      / 0.75 /
   utl0  'taux de mise en valeur des superficies equipees'           / 0.80 /
   duty  'dotation en eau de contre-saison (1000 m3/ha equipe)'      / 9.0 /
   dspb0 'part des bas-fonds amenages deja cultivee en riz traditionnel' / 0.5 / ;

* --- 2.5 Pentes des courbes au point de reference (matrices symetriques)
Parameters
   bD(i,j) 'pente de la demande : baisse de la demande de i pour 1 FCFA/kg de plus sur j'
   bS(i,j) 'pente de l offre : hausse de l offre de i pour 1 FCFA/kg de plus sur j' ;
bD(i,i) = -elaD(i,i)*d0(i)/p0(i);
bD(i,j)$(ord(i) < ord(j) and elaD(i,j)) = -elaD(i,j)*d0(i)/p0(j);
bD(j,i)$(ord(i) < ord(j) and elaD(i,j)) = bD(i,j);
bS(o,o) =  elaS(o,o)*q0(o)/p0(o);
bS(o,oo)$(ord(o) < ord(oo) and elaS(o,oo)) = elaS(o,oo)*q0(o)/p0(oo);
bS(oo,o)$(ord(o) < ord(oo) and elaS(o,oo)) = bS(o,oo);

Parameter elaImp(i,j) 'elasticites impliquees par la symetrie (controle)' ;
elaImp(i,j)$d0(i) = -bD(i,j)*p0(j)/d0(i);
display "=== DONNEES : pentes et elasticites impliquees par la symetrie ===", bD, bS, elaImp, gr, phi, Asc, wreg;

* ============================================================================
* ETAPE B (didactique) : DES ELASTICITES AUX PENTES, VERIFICATION A LA MAIN
* ============================================================================
* pente = elasticite x quantite / prix. Exemple : legumes, 0,70 x 150 / 237 = 0,443
* millier de tonnes de demande en moins par FCFA/kg de plus.
Set vp 'verification des pentes' / elasticite, quantite, prix, pente / ;
Parameter tabPente(i,j,vp) 'pentes de la demande recalculees (quantite en 1000 t, prix en FCFA/kg)' ;
tabPente(i,i,'elasticite') = elaD(i,i);
tabPente(i,i,'quantite')   = d0(i);
tabPente(i,i,'prix')       = p0(i);
tabPente(i,i,'pente')      = -elaD(i,i)*d0(i)/p0(i);
tabPente('rizl','rizm','elasticite') = elaD('rizl','rizm');
tabPente('rizl','rizm','quantite')   = d0('rizl');
tabPente('rizl','rizm','prix')       = p0('rizm');
tabPente('rizl','rizm','pente')      = -elaD('rizl','rizm')*d0('rizl')/p0('rizm');
option tabPente:4:2:1;
display "=== ETAPE B : DES ELASTICITES AUX PENTES ===", tabPente;

* ============================================================================
* ETAPE A (didactique) : UN SEUL MARCHE, POUR COMPRENDRE LA COMPLEMENTARITE
* ============================================================================
* Marche des legumes seul. Demande : D = 150 - 0,443 x (P - 237). Offre : 150 + choc.
* Le prix est libre entre le plancher (parite d exportation, 65 % de 237 = 154,05) et
* le plafond (parite d importation, 140 % de 237 = 331,8).
*   - si le prix reste au-dessus du plancher, on n exporte rien ;
*   - si le prix touche le plancher, l excedent part a l exportation.
* C est une condition de complementarite : (P - plancher) x exportations = 0.
Set ch 'chocs d offre du mini-modele' / c0 'aucun choc', c20 '+ 20 000 t', c40 '+ 40 000 t', c60 '+ 60 000 t', m60 '- 60 000 t' / ;
Parameter dQ(ch) 'choc d offre (1000 t)' / c0 0, c20 20, c40 40, c60 60, m60 -60 / ;
Scalars bL 'pente de la demande de legumes (1000 t par FCFA/kg)', choc 'choc courant (1000 t)' / 0 /
        pInf 'prix plancher (FCFA/kg)', pSup 'prix plafond (FCFA/kg)' ;
bL = bD('leg','leg');  pInf = pxM('leg')*p0('leg');  pSup = pmM('leg')*p0('leg');
Variable PL 'prix des legumes (FCFA/kg)' ;
Positive Variables ML 'importations (1000 t)', XL 'exportations (1000 t)' ;
Equations
   mMkt 'offre + importations - exportations = demande   _|_ prix'
   mImp 'prix au plus egal au plafond                    _|_ importations'
   mExp 'prix au moins egal au plancher                  _|_ exportations' ;
mMkt..  q0('leg') + choc + ML - XL =e= d0('leg') - bL*(PL - p0('leg'));
mImp..  pSup - PL =g= 0;
mExp..  PL - pInf =g= 0;
Model mini 'un marche, trois conditions de complementarite' / mMkt.PL, mImp.ML, mExp.XL / ;
Set cm 'colonnes du mini-modele' / choc, prixLibre, prix, demande, exportations, importations, gainConso / ;
Parameter tabMini(ch,cm) 'mini-modele : prix sans bornes, prix d equilibre, quantites (1000 t) et gain des consommateurs (millions FCFA)' ;
PL.l = p0('leg');
option limRow = 3, limCol = 3;
loop(ch,
   choc = dQ(ch);
   solve mini using mcp;
   option limRow = 0, limCol = 0;
   tabMini(ch,'choc')         = dQ(ch);
   tabMini(ch,'prixLibre')    = p0('leg') - dQ(ch)/bL;
   tabMini(ch,'prix')         = PL.l;
   tabMini(ch,'demande')      = d0('leg') - bL*(PL.l - p0('leg'));
   tabMini(ch,'exportations') = XL.l;
   tabMini(ch,'importations') = ML.l;
*  regle du trapeze : baisse du prix x moyenne des quantites avant et apres
   tabMini(ch,'gainConso')    = (p0('leg') - PL.l)*(d0('leg') + tabMini(ch,'demande'))/2;
);
option tabMini:2:1:1;
display "=== ETAPE A : MINI-MODELE A UN MARCHE ===", bL, pInf, pSup, tabMini;


* ----------------------------------------------------------------------------
* 3. JEUX DE PARAMETRES : REFERENCE, SENSIBILITE, MONTE-CARLO
* ----------------------------------------------------------------------------
Parameters
   mInv(u)  'multiplicateur du cout d investissement'
   mYld(u)  'multiplicateur des rendements des systemes amenages'
   utlU(u)  'taux de mise en valeur'
   dlyU(u)  'retard des travaux (annees)'
   wsfU(u)  'facteur de conversion du salaire'
   dspU(u)  'part des bas-fonds deja cultivee'
   prU(u,k) 'probabilites des etats climatiques'
   mD(u)    'multiplicateur des pentes de la demande'
   mS(u)    'multiplicateur des pentes de l offre'
   eRl(u)   'multiplicateur de la pente propre de la demande de riz local'
   mX(u)    'multiplicateur de la substitution entre riz local et riz importe'
   gMul(u)  'multiplicateur de la croissance du marche'
   dG(u)    'ecart ajoute a la croissance du marche'
   mPw(u)   'multiplicateur du prix mondial du riz'
   tauU(u)  'droits de porte sur le riz'
   pxU(u,b) 'prix de parite a l exportation (multiple du prix de reference)' ;

* le rapport de suivi d octobre 2026 indique 0 ha realise : un an de retard dans la reference
mInv(u) = 1; mYld(u) = 1; utlU(u) = utl0; dlyU(u) = 1; wsfU(u) = wsf0; dspU(u) = dspb0; prU(u,k) = prB(k);
mD(u) = 1; mS(u) = 1; eRl(u) = 1; mX(u) = 1; gMul(u) = 1; dG(u) = 0; mPw(u) = 1; tauU(u) = tau0; pxU(u,b) = pxM(b);

mInv('s1') = 1.30;   mInv('s2') = 1.57;   mInv('s3') = 0.70;
mYld('s4') = 0.80;   mYld('s5') = 1.20;   utlU('s6') = 0.60;   dlyU('s7') = 3;   wsfU('s8') = 1.00;
prU('s9','sec') = 0.50; prU('s9','nor') = 0.35; prU('s9','hum') = 0.15;
dspU('s10') = 1.00;
mD('s11') = 0.50;    mD('s12') = 1.50;    mS('s13') = 0;       mS('s14') = 2.00;
gMul('s15') = 0;     dG('s16') = -0.01;   mPw('s17') = 1.20;   mPw('s18') = 0.80;
tauU('s19') = 0.35;  pxU('s20','leg') = 0.90;
eRl('s21') = 500;
mS('s22') = 0;       gMul('s22') = 0;     eRl('s22') = 500;
mX('s23') = 0;

* loi triangulaire (minimum, mode, maximum) par inversion de la fonction de repartition
$macro tri(a1,m1,b1,w) ((a1 + sqrt(w*(b1-a1)*(m1-a1)))$(w < (m1-a1)/(b1-a1)) + (b1 - sqrt((1-w)*(b1-a1)*(b1-m1)))$(w >= (m1-a1)/(b1-a1)))
Set v 'parametres aleatoires' / cout, rend, valeur, dem, off, crois, pmond / ;
Parameter rnd(u,v) 'tirages uniformes sur (0,1)' ;
execSeed = 20261231;
rnd(un,v) = uniform(0,1);
mInv(un) = tri(0.90, 1.00, 1.60, rnd(un,'cout'));
mYld(un) = tri(0.70, 1.00, 1.20, rnd(un,'rend'));
utlU(un) = tri(0.50, 0.80, 0.95, rnd(un,'valeur'));
mD(un)   = tri(0.50, 1.00, 1.50, rnd(un,'dem'));
mS(un)   = tri(0.00, 1.00, 2.00, rnd(un,'off'));
dG(un)   = tri((-0.015), 0, 0.010, rnd(un,'crois'));
mPw(un)  = tri(0.80, 1.00, 1.25, rnd(un,'pmond'));
dlyU(un) = uniformInt(1, 4);

* calendrier : etudes en annee 1, moitie des travaux en annees 2 et 3 ; CN en cinq tranches
Parameters
   wk(sc,y)     'calendrier des travaux (part realisee dans l annee)'
   eff(u,sc,y)  'part des superficies nouvelles en production dans l annee'
   done(u,sc,y) 'part des amenagements achevee avant l annee' ;
wk(sx,'y2') = 0.5;  wk(sx,'y3') = 0.5;
wk('CN',y)  = 0;    wk('CN',y)$(ord(y) >= 2 and ord(y) <= 6) = 0.2;
* montee en production : 50 %, 75 % puis 100 % a partir de l annee qui suit les travaux
eff(u,sx,y)  = sum(yy$(wk(sx,yy) and ord(y) - ord(yy) - dlyU(u) >= 1),
                   wk(sx,yy)*min(1, 0.25 + 0.25*(ord(y) - ord(yy) - dlyU(u))));
done(u,sx,y) = sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) < ord(y)), wk(sx,yy));

* ----------------------------------------------------------------------------
* 4. MODELE
* ----------------------------------------------------------------------------
Parameters
   pr(k)        'probabilites courantes'
   G(i,y)       'taille du marche par rapport a l annee de reference'
   H(i,j,y)     'pentes courantes de la demande'
   HS(i,j,y)    'pentes courantes de l offre'
   bDu(i,j)     'pentes de la demande du jeu de parametres'
   bSu(i,j)     'pentes de l offre du jeu de parametres'
   kD(i)        'constante de calibrage de la demande (1000 t)'
   ptc(i)       'prix attendu de calibrage (FCFA/kg)'
   pfx(i)       'prix fixes par le marche mondial (FCFA/kg)'
   pMx(b)       'prix de parite a l importation (FCFA/kg)'
   pXx(b)       'prix de parite a l exportation (FCFA/kg)'
   yk(i,n,s,k)  'rendement des amenagements par etat climatique (t/ha)'
   cA(i,n)      'cout de production par hectare amenage (1000 FCFA/ha)'
   Aeff(n,y)    'superficie nouvelle en production (1000 ha)'
   cap(n,s,y)   'superficie cultivable par saison (1000 ha)'
   wcap(y)      'eau de contre-saison disponible (millions de m3)'
   dsp(i,y,k)   'production deplacee par les amenagements (1000 t)'
   wr(n,i)      'ecart regional de prix du scenario courant' ;
Scalars utl 'taux de mise en valeur courant', wsh 'salaire de reference courant (1000 FCFA/jour)', tarS 'droit de porte specifique (FCFA/kg)' ;

Variable
   P(i,y,k)     'prix (FCFA/kg)' ;
Positive Variables
   M(i,y,k)     'importations (1000 t)'
   XE(i,y,k)    'exportations (1000 t)'
   XA(i,n,s,y)  'superficie cultivee sur les amenagements nouveaux (1000 ha)'
   RL(n,s,y)    'rente de la terre amenagee (1000 FCFA/ha)'
   RW(y)        'rente de l eau de contre-saison (1000 FCFA par 1000 m3)' ;

Equations
   eMkt(i,y,k)    'equilibre du marche                         _|_ prix'
   eImp(i,y,k)    'prix au plus egal a la parite d importation _|_ importations'
   eExp(i,y,k)    'prix au moins egal a la parite d exportation _|_ exportations'
   eAct(i,n,s,y)  'marge esperee au plus egale aux rentes      _|_ superficie'
   eLand(n,s,y)   'terre amenagee disponible                   _|_ rente de la terre'
   eWat(y)        'eau de contre-saison disponible             _|_ rente de l eau' ;

* offre des producteurs en place + production des amenagements + echanges = demande
eMkt(e,y,k)..
     phi(e,k)*( G(e,y)*q0(e) + sum(o, HS(e,o,y)*(sum(kk, pr(kk)*phi(o,kk)*P(o,y,kk)) - ptc(o))) )
   - dsp(e,y,k)
   + sum((n,s)$a(e,n,s), yk(e,n,s,k)*XA(e,n,s,y))
   + (M(e,y,k) - XE(e,y,k))$b(e)
  =e= G(e,y)*(d0(e) + kD(e)) - sum(j, H(e,j,y)*(P(j,y,k) - p0(j)));

eImp(b,y,k)..  pMx(b) - P(b,y,k) =g= 0;

eExp(b,y,k)..  P(b,y,k) - pXx(b) =g= 0;

eAct(a(i,n,s),y)$cap(n,s,y)..
     RL(n,s,y) + (wreq(i)*RW(y))$(sameas(n,'irr') and sameas(s,'cs')) + cA(i,n)
   - sum(k, pr(k)*yk(i,n,s,k)*wr(n,i)*P(i,y,k)) =g= 0;

eLand(n,s,y)$cap(n,s,y)..  cap(n,s,y) - sum(i$a(i,n,s), XA(i,n,s,y)) =g= 0;

eWat(y)$wcap(y)..          wcap(y) - sum(i$a(i,'irr','cs'), wreq(i)*XA(i,'irr','cs',y)) =g= 0;

Model ep 'equilibre partiel multi-marches' / eMkt.P, eImp.M, eExp.XE, eAct.XA, eLand.RL, eWat.RW / ;

* --- modele de calibrage : une annee, sans programme, offre egale a la recolte observee
Variables      PC(i,k) 'prix de calibrage', KV(i) 'constante de la demande' ;
Positive Variables MC(i,k) 'importations', XC(i,k) 'exportations' ;
Equations      eCMkt(i,k), eCImp(i,k), eCExp(i,k), eCMean(i) ;

eCMkt(e,k)..   phi(e,k)*q0(e) + (MC(e,k) - XC(e,k))$b(e)
               =e= d0(e) + KV(e) - sum(ee, bDu(e,ee)*(PC(ee,k) - p0(ee)));
eCImp(b,k)..   pmM(b)*p0(b) - PC(b,k) =g= 0;
eCExp(b,k)..   PC(b,k) - pxM(b)*p0(b) =g= 0;
eCMean(e)..    sum(k, prB(k)*PC(e,k)) =e= p0(e);

Model cal 'calibrage' / eCMkt.PC, eCImp.MC, eCExp.XC, eCMean.KV / ;

* ----------------------------------------------------------------------------
* 5. RESOLUTION : CALIBRAGE PUIS SCENARIOS POUR CHAQUE JEU DE PARAMETRES
* ----------------------------------------------------------------------------
Parameters
   resKD(u,i)        'constante de calibrage de la demande (1000 t)'
   resCal(u)         'statut du calibrage (1 = resolu)'
   resMS(u,sc)       'statut du modele (1 = equilibre trouve)'
   resW(u,sc,y)      'bien-etre espere, a une constante pres (millions FCFA)'
   resAg(u,sc,ag,y)  'bien-etre espere par agent, a une constante pres (millions FCFA)'
   resA(u,sc,n)      'superficies amenagees (1000 ha)'
   resP(sc,i,y,k)    'prix (FCFA/kg)'
   resD(sc,i,y,k)    'demande (1000 t)'
   resQ(sc,i,y,k)    'offre des producteurs en place, nette des productions deplacees (1000 t)'
   resQA(sc,i,y,k)   'production des amenagements nouveaux (1000 t)'
   resZ(sc,i,y)      'recolte attendue des producteurs en place (1000 t)'
   resPT(sc,i,y)     'prix attendu par les producteurs (FCFA/kg)'
   resM(sc,i,y,k)    'importations (1000 t)'
   resXE(sc,i,y,k)   'exportations (1000 t)'
   resXA(sc,i,n,s,y) 'superficie cultivee sur les amenagements nouveaux (1000 ha)'
   resRL(sc,n,s,y)   'rente de la terre amenagee (1000 FCFA/ha)'
   resRW(sc,y)       'rente de l eau (1000 FCFA par 1000 m3)'
   resAgK(sc,ag,y,k) 'bien-etre par agent et par etat climatique (millions FCFA)'
   resPcal(i,k)      'prix de calibrage par etat climatique (FCFA/kg)'
   resPm(u,sc,i)     'prix moyen en annee 10 (FCFA/kg)'
   dspv(y,k)         'valeur des productions deplacees (millions FCFA)'
   pt(i,y)           'prix attendu par les producteurs (FCFA/kg)'
   wCS(y,k), wPE(y,k), wTA(y,k), wPR(y,k), wPi(y), csave(y) ;

ep.solveLink = 5;  cal.solveLink = 5;  ep.holdFixed = 1;  cal.holdFixed = 1;
cal.solPrint = 2;
P.l(i,y,k) = p0(i);  PC.l(e,k) = p0(e);

loop(u,
*  pentes du jeu de parametres, puis calibrage aux conditions observees
   bDu(i,j) = mD(u)*bD(i,j);
   bDu('rizl','rizl') = eRl(u)*bDu('rizl','rizl');
   bDu('rizl','rizm') = mX(u)*bDu('rizl','rizm');  bDu('rizm','rizl') = mX(u)*bDu('rizm','rizl');
   bSu(i,j) = mS(u)*bS(i,j);
   ep.solPrint = 2$(not sameas(u,'base'));
   solve cal using mcp;
   resCal(u) = 1$(cal.modelStat = 1 and cal.solveStat = 1);
   kD(i) = 0;  kD(e) = KV.l(e);  resKD(u,e) = kD(e);
   ptc(o) = p0(o);  ptc(e) = sum(k, prB(k)*phi(e,k)*PC.l(e,k));
   resPcal(e,k)$sameas(u,'base') = PC.l(e,k);

*  environnement de la simulation
   pr(k) = prU(u,k);  utl = utlU(u);  wsh = wage*wsfU(u);
   G(i,y)    = power(1 + gMul(u)*gr(i) + dG(u), ord(y));
   H(i,j,y)  = sqrt(G(i,y)*G(j,y))*bDu(i,j);
   HS(i,j,y) = sqrt(G(i,y)*G(j,y))*bSu(i,j);
   pfx(i) = p0(i);
   pfx('rizm') = p0('rizm') + (mPw(u)*(1 + tauU(u)) - (1 + tau0))*cif0;
   tarS   = tauU(u)*mPw(u)*cif0;
   pMx(b) = pmM(b)*p0(b);  pXx(b) = pxU(u,b)*p0(b);
   yk(i,n,s,k)$a(i,n,s) = ynor(i,n,s)*fk(n,s,k)*mYld(u);
   cA(i,n) = cst(i,n) + wsh*lab(i,n);
   P.fx(i,y,k)$(not e(i)) = pfx(i);

   loop(sc$scu(u,sc),
      Aeff(n,y)  = Asc(sc,n)*eff(u,sc,y);
      cap(n,s,y) = theta(n,s)*utl*Aeff(n,y);
      wcap(y)    = duty*utl*Aeff('irr',y);
*     un hectare de bas-fond amenage retire dspU ha de riz traditionnel ;
*     un hectare irrigue retire un hectare de terre pluviale, a l assolement moyen
      wr(n,i)    = wreg(sc,n,i);
      dsp(o,y,k) = phi(o,k)*( (dspU(u)*ybft*Aeff('bfa',y))$sameas(o,'rizl') + shp(o)*yplu(o)*Aeff('irr',y) );
      csave(y)   = dspU(u)*Aeff('bfa',y)*(cbft + wsh*lbft) + Aeff('irr',y)*sum(o, shp(o)*(cplu(o) + wsh*lplu(o)));

      XA.lo(i,n,s,y) = 0;  XA.up(i,n,s,y) = +inf;  XA.fx(i,n,s,y)$(not a(i,n,s) or cap(n,s,y) = 0) = 0;
      RL.lo(n,s,y) = 0;    RL.up(n,s,y) = +inf;    RL.fx(n,s,y)$(cap(n,s,y) = 0) = 0;
      RW.lo(y) = 0;        RW.up(y) = +inf;        RW.fx(y)$(wcap(y) = 0) = 0;

      solve ep using mcp;
      resMS(u,sc)  = 1$(ep.modelStat = 1 and ep.solveStat = 1);
      resA(u,sc,n) = Asc(sc,n);

*     bien-etre, mesure a une constante pres qui s elimine dans l ecart avec REF
      pt(o,y)  = sum(k, pr(k)*phi(o,k)*P.l(o,y,k));
      wCS(y,k) = - sum(i, G(i,y)*(d0(i) + kD(i))*(P.l(i,y,k) - p0(i)))
                 + 0.5*sum((i,j), H(i,j,y)*(P.l(i,y,k) - p0(i))*(P.l(j,y,k) - p0(j)));
      wPi(y)   = sum(o, G(o,y)*q0(o)*(pt(o,y) - ptc(o)))
                 + 0.5*sum((o,oo), HS(o,oo,y)*(pt(o,y) - ptc(o))*(pt(oo,y) - ptc(oo)));
*     producteurs en place : profit realise dans l etat k, moins la marge des productions deplacees
      wPR(y,k) = wPi(y) + sum(o, (phi(o,k)*P.l(o,y,k) - pt(o,y))
                                 *(G(o,y)*q0(o) + sum(oo, HS(o,oo,y)*(pt(oo,y) - ptc(oo)))));
*     exploitants des perimetres : marge des cultures nouvelles moins marge des cultures deplacees
      dspv(y,k) = sum(o, P.l(o,y,k)*phi(o,k)*( (wr('bfa',o)*dspU(u)*ybft*Aeff('bfa',y))$sameas(o,'rizl')
                                              + wr('irr',o)*shp(o)*yplu(o)*Aeff('irr',y) ));
      wPE(y,k) = sum(a(i,n,s), (yk(i,n,s,k)*wr(n,i)*P.l(i,y,k) - cA(i,n))*XA.l(i,n,s,y)) - dspv(y,k) + csave(y);
      wTA(y,k) = tarS*(G('rizm',y)*d0('rizm') - sum(j, H('rizm',j,y)*(P.l(j,y,k) - p0(j))));

      resAg(u,sc,'cons',y) = sum(k, pr(k)*wCS(y,k));
      resAg(u,sc,'prod',y) = sum(k, pr(k)*wPR(y,k));
      resAg(u,sc,'peri',y) = sum(k, pr(k)*wPE(y,k));
      resAg(u,sc,'etat',y) = sum(k, pr(k)*wTA(y,k));
      resW(u,sc,y) = sum(ag, resAg(u,sc,ag,y));
      resPm(u,sc,e) = sum(k, pr(k)*P.l(e,'y10',k));

      if(sameas(u,'base'),
         resP(sc,i,y,k)  = P.l(i,y,k);
         resD(sc,i,y,k)  = G(i,y)*(d0(i) + kD(i)) - sum(j, H(i,j,y)*(P.l(j,y,k) - p0(j)));
         resQ(sc,o,y,k)  = phi(o,k)*(G(o,y)*q0(o) + sum(oo, HS(o,oo,y)*(pt(oo,y) - ptc(oo)))) - dsp(o,y,k);
         resQA(sc,i,y,k) = sum((n,s)$a(i,n,s), yk(i,n,s,k)*XA.l(i,n,s,y));
         resZ(sc,o,y)    = G(o,y)*q0(o) + sum(oo, HS(o,oo,y)*(pt(oo,y) - ptc(oo)));
         resPT(sc,o,y)   = pt(o,y);
         resM(sc,b,y,k)  = M.l(b,y,k);
         resXE(sc,b,y,k) = XE.l(b,y,k);
         resXA(sc,i,n,s,y)$a(i,n,s) = XA.l(i,n,s,y);
         resRL(sc,n,s,y) = RL.l(n,s,y);
         resRW(sc,y)     = RW.l(y);
         resAgK(sc,'cons',y,k) = wCS(y,k);  resAgK(sc,'prod',y,k) = wPR(y,k);
         resAgK(sc,'peri',y,k) = wPE(y,k);  resAgK(sc,'etat',y,k) = wTA(y,k);
      );
   );
);

* ----------------------------------------------------------------------------
* 6. ANALYSE COUTS-AVANTAGES
* ----------------------------------------------------------------------------
Parameters
   invS(u,sc)     'etudes (millions FCFA)'
   invW(u,sc)     'travaux et equipements (millions FCFA)'
   omA(u,sc)      'entretien annuel en regime de croisiere (millions FCFA)'
   rpA(u,sc)      'renouvellement des equipements (millions FCFA)'
   CFb(u,sc,y)    'avantages (millions FCFA)'
   CFa(u,sc,ag,y) 'avantages par agent (millions FCFA)'
   CFc(u,sc,y)    'couts (millions FCFA)'
   CF(u,sc,y)     'flux net (millions FCFA)'
   NPV(u,sc,dr)   'valeur actuelle nette (millions FCFA)'
   PVB(u,sc)      'valeur actuelle des avantages a 6 % (millions FCFA)'
   PVC(u,sc)      'valeur actuelle des couts a 6 % (millions FCFA)'
   PVI(u,sc)      'valeur actuelle de l investissement a 6 % (millions FCFA)'
   PVA(u,sc,ag)   'valeur actuelle des avantages par agent a 6 % (millions FCFA)'
   BCR(u,sc)      'ratio avantages-couts a 6 %'
   EIRR(u,sc)     'taux de rentabilite economique (%)'
   lo(u,sc), hi(u,sc), mid(u,sc), fmid(u,sc) ;

CFa(u,sx,ag,y)$scu(u,sx) = resAg(u,sx,ag,y) - resAg(u,'REF',ag,y);
CFb(u,sx,y)$scu(u,sx)    = resW(u,sx,y) - resW(u,'REF',y);
invS(u,sx)$scu(u,sx) = mInv(u)*sum(n, 1000*std(n)*resA(u,sx,n));
invW(u,sx)$scu(u,sx) = mInv(u)*sum(n, 1000*(inv(n) - std(n))*resA(u,sx,n));
omA(u,sx)$scu(u,sx)  = sum(n, 1000*omr(n)*inv(n)*resA(u,sx,n));
rpA(u,sx)$scu(u,sx)  = sum(n, 1000*rpl(n)*resA(u,sx,n));

CFc(u,sx,y)$scu(u,sx) = invS(u,sx)$(ord(y) = 1)
                      + invW(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) = ord(y)), wk(sx,yy))
                      + omA(u,sx)*done(u,sx,y)
                      + rpA(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) + 10 = ord(y)), wk(sx,yy));
CF(u,sx,y)$scu(u,sx)  = CFb(u,sx,y) - CFc(u,sx,y);

NPV(u,sx,dr)$scu(u,sx) = sum(y, CF(u,sx,y)/power(1 + rate(dr), ord(y)));
PVB(u,sx)$scu(u,sx)    = sum(y, CFb(u,sx,y)/power(1.06, ord(y)));
PVC(u,sx)$scu(u,sx)    = sum(y, CFc(u,sx,y)/power(1.06, ord(y)));
PVA(u,sx,ag)$scu(u,sx) = sum(y, CFa(u,sx,ag,y)/power(1.06, ord(y)));
PVI(u,sx)$scu(u,sx)    = sum(y, (invS(u,sx)$(ord(y) = 1)
                         + invW(u,sx)*sum(yy$(wk(sx,yy) and ord(yy) + dlyU(u) = ord(y)), wk(sx,yy)))/power(1.06, ord(y)));
BCR(u,sx)$(scu(u,sx) and PVC(u,sx) > 0) = PVB(u,sx)/PVC(u,sx);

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
* ETAPE C (didactique) : LE MARCHE DES LEGUMES DE L ANNEE 10, DECOMPOSE
* ============================================================================
Set dc 'decomposition du marche' / prix, demande, offreEnPlace, amenagements, importations, exportations, ecart / ;
Parameter tabMarche(sc,i,k,dc) 'annee 10 : prix (FCFA/kg) et quantites (1000 t) ; ecart = offre totale - demande' ;
tabMarche(sc,e,k,'prix')         = resP(sc,e,'y10',k);
tabMarche(sc,e,k,'demande')      = resD(sc,e,'y10',k);
tabMarche(sc,e,k,'offreEnPlace') = resQ(sc,e,'y10',k);
tabMarche(sc,e,k,'amenagements') = resQA(sc,e,'y10',k);
tabMarche(sc,e,k,'importations') = resM(sc,e,'y10',k);
tabMarche(sc,e,k,'exportations') = resXE(sc,e,'y10',k);
tabMarche(sc,e,k,'ecart')        = resQ(sc,e,'y10',k) + resQA(sc,e,'y10',k) + resM(sc,e,'y10',k) - resXE(sc,e,'y10',k) - resD(sc,e,'y10',k);
* gain des consommateurs de legumes en annee normale, par la regle du trapeze
Set tz 'trapeze' / prixRef, prixP1, demRef, demP1, gain / ;
Parameter tabTrap(sc,tz) 'legumes, annee 10, annee normale : gain des consommateurs par le trapeze (millions FCFA)' ;
tabTrap(sx,'prixRef') = resP('REF','leg','y10','nor');
tabTrap(sx,'prixP1')  = resP(sx,'leg','y10','nor');
tabTrap(sx,'demRef')  = resD('REF','leg','y10','nor');
tabTrap(sx,'demP1')   = resD(sx,'leg','y10','nor');
tabTrap(sx,'gain')    = (tabTrap(sx,'prixRef') - tabTrap(sx,'prixP1'))*(tabTrap(sx,'demRef') + tabTrap(sx,'demP1'))/2;

* ============================================================================
* ETAPE D (didactique) : LES FLUX PAR AGENT ET LA DICHOTOMIE DU TAUX DE RENTABILITE
* ============================================================================
Set fl 'colonnes du tableau des flux' / cons, prod, peri, etat, avantages, couts, net, facteur, actualise / ;
Parameter tabFlux(sc,y,fl) 'flux du jeu de reference (millions FCFA) ; facteur = 1/1,06^t' ;
tabFlux(sx,y,'cons')      = CFa('base',sx,'cons',y);
tabFlux(sx,y,'prod')      = CFa('base',sx,'prod',y);
tabFlux(sx,y,'peri')      = CFa('base',sx,'peri',y);
tabFlux(sx,y,'etat')      = CFa('base',sx,'etat',y);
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
* 7. TABLEAUX DE RESULTATS
* ----------------------------------------------------------------------------
Set yr(y) 'annees affichees' / y5, y10, y20 / ;
Parameters
   tabCal(i,*)    'calibrage : prix par etat climatique (FCFA/kg) et constante de la demande (1000 t)'
   tabSc(sc,*)    'synthese des scenarios (millions FCFA)'
   tabDec(sc,*)   'valeur actuelle a 6 % par agent (millions FCFA)'
   tabPrix(sc,i,y) 'prix moyen (FCFA/kg)'
   tabVar(sc,i,y) 'variation du prix moyen par rapport a REF (%)'
   tabPk(sc,i,k)  'prix par etat climatique en annee 10 (FCFA/kg)'
   tabRiz(sc,*)   'riz en annee 10 (1000 t d equivalent paddy)'
   tabAct(sc,i,n,s) 'assolement des amenagements nouveaux en annee 10 (1000 ha)'
   tabRente(sc,*) 'rentes en annee 10 (1000 FCFA/ha ; eau : FCFA/m3)'
   tabCF(sc,y)    'flux nets de reference (millions FCFA)'
   tabSens(u,*)   'sensibilite : VAN a 6 % (millions FCFA), TRE (%) et variation des prix de P1 en annee 10 (%)'
   tabStat(*)     'controle des resolutions' ;

tabCal(e,k)    = resPcal(e,k);
tabCal(e,'KD') = resKD('base',e);

tabSc(sx,'BF_ha')     = 1000*resA('base',sx,'bfa');
tabSc(sx,'IRR_ha')    = 1000*resA('base',sx,'irr');
tabSc(sx,'Invest')    = invS('base',sx) + invW('base',sx);
tabSc(sx,'Avant_y10') = CFb('base',sx,'y10');
tabSc(sx,'VAN_6')     = NPV('base',sx,'t06');
tabSc(sx,'VAN_10')    = NPV('base',sx,'t10');
tabSc(sx,'VAN_12')    = NPV('base',sx,'t12');
tabSc(sx,'TRE_pct')   = EIRR('base',sx);
tabSc(sx,'RatioAC')   = BCR('base',sx);
tabSc(sx,'CoutCrit')  = 1 + NPV('base',sx,'t06')/PVI('base',sx);

tabDec(sx,'Consommateurs') = PVA('base',sx,'cons');
tabDec(sx,'ProdEnPlace')   = PVA('base',sx,'prod');
tabDec(sx,'Perimetres')    = PVA('base',sx,'peri');
tabDec(sx,'EtatRecettes')  = PVA('base',sx,'etat');
tabDec(sx,'Avantages')     = PVB('base',sx);
tabDec(sx,'Couts')         = -PVC('base',sx);
tabDec(sx,'VAN_6')         = NPV('base',sx,'t06');

tabPrix(sc,e,yr) = sum(k, prB(k)*resP(sc,e,yr,k));
tabVar(sx,e,yr)  = 100*(tabPrix(sx,e,yr)/tabPrix('REF',e,yr) - 1);
tabPk(sc,e,k)    = resP(sc,e,'y10',k);

tabRiz(sc,'RizLocal')   = sum(k, prB(k)*(resQ(sc,'rizl','y10',k) + resQA(sc,'rizl','y10',k)));
tabRiz(sc,'RizLocSec')  = resQ(sc,'rizl','y10','sec') + resQA(sc,'rizl','y10','sec');
tabRiz(sc,'RizImporte') = sum(k, prB(k)*resD(sc,'rizm','y10',k));
tabRiz(sc,'Autosuff')   = 100*tabRiz(sc,'RizLocal')/(tabRiz(sc,'RizLocal') + tabRiz(sc,'RizImporte'));
tabRiz(sc,'FactureCAF') = cif0*tabRiz(sc,'RizImporte');

tabAct(sx,i,n,s)$a(i,n,s) = resXA(sx,i,n,s,'y10');
tabRente(sx,'BF_pluies')  = resRL(sx,'bfa','hiv','y10');
tabRente(sx,'BF_contre')  = resRL(sx,'bfa','cs','y10');
tabRente(sx,'IRR_pluies') = resRL(sx,'irr','hiv','y10');
tabRente(sx,'IRR_contre') = resRL(sx,'irr','cs','y10');
tabRente(sx,'Eau')        = resRW(sx,'y10');

tabCF(sx,y) = CF('base',sx,y);

tabSens(u,'dP_riz')$(scu(u,'P1') and not un(u)) = 100*(resPm(u,'P1','rizl')/resPm(u,'REF','rizl') - 1);
tabSens(u,'dP_leg')$(scu(u,'P1') and not un(u)) = 100*(resPm(u,'P1','leg')/resPm(u,'REF','leg') - 1);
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

tabStat('Calibrages')         = card(u);
tabStat('CalibragesResolus')  = sum(u, resCal(u));
tabStat('Equilibres')         = sum(scu(u,sc), 1);
tabStat('EquilibresTrouves')  = sum(scu(u,sc), resMS(u,sc));

option tabCal:2:1:1, tabSc:1:1:1, tabDec:1:1:1, tabPrix:1:2:1, tabVar:2:2:1, tabPk:1:2:1, tabRiz:1:1:1,
       tabAct:3:1:3, tabRente:1:1:1, tabSens:1:1:1, tabMC:1:1:1, tabStat:0;
display "=== ETAPE 1 : CALIBRAGE ===", tabCal;
display "=== ETAPE 2 : CONTROLE DES RESOLUTIONS ===", tabStat;
display "=== ETAPE 3 : RESULTATS PAR SCENARIO (millions FCFA) ===", tabSc, tabDec;
display "=== ETAPE 4 : PRIX, RIZ, ASSOLEMENT ET RENTES ===", tabPrix, tabVar, tabPk, tabRiz, tabAct, tabRente;
display "=== ETAPE 5 : SENSIBILITE ===", tabSens;
display "=== ETAPE 6 : MONTE-CARLO (%NMC% tirages) ===", tabMC;
option tabMarche:2:3:1, tabTrap:2:1:1, tabFlux:1:2:1, trace:3:1:1;
display "=== ETAPE C : MARCHES DE L ANNEE 10 ===", tabMarche, tabTrap;
display "=== ETAPE D : FLUX PAR AGENT ET DICHOTOMIE ===", tabFlux, trace;

execute_unload 'ep_didactique.gdx';
