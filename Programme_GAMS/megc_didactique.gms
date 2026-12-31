$title MEGC didactique du Togo : de la matrice de comptabilite sociale aux simulations

$onText
PROGRAMME DU DIDACTICIEL "Construire un modele d equilibre general calculable (MEGC)
a partir d une matrice de comptabilite sociale (MCS)".

C est le modele MEGC-PROMAT de l article, reduit a l essentiel pour apprendre :
memes comptes, memes equations, memes elasticites de reference, mais sans les
boucles de sensibilite ni les tirages aleatoires.

Les dix etapes du programme suivent les chapitres du didacticiel
   1. Les comptes de la MCS                  6. Les variables et les equations
   2. Lire la MCS et verifier son equilibre  7. Le bouclage (ce qui est fixe)
   3. Standardiser : valeurs de reference    8. Les simulations
   4. Les elasticites (hors MCS)             9. Les controles
   5. Le calibrage                          10. De l avantage annuel au TRE

Unites : milliards de FCFA de 2022 (MCS, modele) ; millions de FCFA (etape 10).
Fichiers lus : mcs_togo.inc (la MCS), chocs_promat.inc (chocs et couts du programme).
$offText

$eolCom //
option limRow = 0, limCol = 0, solPrint = off, decimals = 4, cns = conopt4, solveLink = 5;

* ============================================================================
* ETAPE 1. LES COMPTES DE LA MCS
* ============================================================================
Sets
   ac    'les 35 comptes de la MCS'
         / aVIV, aRIZP, aRIZI, aMARP, aMARI, aREN, aELV, aIAA, aIND, aSER, aADM
           VIV, RIZ, LEG, REN, ELV, IAA, IND, SER, ADM
           LNQ, LQ, CAP, TER, TSP
           RUP, RUN, URP, URN
           GOV, TD, TX, TM, SI, ROW /
   j(ac) 'branches (activites)'
         / aVIV  'cultures vivrieres pluviales'
           aRIZP 'riz pluvial et de bas-fond traditionnel'
           aRIZI 'riz de bas-fond amenage et irrigue'
           aMARP 'maraichage traditionnel'
           aMARI 'maraichage irrigue de contre-saison'
           aREN  'cultures de rente'
           aELV  'elevage, peche et foret'
           aIAA  'industries agroalimentaires'
           aIND  'autres industries, mines, energie, construction'
           aSER  'services marchands'
           aADM  'services non marchands' /
   i(ac) 'produits'
         / VIV 'produits vivriers', RIZ 'riz', LEG 'legumes', REN 'produits de rente'
           ELV 'produits animaux, peche, bois', IAA 'produits agroalimentaires'
           IND 'autres produits industriels', SER 'services marchands', ADM 'services non marchands' /
   f(ac) 'facteurs de production'
         / LNQ 'travail non qualifie', LQ 'travail qualifie', CAP 'capital'
           TER 'terre pluviale', TSP 'terre specifique (bas-fonds, terres amenagees)' /
   h(ac) 'menages'
         / RUP 'ruraux pauvres', RUN 'ruraux non pauvres', URP 'urbains pauvres', URN 'urbains non pauvres' /
   mji(j,i) 'quel produit fabrique chaque branche'
         / aVIV.VIV, (aRIZP,aRIZI).RIZ, (aMARP,aMARI).LEG, aREN.REN, aELV.ELV,
           aIAA.IAA, aIND.IND, aSER.SER, aADM.ADM /
   agr(j)  'branches agricoles' / aVIV, aRIZP, aRIZI, aMARP, aMARI, aREN, aELV /
   fmob(f) 'facteurs mobiles entre branches (fixe a l etape 7)'
   fspe(f) 'facteurs specifiques a leur branche'
   iim(i)  'produits importes'
   iex(i)  'produits exportes' ;
Alias (ac,acp), (i,ip), (j,jp), (f,fp), (h,hp);

* ============================================================================
* ETAPE 2. LIRE LA MCS ET VERIFIER SON EQUILIBRE
* Convention : SAM(ligne, colonne). La ligne RECOIT, la colonne PAIE.
* ============================================================================
Parameter SAM(ac,acp) 'matrice de comptabilite sociale du Togo, 2022 (milliards de FCFA)' /
$include mcs_togo.inc
/ ;

Parameters
   totLig(ac)  'total de la ligne  = recettes du compte'
   totCol(ac)  'total de la colonne = depenses du compte'
   chkSAM(ac)  'ecart recettes - depenses (doit etre nul)' ;
totLig(ac) = sum(acp, SAM(ac,acp));
totCol(ac) = sum(acp, SAM(acp,ac));
chkSAM(ac) = totLig(ac) - totCol(ac);
abort$(smax(ac, abs(chkSAM(ac))) > 1e-6) 'MCS non equilibree', chkSAM;

* Le PIB lu de trois facons dans la MCS : les trois doivent coincider
Scalars
   PIBprod 'PIB, optique production : valeur ajoutee + impots sur les produits'
   PIBdep  'PIB, optique depense : C + G + I + X - M'
   PIBrev  'PIB, optique revenu : revenus des facteurs + impots sur les produits' ;
