&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : lexique (occurrences par note et par ligne, familles de mots).
&&
&& La note lexique du projet (◈) range les mots par famille :
&&   # Lexique
&&   ## Habitat
&&   maison, logement, appartement
&&   ## Nature
&&   - arbre
&&   - forêt
&& Tout mot compté qui n'appartient à aucune famille est rattaché à la famille « isolé ».
&& Les mots sont découpés par le paquet document (élisions retirées : « l'été » -> « été »).
&&
&& Lexique : {mots = {[mot] = {total, parnote = {[id] = n}}}, familles = {{nom, mots}…},
&&            motfamilles = {[mot] = {familles…}}}

fonction FAMILLE_ISOLEE()
retourner "isolé"

fonction MOTS_VIDES()
  globale cache_mots_vides
  si cache_mots_vides = nul
    cache_mots_vides = {}
    locale liste = "les des une est sont pas par pour sur dans avec que qui quoi dont aux ces ses son leur leurs nous vous " + ;
      "ils elles elle lui mais donc car ainsi comme plus moins très tout tous toute toutes cette cet être avoir fait faire " + ;
      "été sans sous entre vers chez aussi bien encore déjà ici où quand alors puis même autre autres peu peut doit ont " + ;
      "était sera ceux celle celui chaque selon après avant lors notre votre nos vos mes tes uns non oui via afin dès " + ;
      "depuis pendant contre parce cela ceci rien the and for are but not you all any can her was one our out has have " + ;
      "this that with from they will would there their what about which when your into than then them these those been " + ;
      "were its also only such some http https www true false color size bold italic align center left right justify " + ;
      "font border frame before after indent line prefix upper underline strike pagebreak newpage couleur taille gras " + ;
      "italique fond police alignement centre droite gauche cadre bordure retrait interligne prefixe saut"
    pour chaque m dans decouper(liste, " ")
      cache_mots_vides[m] = vrai
    suivant
  finsi
retourner cache_mots_vides

&& Retire les instructions { … }, les adresses des liens et les URL.
fonction NETTOYER_LIGNE(l)
  locale s = l
  locale d = TROUVER(s, "{", 1)
  tantque d > 0
    locale f = TROUVER(s, "}", d + 1)
    si f = 0
      sortir
    finsi
    s = gauche(s, d - 1) + " " + souschaine(s, f + 1)
    d = TROUVER(s, "{", d)
  fintantque
  d = TROUVER(s, "](", 1)
  tantque d > 0
    locale f = TROUVER(s, ")", d + 2)
    si f = 0
      sortir
    finsi
    s = gauche(s, d) + " " + souschaine(s, f + 1)
    d = TROUVER(s, "](", d + 1)
  fintantque
  pour chaque pref dans {"https://", "http://"}
    d = TROUVER(s, pref, 1)
    tantque d > 0
      locale f = d
      tantque f <= #s et souschaine(s, f, 1) <> " " et souschaine(s, f, 1) <> ")" et souschaine(s, f, 1) <> ">"
        f += 1
      fintantque
      s = gauche(s, d - 1) + " " + souschaine(s, f)
      d = TROUVER(s, pref, d + 1)
    fintantque
  suivant
retourner s

&& Mots d'une ligne comptés par le lexique (3 lettres au moins, hors mots vides).
fonction MOTS_LIGNE(l)
  locale r = {}
  locale vides = MOTS_VIDES()
  pour chaque m dans document.mots(NETTOYER_LIGNE(l), vrai)
    si #m >= 3 et vides[m] = nul et AVEC_LETTRE(m)
      inserer(r, m)
    finsi
  suivant
retourner r

fonction AVEC_LETTRE(m)
  pour i = 1 a min(#m, 3)
    si ESTLETTRE(souschaine(m, i, 1))
      retourner vrai
    finsi
  suivant
retourner faux

&& Occurrences des mots d'un texte (hors blocs de code) : {[mot] = n}.
fonction COMPTER_MOTS(txt)
  locale r = {}
  locale encode = faux
  pour chaque l dans LIGNES(txt)
    locale t = rogner(l)
    si commencepar(t, "```") ou commencepar(t, "~~~")
      encode = non encode
      boucler
    finsi
    si encode
      boucler
    finsi
    pour chaque m dans MOTS_LIGNE(l)
      r[m] = sisinon(r[m] = nul, 1, r[m] + 1)
    suivant
  suivant
retourner r

&& Familles de la note lexique : {{nom, mots}…}.
fonction LIRE_FAMILLES(txt)
  locale fams = {}
  locale cour = nul
  pour chaque l dans LIGNES(txt)
    locale t = rogner(l)
    si commencepar(t, "## ")
      locale nom = rogner(decouper(rogner(remplacertexte(t, "#", "")), "{")[1])
      cour = nul
      pour chaque f dans fams
        si f.nom = nom
          cour = f
        finsi
      suivant
      si cour = nul et nom <> ""
        cour = {nom = nom, mots = {}}
        inserer(fams, cour)
      finsi
      boucler
    finsi
    si cour = nul ou t = "" ou commencepar(t, "#")
      boucler
    finsi
    locale corps = t
    si #corps > 1 et position(gauche(corps, 1), "-*+") > 0 et souschaine(corps, 2, 1) = " "
      corps = souschaine(corps, 3)
    finsi
    corps = remplacertexte(remplacertexte(corps, ";", ","), "|", ",")
    pour chaque part dans decouper(corps, ",")
      locale m = minuscule(rogner(remplacertexte(remplacertexte(remplacertexte(remplacertexte(part, "*", ""), "_", ""), "`", ""), ".", "")))
      si m <> "" et INDICE(cour.mots, m) = 0
        inserer(cour.mots, m)
      finsi
    suivant
  suivant
retourner fams

fonction CONSTRUIRE_LEXIQUE(p)
  locale lx = {mots = {}, familles = {}, motfamilles = {}}
  pour chaque id dans PREORDRE(p)
    si id = p.lexique
      boucler
    finsi
    pour chaque m, c dans COMPTER_MOTS(p.notes[id].texte)
      locale ws = lx.mots[m]
      si ws = nul
        ws = {total = 0, parnote = {}}
        lx.mots[m] = ws
      finsi
      ws.total += c
      ws.parnote[id] = c
    suivant
  suivant
  si p.lexique <> "" et p.notes[p.lexique] <> nul
    lx.familles = LIRE_FAMILLES(p.notes[p.lexique].texte)
  finsi
  pour chaque f dans lx.familles
    pour chaque m dans f.mots
      si lx.motfamilles[m] = nul
        lx.motfamilles[m] = {}
      finsi
      inserer(lx.motfamilles[m], f.nom)
    suivant
  suivant
  locale isoles = {}
  pour chaque m, ws dans lx.mots
    si lx.motfamilles[m] = nul
      inserer(isoles, m)
    finsi
  suivant
  trier(isoles, @AVANT_MOT)
  inserer(lx.familles, {nom = FAMILLE_ISOLEE(), mots = isoles})
retourner lx

fonction AVANT_MOT(x, y)
retourner PLIER(x) < PLIER(y)

fonction AVANT_PAR_NOMBRE(x, y)
  si x.total <> y.total
    retourner x.total > y.total
  finsi
retourner x.cle < y.cle

fonction AVANT_PAR_CLE(x, y)
retourner x.cle < y.cle

&& {mot, total, cle} filtrés, triés par nombre décroissant (ou alphabétiquement).
fonction MOTS_TRIES(lx, filtre, parnombre)
  locale f = PLIER(rogner(sisinon(filtre = nul, "", filtre)))
  locale r = {}
  pour chaque m, ws dans lx.mots
    locale cle = PLIER(m)
    si f = "" ou f $ cle
      inserer(r, {mot = m, total = ws.total, cle = cle})
    finsi
  suivant
  trier(r, sisinon(parnombre, @AVANT_PAR_NOMBRE, @AVANT_PAR_CLE))
retourner r

fonction TOTAL_FAMILLE(lx, f)
  locale n = 0
  pour chaque m dans f.mots
    si lx.mots[m] <> nul
      n += lx.mots[m].total
    finsi
  suivant
retourner n

&& {nom, nbmots, occurrences} de chaque famille.
fonction STATS_FAMILLES(lx)
  locale r = {}
  pour chaque f dans lx.familles
    inserer(r, {nom = f.nom, nbmots = #f.mots, occurrences = TOTAL_FAMILLE(lx, f), mots = f.mots})
  suivant
retourner r

fonction AVANT_NB(x, y)
retourner x.nb > y.nb

&& {id, nb} des notes qui emploient l'un des mots, les plus fréquentes d'abord.
fonction NOTES_POUR(lx, mots)
  locale acc = {}
  locale ordre = {}
  pour chaque m dans mots
    si lx.mots[m] <> nul
      pour chaque id, c dans lx.mots[m].parnote
        si acc[id] = nul
          acc[id] = 0
          inserer(ordre, id)
        finsi
        acc[id] += c
      suivant
    finsi
  suivant
  locale r = {}
  pour chaque id dans ordre
    inserer(r, {id = id, nb = acc[id]})
  suivant
  trier(r, @AVANT_NB)
retourner r

&& {ligne, nb, texte} des lignes d'une note qui contiennent l'un des mots.
fonction LIGNES_POUR(p, id, mots)
  locale voulus = {}
  pour chaque m dans mots
    voulus[m] = vrai
  suivant
  locale r = {}
  locale lgs = LIGNES(p.notes[id].texte)
  pour i = 1 a #lgs
    locale nb = 0
    pour chaque m dans MOTS_LIGNE(lgs[i])
      si voulus[m] <> nul
        nb += 1
      finsi
    suivant
    si nb > 0
      inserer(r, {ligne = i, nb = nb, texte = rogner(lgs[i])})
    finsi
  suivant
retourner r