PIBprod = sum((f,j), SAM(f,j)) + sum(i, SAM('TX',i) + SAM('TM',i));
PIBdep  = sum((i,h), SAM(i,h)) + sum(i, SAM(i,'GOV') + SAM(i,'SI') + SAM(i,'ROW') - SAM('ROW',i));
PIBrev  = sum((h,f), SAM(h,f)) + SAM('GOV','TX') + SAM('GOV','TM');
display totLig, PIBprod, PIBdep, PIBrev;
abort$(abs(PIBprod - PIBdep) + abs(PIBprod - PIBrev) > 1e-6) 'les trois optiques du PIB different';

* ============================================================================
* ETAPE 3. STANDARDISER : DE LA MCS AUX VALEURS DE REFERENCE DU MODELE
* La MCS donne des VALEURS (prix x quantite). On choisit les unites de quantite
* pour que les prix de base valent 1 : chaque valeur devient alors un VOLUME.
* Le suffixe O ("origine") designe la valeur de reference d une variable.
* ============================================================================
Parameters
   XSO(j)   'production de la branche'
   VAO(j)   'valeur ajoutee'
   CIO(j)   'consommation intermediaire totale (volume)'
   PCIO(j)  'prix de la consommation intermediaire'
   FDO(f,j) 'demande de facteur'
   DIO(i,j) 'consommation intermediaire du produit i par la branche j (volume)'
   XSCO(i)  'production du produit local'
   EXO(i)   'exportations'
   DSO(i)   'ventes locales du produit local'
   IMO(i)   'importations (volume, droits compris dans l unite)'
   QO(i)    'offre du produit composite'
   PCO(i)   'prix a la consommation (1 + taxe)'
   PWMO(i)  'prix mondial des importations'
   CO(i,h)  'consommation des menages (volume)'
   CGO(i)   'consommation publique (volume)'
   INVO(i)  'investissement (volume)'
   YFO(f)   'revenu du facteur'
   LSO(f)   'offre du facteur'
   YHO(h)   'revenu du menage'
   CTHO(h)  'budget de consommation'
   SHO(h)   'epargne du menage'
   YGO      'recettes de l Etat'
   SGO      'epargne de l Etat'
   SFO      'epargne etrangere'
   ITO      'investissement total'
   TRGO(h)  'transferts publics'
   TRRO(h)  'transferts des migrants'
   TRGRO    'dons recus par l Etat'
   GDPO     'PIB aux prix du marche'
   tm(i)    'taux de droit de douane'
   tm0(i)   'taux de droit de douane de reference'
   tx(i)    'taux de taxe sur les produits'
   td(h)    'taux d impot direct'
   psh(h)   'propension a epargner le revenu disponible'
   lam(h,f) 'part du revenu du facteur f recue par le menage h'
   mu(i)    'part du produit i dans la depense d investissement'
   v(j)     'valeur ajoutee par unite produite'
   io(j)    'consommation intermediaire par unite produite'
   aij(i,j) 'part du produit i dans la consommation intermediaire de j' ;

* --- branches : la ligne de la branche donne sa production, sa colonne ses couts
XSO(j)    = sum(i, SAM(j,i));
VAO(j)    = sum(f, SAM(f,j));
FDO(f,j)  = SAM(f,j);                              // remuneration de base = 1, donc valeur = quantite
* --- produits : production locale, exportations, ventes locales, importations
iim(i)    = yes$SAM('ROW',i);
iex(i)    = yes$SAM(i,'ROW');
XSCO(i)   = sum(j, SAM(j,i));
EXO(i)    = SAM(i,'ROW');
DSO(i)    = XSCO(i) - EXO(i);
IMO(i)    = SAM('ROW',i) + SAM('TM',i);            // unite d importation = 1 FCFA droits compris
QO(i)     = DSO(i) + IMO(i);                       // offre composite hors taxe sur les produits
* --- taux de taxe : un impot divise par son assiette
tm(i)$iim(i)   = SAM('TM',i)/SAM('ROW',i);
tm0(i)         = tm(i);
PWMO(i)$iim(i) = 1/(1 + tm(i));                    // pour que le prix interieur PM = E*PWM*(1+tm) vaille 1
tx(i)     = SAM('TX',i)/QO(i);
PCO(i)    = 1 + tx(i);                             // seul prix de base different de 1
td(h)     = SAM('TD',h)/sum(ac, SAM(h,ac));
* --- volumes des demandes : valeur de la MCS divisee par le prix a la consommation
DIO(i,j)  = SAM(i,j)/PCO(i);
CO(i,h)   = SAM(i,h)/PCO(i);
CGO(i)    = SAM(i,'GOV')/PCO(i);
INVO(i)   = SAM(i,'SI')/PCO(i);
* --- coefficients techniques (technologie de Leontief)
CIO(j)    = sum(i, DIO(i,j));
PCIO(j)   = sum(i, SAM(i,j))/CIO(j);
v(j)      = VAO(j)/XSO(j);
io(j)     = CIO(j)/XSO(j);
aij(i,j)  = DIO(i,j)/CIO(j);
* --- revenus, transferts, epargne
YFO(f)    = sum(j, SAM(f,j));
LSO(f)    = YFO(f);
lam(h,f)  = SAM(h,f)/YFO(f);
TRGO(h)   = SAM(h,'GOV');
TRRO(h)   = SAM(h,'ROW');
TRGRO     = SAM('GOV','ROW');
YHO(h)    = sum(ac, SAM(h,ac));
SHO(h)    = SAM('SI',h);
CTHO(h)   = sum(i, SAM(i,h));
psh(h)    = SHO(h)/(SHO(h) + CTHO(h));
YGO       = sum(ac, SAM('GOV',ac));
SGO       = SAM('SI','GOV');
SFO       = SAM('SI','ROW');
ITO       = sum(i, SAM(i,'SI'));
mu(i)     = SAM(i,'SI')/ITO;
GDPO      = sum(i, PCO(i)*(sum(h, CO(i,h)) + CGO(i) + INVO(i)) + EXO(i) - PWMO(i)*IMO(i));

* controle : ressources = emplois de chaque produit
abort$(abs(sum(i, PCO(i)*QO(i) + EXO(i)) - sum(i, XSCO(i) + IMO(i) + SAM('TX',i))) > 1e-6) 'comptes de produits incoherents';
display XSO, VAO, v, io, tm, tx, td, psh, mu, lam, GDPO;

* ============================================================================
* ETAPE 4. LES ELASTICITES : LA SEULE INFORMATION QUI NE VIENT PAS DE LA MCS
* ============================================================================
Parameters
   sigVA(j) 'elasticite de substitution entre facteurs'
       / aVIV 0.5, aRIZP 0.4, aRIZI 0.3, aMARP 0.5, aMARI 0.3, aREN 0.5, aELV 0.6
         aIAA 0.8, aIND 0.8, aSER 0.9, aADM 0.6 /
   sigM(i)  'elasticite d Armington (importations - production locale)'
       / VIV 1.3, RIZ 2.6, LEG 1.85, REN 2.45, ELV 1.5, IAA 2.0, IND 1.2, SER 0.8 /   // agricoles : GTAP (Hertel et al., 2007)
   sigX(i)  'elasticite de transformation CET (exportations - ventes locales)'
       / VIV 1.5, LEG 1.5, REN 3.0, ELV 1.5, IAA 2.0, IND 2.0, SER 1.5 /
   frisch(h) 'parametre de Frisch'
       / RUP -5.0, RUN -3.5, URP -4.5, URN -2.5 / ;
* vivriers, riz, legumes : elasticites-depense estimees au Togo par milieu (Lanie, 2019)
Table eta(i,h) 'elasticites-revenu de la demande'
          RUP    RUN    URP    URN
   VIV    0.38   0.38   0.40   0.40
   RIZ    0.17   0.17   0.39   0.39
   LEG    0.34   0.34   0.57   0.57
   REN    0.80   0.80   0.80   0.80
   ELV    1.15   1.05   1.10   0.95
   IAA    1.05   1.00   1.00   0.90
   IND    1.20   1.15   1.15   1.10
   SER    1.30   1.25   1.25   1.15
   ADM    1.20   1.20   1.20   1.15 ;

* ============================================================================
* ETAPE 5. LE CALIBRAGE : CHOISIR LES PARAMETRES POUR QUE LE MODELE REPRODUISE LA MCS
* ============================================================================
Parameters
   dlt(f,j) 'CES de la valeur ajoutee : parametre de part du facteur'
   AA(j)    'CES de la valeur ajoutee : parametre d echelle (productivite)'
   AAb(j)   'parametre d echelle de reference'
   rhoM(i)  'Armington : exposant'
   bm(i)    'Armington : parametre de part des importations'
   BMM(i)   'Armington : parametre d echelle'
   rhoX(i)  'CET : exposant'
   bx(i)    'CET : parametre de part des exportations'
   BXX(i)   'CET : parametre d echelle'
   bet(i,h) 'LES : part marginale du budget'
   gam(i,h) 'LES : consommation minimale (volume)'
   tsm(j)   'multiplicateur de la terre specifique (choc d amenagement)'
   dsvS     'service de la dette verse au reste du monde' / 0 /
   fChoS    'indicateur : bouclage avec sous-emploi' / 0 / ;
tsm(j) = 1;

* --- valeur ajoutee CES : avec des remunerations de base egales a 1,
*     la demande de facteur FD = VA*(dlt*PVA/WF)**sig * AA**(sig-1) doit rendre FDO
dlt(f,j)$FDO(f,j) = FDO(f,j)**(1/sigVA(j))/sum(fp$FDO(fp,j), FDO(fp,j)**(1/sigVA(j)));
AA(j)  = VAO(j)/sum(f$FDO(f,j), dlt(f,j)*FDO(f,j)**((sigVA(j) - 1)/sigVA(j)))**(sigVA(j)/(sigVA(j) - 1));
AAb(j) = AA(j);
* --- Armington : le rapport IM/DS observe fixe le parametre de part
rhoM(i)$iim(i) = 1/sigM(i) - 1;
bm(i)$iim(i)   = (IMO(i)/DSO(i))**(1/sigM(i))/(1 + (IMO(i)/DSO(i))**(1/sigM(i)));
BMM(i)$iim(i)  = QO(i)/(bm(i)*IMO(i)**(-rhoM(i)) + (1 - bm(i))*DSO(i)**(-rhoM(i)))**(-1/rhoM(i));
* --- CET : le rapport EX/DS observe fixe le parametre de part
rhoX(i)$iex(i) = (sigX(i) + 1)/sigX(i);
bx(i)$iex(i)   = 1/(1 + (EXO(i)/DSO(i))**(1/sigX(i)));
BXX(i)$iex(i)  = XSCO(i)/(bx(i)*EXO(i)**rhoX(i) + (1 - bx(i))*DSO(i)**rhoX(i))**(1/rhoX(i));
* --- systeme lineaire de depenses (LES) : elasticites-revenu et parametre de Frisch
bet(i,h)$CO(i,h) = eta(i,h)*PCO(i)*CO(i,h)/sum(ip, eta(ip,h)*PCO(ip)*CO(ip,h));
gam(i,h)$CO(i,h) = CO(i,h) + bet(i,h)*CTHO(h)/(PCO(i)*frisch(h));
display dlt, AA, bm, BMM, bx, BXX, bet, gam;

* ============================================================================
* ETAPE 6. LES VARIABLES ET LES EQUATIONS DU MODELE
* ============================================================================
Positive Variables
   XS(j)    'production de la branche'
   VA(j)    'valeur ajoutee'
   CI(j)    'consommation intermediaire totale'
   DI(i,j)  'consommation intermediaire du produit i'
   FD(f,j)  'demande de facteur'
   LS(f)    'offre de facteur mobile'
   XSC(i)   'offre du produit local'
   EX(i)    'exportations'
   DS(i)    'ventes locales du produit local'
   IM(i)    'importations'
   Q(i)     'offre du produit composite'
   C(i,h)   'consommation des menages'
   INV(i)   'demande d investissement'
   PP(j)    'prix a la production de la branche'
   PVA(j)   'prix de la valeur ajoutee'
   PCI(j)   'prix de la consommation intermediaire'
   WF(f,j)  'remuneration du facteur dans la branche'
   W(f)     'remuneration du facteur mobile'
   P(i)     'prix du produit local'
   PL(i)    'prix des ventes locales'
   PE(i)    'prix des exportations en monnaie locale'
   PM(i)    'prix des importations en monnaie locale'
   PQ(i)    'prix du produit composite hors taxe'
   PC(i)    'prix a la consommation'
   PIXCON   'indice des prix a la consommation'
   YF(f)    'revenu des facteurs'
   YH(h)    'revenu des menages'
   CTH(h)   'budget de consommation des menages'
   YG       'recettes de l Etat'
   IT       'investissement total'
   E        'taux de change nominal (numeraire)' ;
Variables
   SH(h)    'epargne des menages'
   SG       'epargne de l Etat'
   SF       'epargne etrangere en devises'
   LEON     'excedent de la loi de Walras (doit etre nul)' ;
Parameters
   CG(i)    'consommation publique en volume (fixe)'
   TRG(h)   'transferts publics reels (fixes)'
   TRR(h)   'transferts des migrants en devises (fixes)'
   TRGR     'dons recus par l Etat en devises (fixes)'
   PWM(i)   'prix mondial des importations (fixe : petit pays)'
   PWE(i)   'prix mondial des exportations (fixe : petit pays)' ;

Equations
*  bloc 1 : production
   eVA(j)     'valeur ajoutee proportionnelle a la production (Leontief)'
   eCI(j)     'consommation intermediaire proportionnelle a la production'
   eDI(i,j)   'composition fixe de la consommation intermediaire'
   eFD(f,j)   'demande de facteur (CES, minimisation du cout)'
   ePVA(j)    'la valeur ajoutee paie exactement les facteurs'
   ePCI(j)    'prix de la consommation intermediaire'
   ePP(j)     'profit nul : la recette couvre VA + CI'
   ePPP(j)    'le prix de la branche est celui de son produit'
   eXSC(i)    'offre du produit = somme des branches qui le fabriquent'
*  bloc 2 : marches des facteurs
   eWF(f,j)   'facteur mobile : meme remuneration dans toutes les branches'
   eFmkt(f)   'equilibre du marche du facteur mobile'
   eWR        'variante sous-emploi : salaire reel non qualifie fixe'
*  bloc 3 : commerce exterieur
   eCET(i)    'transformation entre exportations et ventes locales (CET)'
   eCETn(i)   'produit non exporte'
   eEXS(i)    'offre d exportations'
   eP(i)      'prix moyen recu par le producteur'
   ePE(i)     'prix des exportations'
   eARM(i)    'produit composite d Armington (CES)'
   eARMn(i)   'produit non importe'
   eIMD(i)    'demande d importations'
   ePQ(i)     'prix du produit composite'
   ePM(i)     'prix des importations, droit de douane compris'
   ePC(i)     'prix a la consommation, taxe comprise'
*  bloc 4 : revenus, demande, epargne
   eYF(f)     'revenu des facteurs'
   eYH(h)     'revenu des menages'
   eCTH(h)    'budget de consommation'
   eSH(h)     'epargne des menages'
   eLES(i,h)  'demande des menages (systeme lineaire de depenses)'
   eYG        'recettes de l Etat'
   eSG        'epargne de l Etat'
   eIT        'investissement total = epargne totale'
   eINV(i)    'demande d investissement par produit'
*  bloc 5 : equilibres
   eQ(i)      'equilibre du marche de chaque produit'
   eBOP       'balance des paiements (avec la variable de controle LEON)'
   ePIX       'indice des prix a la consommation' ;

* --- bloc 1 : production
eVA(j)..                VA(j) =e= v(j)*XS(j);
eCI(j)..                CI(j) =e= io(j)*XS(j);
eDI(i,j)$aij(i,j)..     DI(i,j) =e= aij(i,j)*CI(j);
eFD(f,j)$FDO(f,j)..     FD(f,j) =e= VA(j)*(dlt(f,j)*PVA(j)/WF(f,j))**sigVA(j) * AA(j)**(sigVA(j) - 1);
ePVA(j)..               PVA(j)*VA(j) =e= sum(f$FDO(f,j), WF(f,j)*FD(f,j));
ePCI(j)..               PCI(j)*CI(j) =e= sum(i$aij(i,j), PC(i)*DI(i,j));
ePP(j)..                PP(j)*XS(j) =e= PVA(j)*VA(j) + PCI(j)*CI(j);
ePPP(j)..               PP(j) =e= sum(i$mji(j,i), P(i));
eXSC(i)..               XSC(i) =e= sum(j$mji(j,i), XS(j));
* --- bloc 2 : marches des facteurs
eWF(f,j)$(fmob(f) and FDO(f,j))..  WF(f,j) =e= W(f);
eFmkt(f)$fmob(f)..      sum(j$FDO(f,j), FD(f,j)) =e= LS(f);
eWR$fChoS..             W('LNQ') =e= PIXCON;
* --- bloc 3 : commerce exterieur
eCET(i)$iex(i)..         XSC(i) =e= BXX(i)*(bx(i)*EX(i)**rhoX(i) + (1 - bx(i))*DS(i)**rhoX(i))**(1/rhoX(i));
eEXS(i)$iex(i)..         EX(i) =e= DS(i)*((1 - bx(i))/bx(i)*PE(i)/PL(i))**sigX(i);
eCETn(i)$(not iex(i))..  XSC(i) =e= DS(i);
eP(i)..                  P(i)*XSC(i) =e= PL(i)*DS(i) + (PE(i)*EX(i))$iex(i);
ePE(i)$iex(i)..          PE(i) =e= E*PWE(i);
eARM(i)$iim(i)..         Q(i) =e= BMM(i)*(bm(i)*IM(i)**(-rhoM(i)) + (1 - bm(i))*DS(i)**(-rhoM(i)))**(-1/rhoM(i));
eIMD(i)$iim(i)..         IM(i) =e= DS(i)*(bm(i)/(1 - bm(i))*PL(i)/PM(i))**sigM(i);
eARMn(i)$(not iim(i))..  Q(i) =e= DS(i);
ePQ(i)..                 PQ(i)*Q(i) =e= PL(i)*DS(i) + (PM(i)*IM(i))$iim(i);
ePM(i)$iim(i)..          PM(i) =e= E*PWM(i)*(1 + tm(i));
ePC(i)..                 PC(i) =e= (1 + tx(i))*PQ(i);
* --- bloc 4 : revenus, demande, epargne
eYF(f)..                YF(f) =e= sum(j$FDO(f,j), WF(f,j)*FD(f,j));
eYH(h)..                YH(h) =e= sum(f, lam(h,f)*YF(f)) + PIXCON*TRG(h) + E*TRR(h);
eCTH(h)..               CTH(h) =e= (1 - psh(h))*(1 - td(h))*YH(h);
eSH(h)..                SH(h) =e= psh(h)*(1 - td(h))*YH(h);
eLES(i,h)$CO(i,h)..     PC(i)*C(i,h) =e= PC(i)*gam(i,h) + bet(i,h)*(CTH(h) - sum(ip$CO(ip,h), PC(ip)*gam(ip,h)));
eYG..                   YG =e= sum(h, td(h)*YH(h)) + sum(i, tx(i)*PQ(i)*Q(i))
                               + sum(i$iim(i), tm(i)*E*PWM(i)*IM(i)) + E*TRGR;
eSG..                   SG =e= YG - sum(i, PC(i)*CG(i)) - PIXCON*sum(h, TRG(h)) - E*dsvS;
eIT..                   IT =e= sum(h, SH(h)) + SG + E*SF;
eINV(i)$INVO(i)..       PC(i)*INV(i) =e= mu(i)*IT;
* --- bloc 5 : equilibres
eQ(i)..                 Q(i) =e= sum(h$CO(i,h), C(i,h)) + CG(i) + INV(i)$INVO(i) + sum(j$aij(i,j), DI(i,j));
eBOP..                  sum(i$iim(i), PWM(i)*IM(i)) + dsvS =e= sum(i$iex(i), PWE(i)*EX(i)) + sum(h, TRR(h)) + TRGR + SF + LEON;
ePIX..                  PIXCON =e= sum((i,h), PC(i)*CO(i,h))/sum((i,h), PCO(i)*CO(i,h));

Model megc 'MEGC didactique du Togo' / all / ;
megc.holdFixed = 1;  megc.tolInfRep = 1e-7;

* ============================================================================
* ETAPE 8 (declarations). LES SIMULATIONS
* ============================================================================
Sets
   sim 'simulations'
       / REF   'reference : aucun choc, le modele doit rendre la MCS'
         HOM   'test d homogeneite : numeraire multiplie par 2'
         EX1   'exercice 1 : suppression du droit de douane sur le riz'
         EX2   'exercice 2 : prix mondial des produits de rente + 20 %'
         EX3   'exercice 3 : productivite des cultures vivrieres + 5 %'
         P1    'programme, phase 1 : 6 000 ha de bas-fonds + 1 200 ha irrigues'
         BF    'programme, budget de la phase 1 entierement en bas-fonds'
         P1CHO 'phase 1 avec sous-emploi du travail non qualifie' /
   sc  'scenarios d amenagement du modele sectoriel' / P1, BF, IR, CN /
   simsc(sim,sc) 'scenario d amenagement de chaque simulation' / (P1,P1CHO).P1, BF.BF /
   y   'annees de l analyse couts-avantages' / y1*y20 /
   itr 'iterations de la dichotomie du TRE'  / it1*it60 / ;
Parameters
   qam(sc,j)  'production des terres specifiques a technologie constante, reference = 1'
   effP(sc,y) 'part de l avantage de croisiere atteinte dans l annee'
   cstP(sc,y) 'couts du programme (millions de FCFA)'
   GPE(sc)    'avantage annuel du modele sectoriel (millions de FCFA)'
   invP(sc)   'investissement total (millions de FCFA)'
   dviv(sc)   'gain net des cultures vivrieres (millions de FCFA)' ;
$include chocs_promat.inc

* Resultats conserves : le niveau de chaque variable dans chaque simulation
Parameters
   nXS(sim,j), nVA(sim,j), nPP(sim,j), nPVA(sim,j), nFD(sim,f,j), nWF(sim,f,j), nW(sim,f), nLS(sim,f)
   nXSC(sim,i), nEX(sim,i), nDS(sim,i), nIM(sim,i), nQ(sim,i), nP(sim,i), nPL(sim,i), nPE(sim,i), nPM(sim,i), nPQ(sim,i), nPC(sim,i)
   nC(sim,i,h), nINV(sim,i), nDI(sim,i,j), nYF(sim,f), nYH(sim,h), nCTH(sim,h), nSH(sim,h)
   nScal(sim,*)   'grandeurs scalaires : YG, SG, IT, PIXCON, E, LEON, statut'
   nEV(sim,h)     'variation equivalente (milliards de FCFA)'
   nMac(sim,*)    'indicateurs macroeconomiques (ecarts a la reference)'
   absS, gdpS ;

* ============================================================================
* ETAPES 7 ET 8. BOUCLAGE, CHOCS ET RESOLUTION
* ============================================================================
CG(i) = CGO(i);  TRG(h) = TRGO(h);  TRR(h) = TRRO(h);  TRGR = TRGRO;

loop(sim,
*  --- 8a. remise a zero des chocs
   tm(i) = tm0(i);  PWM(i) = PWMO(i);  PWE(i) = 1;  AA(j) = AAb(j);  tsm(j) = 1;  dsvS = 0;  fChoS = 0;

*  --- 8b. le choc de la simulation
   if(sameas(sim,'EX1'), tm('RIZ') = 0; );
   if(sameas(sim,'EX2'), PWE('REN') = 1.20; );
   if(sameas(sim,'EX3'), AA('aVIV') = 1.05*AAb('aVIV'); );
   loop(sc$simsc(sim,sc),
*     terres amenagees : la quantite de terre specifique est multipliee
      tsm(j)$qam(sc,j) = qam(sc,j);
*     mais irrigue de saison des pluies : gain de productivite de la branche vivriere
      AA('aVIV') = AAb('aVIV')*(1 + dviv(sc)/(1000*VAO('aVIV')));
   );
   if(sameas(sim,'P1CHO'), fChoS = 1; );

*  --- 7a. quels facteurs sont mobiles ? travail et terre pluviale ; capital et terre specifique fixes par branche
   fmob(f) = yes$(sameas(f,'LNQ') or sameas(f,'LQ') or sameas(f,'TER'));
   fspe(f) = not fmob(f);

*  --- point de depart du solveur = la situation de reference
   XS.l(j) = XSO(j);  VA.l(j) = VAO(j);  CI.l(j) = CIO(j);  DI.l(i,j) = DIO(i,j);
   XSC.l(i) = XSCO(i);  EX.l(i) = EXO(i);  DS.l(i) = DSO(i);  IM.l(i) = IMO(i);  Q.l(i) = QO(i);
   C.l(i,h) = CO(i,h);  INV.l(i) = INVO(i);
   PP.l(j) = 1;  PVA.l(j) = 1;  PCI.l(j) = PCIO(j);  WF.l(f,j)$FDO(f,j) = 1;  W.l(f) = 1;
   P.l(i) = 1;  PL.l(i) = 1;  PE.l(i) = 1;  PM.l(i) = 1;  PQ.l(i) = 1;  PC.l(i) = PCO(i);  PIXCON.l = 1;
   YF.l(f) = YFO(f);  YH.l(h) = YHO(h);  CTH.l(h) = CTHO(h);  SH.l(h) = SHO(h);
   YG.l = YGO;  SG.l = SGO;  IT.l = ITO;  LEON.l = 0;

*  --- bornes : eviter les divisions par zero et les puissances de zero
   XS.lo(j) = 1e-6;  VA.lo(j) = 1e-6;  CI.lo(j) = 1e-6;  PP.lo(j) = 1e-4;  PVA.lo(j) = 1e-4;  PCI.lo(j) = 1e-4;
   XSC.lo(i) = 1e-6;  DS.lo(i) = 1e-6;  Q.lo(i) = 1e-6;  EX.lo(i)$iex(i) = 1e-6;  IM.lo(i)$iim(i) = 1e-6;
   P.lo(i) = 1e-4;  PL.lo(i) = 1e-4;  PQ.lo(i) = 1e-4;  PC.lo(i) = 1e-4;  PE.lo(i)$iex(i) = 1e-4;  PM.lo(i)$iim(i) = 1e-4;
   WF.lo(f,j)$FDO(f,j) = 1e-4;  PIXCON.lo = 1e-4;
*  --- cellules vides de la MCS : la variable correspondante est fixee a zero
   EX.fx(i)$(not iex(i)) = 0;  IM.fx(i)$(not iim(i)) = 0;  PE.fx(i)$(not iex(i)) = 1;  PM.fx(i)$(not iim(i)) = 1;
   INV.fx(i)$(not INVO(i)) = 0;  C.fx(i,h)$(not CO(i,h)) = 0;  DI.fx(i,j)$(not aij(i,j)) = 0;
   FD.fx(f,j)$(not FDO(f,j)) = 0;  WF.fx(f,j)$(not FDO(f,j)) = 1;

*  --- 7b. LE BOUCLAGE : ce que l on fixe pour que le systeme soit carre
*     facteurs specifiques : quantite fixee dans chaque branche (la terre specifique recoit le choc)
   FD.lo(f,j)$FDO(f,j) = 1e-6;  FD.up(f,j)$FDO(f,j) = +inf;  FD.l(f,j) = FDO(f,j);
   FD.fx(f,j)$(fspe(f) and FDO(f,j)) = FDO(f,j)*(tsm(j)$sameas(f,'TSP') + 1$(not sameas(f,'TSP')));
   W.lo(f) = 1e-4;  W.up(f) = +inf;  W.fx(f)$fspe(f) = 1;
*     facteurs mobiles : offre fixe (plein emploi), sauf variante avec sous-emploi
   LS.fx(f) = LSO(f);
   if(fChoS, LS.lo('LNQ') = 0.5*LSO('LNQ');  LS.up('LNQ') = 2*LSO('LNQ'); );
*     numeraire : le taux de change nominal ; epargne etrangere fixe en devises
   E.fx = 1;  SF.fx = SFO;
   SG.lo = -inf;  SG.up = +inf;

   if(sameas(sim,'HOM'),
      E.fx = 1.4;  solve megc using cns;        // on approche par etapes
      E.fx = 2;
   );
   solve megc using cns;

*  --- conservation des niveaux
   nXS(sim,j) = XS.l(j);  nVA(sim,j) = VA.l(j);  nPP(sim,j) = PP.l(j);  nPVA(sim,j) = PVA.l(j);
   nFD(sim,f,j) = FD.l(f,j);  nWF(sim,f,j)$FDO(f,j) = WF.l(f,j);  nW(sim,f) = W.l(f);  nLS(sim,f) = LS.l(f);
   nXSC(sim,i) = XSC.l(i);  nEX(sim,i) = EX.l(i);  nDS(sim,i) = DS.l(i);  nIM(sim,i) = IM.l(i);  nQ(sim,i) = Q.l(i);
   nP(sim,i) = P.l(i);  nPL(sim,i) = PL.l(i);  nPE(sim,i)$iex(i) = PE.l(i);  nPM(sim,i)$iim(i) = PM.l(i);  nPQ(sim,i) = PQ.l(i);  nPC(sim,i) = PC.l(i);
   nC(sim,i,h) = C.l(i,h);  nINV(sim,i) = INV.l(i);  nDI(sim,i,j) = DI.l(i,j);
   nYF(sim,f) = YF.l(f);  nYH(sim,h) = YH.l(h);  nCTH(sim,h) = CTH.l(h);  nSH(sim,h) = SH.l(h);
   nScal(sim,'YG') = YG.l;  nScal(sim,'SG') = SG.l;  nScal(sim,'IT') = IT.l;  nScal(sim,'PIXCON') = PIXCON.l;
   nScal(sim,'E') = E.l;  nScal(sim,'LEON') = LEON.l;  nScal(sim,'STATUT') = megc.modelStat;  nScal(sim,'INFAISABILITE') = megc.sumInfes;
   nScal(sim,'EQUATIONS') = megc.numEqu;  nScal(sim,'VARIABLES') = megc.numVar;
   nScal(sim,'DROITS') = sum(i$iim(i), tm(i)*E.l*PWM(i)*IM.l(i));
   nScal(sim,'TAXES') = sum(i, tx(i)*PQ.l(i)*Q.l(i));
   nScal(sim,'IMPOTS') = sum(h, td(h)*YH.l(h));

*  --- mesures en volume (aux prix de reference) et bien-etre
   absS = sum(i, PCO(i)*(sum(h, C.l(i,h)) + CG(i) + INV.l(i)));
   gdpS = absS + sum(i, EX.l(i) - PWMO(i)*IM.l(i));
   nMac(sim,'ABS')  = absS - sum(i, PCO(i)*(sum(h, CO(i,h)) + CGO(i) + INVO(i)));
   nMac(sim,'PIB')  = gdpS - GDPO;
   nEV(sim,h) = (CTH.l(h) - sum(i$CO(i,h), PC.l(i)*gam(i,h)))*prod(i$CO(i,h), (PCO(i)/PC.l(i))**bet(i,h))
                - (CTHO(h) - sum(i$CO(i,h), PCO(i)*gam(i,h)));
   nMac(sim,'VE')   = sum(h, nEV(sim,h));
   nMac(sim,'CONS') = sum((i,h), PCO(i)*(C.l(i,h) - CO(i,h)));
   nMac(sim,'INVR') = sum(i, PCO(i)*(INV.l(i) - INVO(i)));
   nMac(sim,'EXPR') = sum(i, EX.l(i) - EXO(i));
   nMac(sim,'IMPR') = sum(i, PWMO(i)*(IM.l(i) - IMO(i)));
   nMac(sim,'IPC')  = 100*(PIXCON.l - 1);
   nMac(sim,'WLNQ') = 100*(W.l('LNQ')/PIXCON.l - 1);
   nMac(sim,'WLQ')  = 100*(W.l('LQ')/PIXCON.l - 1);
   nMac(sim,'RTER') = 100*(W.l('TER')/PIXCON.l - 1);
   nMac(sim,'EMP')  = 100*(LS.l('LNQ')/LSO('LNQ') - 1);
   nMac(sim,'SGOV') = SG.l - SGO;
   nMac(sim,'PIBAG') = sum(agr, VA.l(agr) - VAO(agr));
);

* ============================================================================
* ETAPE 9. LES CONTROLES
* ============================================================================
Scalars
   ctlRef  'reference : ecart maximal entre la solution et la MCS'
   ctlWal  'loi de Walras : excedent maximal'
   ctlHomQ 'homogeneite : ecart maximal des quantites'
   ctlHomP 'homogeneite : ecart maximal des prix (apres division par 2)'
   ctlStat 'nombre de simulations resolues' ;
ctlRef  = smax(j, abs(nXS('REF',j) - XSO(j))) + smax((i,h), abs(nC('REF',i,h) - CO(i,h))) + smax(i, abs(nPC('REF',i) - PCO(i)))
          + smax(i, abs(nIM('REF',i) - IMO(i))) + smax(h, abs(nYH('REF',h) - YHO(h))) + abs(nScal('REF','SG') - SGO);
ctlWal  = smax(sim, abs(nScal(sim,'LEON')));
ctlHomQ = smax(j, abs(nXS('HOM',j)/XSO(j) - 1)) + smax((i,h)$CO(i,h), abs(nC('HOM',i,h)/CO(i,h) - 1));
ctlHomP = abs(nScal('HOM','PIXCON')/2 - 1) + smax(i, abs(nPC('HOM',i)/PCO(i)/2 - 1)) + abs(nW('HOM','LNQ')/2 - 1);
ctlStat = sum(sim$(nScal(sim,'STATUT') = 15 or nScal(sim,'STATUT') = 16), 1);
display ctlRef, ctlWal, ctlHomQ, ctlHomP, ctlStat;
abort$(ctlRef > 1e-6)            'le modele ne reproduit pas la MCS';
abort$(ctlWal > 1e-6)            'la loi de Walras n est pas verifiee';
abort$(ctlHomQ + ctlHomP > 1e-6) 'le modele n est pas homogene';
abort$(ctlStat < card(sim))      'certaines resolutions ont echoue';

* ============================================================================
* ETAPE 10. DE L AVANTAGE ANNUEL AU TAUX DE RENTABILITE ECONOMIQUE
* ============================================================================
Scalar tau 'taux d actualisation' / 0.06 / ;
Set sb(sim) 'simulations soumises a l analyse couts-avantages' / P1, BF, P1CHO / ;
Parameters
   GB(sim)    'avantage annuel de croisiere = absorption reelle (millions de FCFA)'
   CF(sim,y)  'flux net de l annee (millions de FCFA)'
   NPV(sim)   'valeur actuelle nette a 6 % (millions de FCFA)'
   TRE(sim)   'taux de rentabilite economique (%)'
   lo, hi, mid, fmid ;
GB(sb)   = 1000*nMac(sb,'ABS');
CF(sb,y) = sum(sc$simsc(sb,sc), GB(sb)*effP(sc,y) - cstP(sc,y));
NPV(sb)  = sum(y, CF(sb,y)/power(1 + tau, ord(y)));
loop(sb,
   lo = -0.90;  hi = 1.00;
   loop(itr,
      mid  = (lo + hi)/2;
      fmid = sum(y, CF(sb,y)/power(1 + mid, ord(y)));
      if(fmid > 0, lo = mid; else hi = mid; );
   );
   TRE(sb) = 100*mid;
);

option nMac:3:1:1, nEV:3:1:1, CF:0:1:1;
display nMac, nEV, GB, NPV, TRE;

execute_unload 'megc_didactique.gdx';
