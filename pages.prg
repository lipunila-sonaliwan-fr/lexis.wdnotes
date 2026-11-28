&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : mise en page paginée du document (consultation et PDF).
&&
&& Un seul moteur : les pages calculées ici sont affichées telles quelles dans l'onglet
&& Consultation (toile en mode galerie) et écrites dans le PDF (publication.pdfsvg) : ce que
&& l'on relit est exactement ce qui sera imprimé. Polices dessinées : Lora (Serif), Poppins
&& (Sans) et une police à chasse fixe (Mono), mesurées par publication.mesurer.
&&
&& Unités : points (1 mm = 72 / 25,4 pt). Une page : {setup, titre, fonds, dessus, ancres}
&& où fonds et dessus sont des listes d'éléments de dessin :
&&   {k = "t", x, y (ligne de base), texte, fam, taille, gras, ital, couleur}
&&   {k = "f", x, y, w, h, c}           rectangle plein
&&   {k = "s", x, y, w, h, c, ep}       rectangle (contour)
&&   {k = "l", x1, y1, x2, y2, c, ep}   trait
&&   {k = "a", x, y, w, h, lien}        zone de lien
&&   {k = "p", x, y, w, h, c, texte}    pastille (étiquette)
&&   {k = "i", x, y, w, h, href}        image (figure)

fonction MM()
retourner 72 / 25.4

&&
&& Mesure du texte (avec cache)
&&

fonction MESURE(txt, st)
  globale cache_mesures, pub
  si cache_mesures = nul
    cache_mesures = {}
  finsi
  si pub = nul
    pub = paquet("publication")
  finsi
  locale fam = FAMILLE_RENDU(st.font)
  locale k = fam + "|" + st.size + "|" + sisinon(st.bold, "g", "") + sisinon(st.italic, "i", "") + "|" + txt
  locale w = cache_mesures[k]
  si w = nul
    w = pub.mesurer(txt, fam, st.size, st.bold, st.italic)
    cache_mesures[k] = w
  finsi
retourner w

&&
&& Découpage en mots et en lignes
&&

fonction JETON(txt, w, st, lien, est_esp, est_nl)
retourner {texte = txt, w = w, st = st, lien = lien, espace = est_esp, nl = est_nl}

fonction JETONS(runs)
  locale r = {}
  pour chaque run dans runs
    locale parties = decouper(run.texte, car(10))
    si run.texte = car(10)
      parties = {"", ""}
    finsi
    pour k = 1 a #parties
      si k > 1
        inserer(r, JETON("", 0, run.st, run.lien, faux, vrai))
      finsi
      locale mots = decouper(parties[k], " ")
      pour m = 1 a #mots
        si m > 1
          inserer(r, JETON(" ", MESURE(" ", run.st), run.st, run.lien, vrai, faux))
        finsi
        si mots[m] <> ""
          && les symboles absents de Lora et Poppins (★ ◈ ☆ ◀ ▶ ✎…) passent en police Mono :
          && morceaux collés, donc insécables comme le mot d'origine
          pour chaque mc dans MORCEAUX_POLICE(mots[m])
            locale stm = run.st
            si mc[2]
              stm = STYLE_SYMBOLE(run.st)
            finsi
            inserer(r, JETON(mc[1], MESURE(mc[1], stm), stm, run.lien, faux, faux))
          suivant
        finsi
      suivant
    suivant
  suivant
retourner r

&& Découpe un mot en morceaux {texte, symbole} : symbole = vrai pour les caractères que les
&& polices Lora et Poppins n'ont pas (flèches, formes, symboles divers, pictogrammes).
fonction MORCEAUX_POLICE(mot)
  globale cache_morceaux
  si cache_morceaux = nul
    cache_morceaux = {}
  finsi
  locale r = cache_morceaux[mot]
  si r <> nul
    retourner r
  finsi
  r = {}
  locale cour = ""
  locale sym = faux
  locale n = #mot
  pour i = 1 a n
    locale ch = souschaine(mot, i, 1)
    locale c = code(ch)
    locale s_ = c >= 8592 et c < 64256 et non (ch $ "∂∆∏∑−∕∙√∞∫≈≠≤≥◊")
    si s_
      && quatre pictogrammes de l'interface absents aussi de la police Mono : un équivalent proche
      locale ix = INDICE({"⧉", "⬡", "⤢", "⟳"}, ch)
      si ix > 0
        ch = {"❐", "◇", "⇲", "↻"}[ix]
      finsi
    finsi
    si cour <> "" et s_ <> sym
      inserer(r, {cour, sym})
      cour = ""
    finsi
    cour += ch
    sym = s_
  suivant
  si cour <> ""
    inserer(r, {cour, sym})
  finsi
  cache_morceaux[mot] = r
retourner r

fonction STYLE_SYMBOLE(st)
  locale r = copier(st)
  r.font = "Mono"
  r.bold = faux
  r.italic = faux
retourner r

procedure FINIR_LIGNE(res, ligne, st0, derniere)
  tantque #ligne.jetons > 0 et ligne.jetons[#ligne.jetons].espace
    retirer(ligne.jetons)
  fintantque
  locale w = 0
  locale tm = 0
  pour chaque t dans ligne.jetons
    w += t.w
    tm = max(tm, t.st.size)
  suivant
  si tm = 0
    tm = st0.size
  finsi
  ligne.largeur = w
  ligne.taillemax = tm
  ligne.hauteur = tm * max(st0.line, 1.05) * 1.04
  ligne.derniere = derniere
  inserer(res, ligne)
retourner

fonction COUPER_LIGNES(jts, maxw, st0)
  && les jetons collés (sans espace entre eux : « [[lien]], ») forment un mot insécable
  locale res = {}
  locale ligne = {jetons = {}}
  locale x = 0
  locale i = 1
  locale n = #jts
  tantque i <= n
    locale t = jts[i]
    si t.nl
      FINIR_LIGNE(res, ligne, st0, vrai)
      ligne = {jetons = {}}
      x = 0
      i += 1
      boucler
    finsi
    si t.espace
      si #ligne.jetons > 0
        inserer(ligne.jetons, t)
        x += t.w
      finsi
      i += 1
      boucler
    finsi
    locale j = i
    locale wg = 0
    tantque j <= n et non jts[j].espace et non jts[j].nl
      wg += jts[j].w
      j += 1
    fintantque
    si x + wg > maxw et #ligne.jetons > 0
      FINIR_LIGNE(res, ligne, st0, faux)
      ligne = {jetons = {}}
      x = 0
    finsi
    pour k = i a j - 1
      inserer(ligne.jetons, jts[k])
    suivant
    x += wg
    i = j
  fintantque
  si #ligne.jetons > 0 ou #res = 0
    FINIR_LIGNE(res, ligne, st0, vrai)
  finsi
retourner res

&&
&& Pages
&&

procedure NOUVELLE_PAGE(ms, setup, titre)
  locale k = MM()
  locale pg = {setup = setup, titre = titre, fonds = {}, dessus = {}, largeur = setup.largeur * k, hauteur = setup.hauteur * k}
  inserer(ms.pages, pg)
  ms.page = pg
  ms.haut = setup.haut * k
  ms.y = ms.haut
  ms.gauche = setup.gauche * k
  ms.droite = pg.largeur - setup.droite * k
  ms.bas = pg.hauteur - setup.bas * k
retourner

fonction EN_HAUT(ms)
retourner ms.y <= ms.haut + 0.5

procedure ASSURER(ms, h)
  si ms.y + h > ms.bas et non EN_HAUT(ms)
    NOUVELLE_PAGE(ms, ms.page.setup, ms.page.titre)
  finsi
retourner

&& Dessine une ligne de texte placée en (tx, ms.y) dans la largeur dispo.
procedure DESSINER_LIGNE(ms, ligne, tx, dispo, st)
  locale x = tx
  locale extra = 0
  faire cas
  cas st.align = "center"
    x = tx + (dispo - ligne.largeur) / 2
  cas st.align = "right"
    x = tx + dispo - ligne.largeur
  cas st.align = "justify" et non ligne.derniere
    locale nb = 0
    pour chaque t dans ligne.jetons
      si t.espace
        nb += 1
      finsi
    suivant
    si nb > 0 et ligne.largeur > dispo * 0.6
      extra = (dispo - ligne.largeur) / nb
    finsi
  fincas
  locale st0 = ms.y + (ligne.hauteur - ligne.taillemax) / 2 + ligne.taillemax * 0.8
  locale pg = ms.page
  pour chaque t dans ligne.jetons
    locale w = t.w + sisinon(t.espace, extra, 0)
    locale ts = t.st
    si non t.espace
      si ts.bg <> "" et ts.bg <> st.bg
        inserer(pg.fonds, {k = "f", x = x - 1, y = st0 - ts.size * 0.82, w = t.w + 2, h = ts.size * 1.12, c = ts.bg})
      finsi
      inserer(pg.dessus, {k = "t", x = x, y = st0, texte = t.texte, fam = FAMILLE_RENDU(ts.font), taille = ts.size, ;
                          gras = ts.bold, ital = ts.italic, couleur = sisinon(ts.color = "", "#000000", ts.color)})
    finsi
    si ts.underline
      inserer(pg.dessus, {k = "l", x1 = x, y1 = st0 + ts.size * 0.13, x2 = x + w, y2 = st0 + ts.size * 0.13, ;
                          c = sisinon(ts.color = "", "#000000", ts.color), ep = max(ts.size / 18, 0.5)})
    finsi
    si ts.strike
      inserer(pg.dessus, {k = "l", x1 = x, y1 = st0 - ts.size * 0.28, x2 = x + w, y2 = st0 - ts.size * 0.28, ;
                          c = sisinon(ts.color = "", "#000000", ts.color), ep = max(ts.size / 18, 0.5)})
    finsi
    si t.lien <> nul et t.lien <> ""
      inserer(pg.dessus, {k = "a", x = x, y = st0 - ts.size * 0.85, w = w, h = ts.size * 1.12, lien = t.lien})
    finsi
    x += w
  suivant
  ms.y += ligne.hauteur
retourner

&& Fond et cadre d'un bloc (inséré sous le texte, à partir de l'index idx).
procedure CADRE_BLOC(pg, st, x0, x1, y0, y1, idx)
  locale ops = {}
  si st.bg <> ""
    inserer(ops, {k = "f", x = x0, y = y0, w = x1 - x0, h = y1 - y0, c = st.bg})
  finsi
  locale bc = sisinon(st.border <> "", st.border, "#cccccc")
  faire cas
  cas st.frame = "left"
    inserer(ops, {k = "f", x = x0, y = y0, w = 2.6, h = y1 - y0, c = bc})
  cas st.frame = "box"
    inserer(ops, {k = "s", x = x0, y = y0, w = x1 - x0, h = y1 - y0, c = bc, ep = 0.8})
  cas st.frame = "bottom"
    inserer(ops, {k = "l", x1 = x0, y1 = y1, x2 = x1, y2 = y1, c = bc, ep = 1.2})
  cas st.frame = "top"
    inserer(ops, {k = "l", x1 = x0, y1 = y0, x2 = x1, y2 = y0, c = bc, ep = 1.2})
  fincas
  locale i = min(idx, #pg.fonds + 1)
  pour chaque op dans ops
    inserer(pg.fonds, op, i)
    i += 1
  suivant
retourner

&& Place des lignes, avec fond et cadre coupés d'une page à l'autre.
procedure COULER_LIGNES(ms, lgs, st, marque)
  locale encadre = st.bg <> "" ou st.frame <> ""
  locale pad = sisinon(encadre, 5, 0)
  && filet seul (dessus, dessous) : pas de marge intérieure à gauche et à droite
  locale padh = sisinon(st.bg <> "" ou st.frame = "box" ou st.frame = "left", pad, 0)
  locale x0 = ms.gauche + st.indent
  locale x1 = ms.droite
  locale tx = x0 + padh + sisinon(st.frame = "left", 4, 0)
  locale dispo = x1 - padh - tx
  si #lgs > 0
    ASSURER(ms, lgs[1].hauteur + 2 * pad)
  finsi
  locale debutseg = ms.y
  locale idxseg = #ms.page.fonds + 1
  ms.y += pad
  pour i = 1 a #lgs
    locale ligne = lgs[i]
    si ms.y + ligne.hauteur + pad > ms.bas et non EN_HAUT(ms)
      si encadre
        CADRE_BLOC(ms.page, st, x0, x1, debutseg, ms.y + pad, idxseg)
      finsi
      NOUVELLE_PAGE(ms, ms.page.setup, ms.page.titre)
      debutseg = ms.y
      idxseg = 1
      ms.y += pad
    finsi
    si i = 1 et marque <> ""
      locale mw = MESURE(marque, st)
      locale st0 = ms.y + (ligne.hauteur - ligne.taillemax) / 2 + ligne.taillemax * 0.8
      inserer(ms.page.dessus, {k = "t", x = tx - mw - 5, y = st0, texte = marque, fam = FAMILLE_RENDU(st.font), ;
                               taille = st.size, gras = st.bold, ital = faux, couleur = sisinon(st.color = "", "#000000", st.color)})
    finsi
    DESSINER_LIGNE(ms, ligne, tx, dispo, st)
  suivant
  ms.y += pad
  si encadre
    CADRE_BLOC(ms.page, st, x0, x1, debutseg, ms.y, idxseg)
  finsi
retourner

procedure MISE_EN_PAGE_TABLEAU(ms, b)
  locale st = b.st
  locale x0 = ms.gauche + st.indent
  locale largeur_tab = ms.droite - x0
  locale nbcol = 0
  pour chaque r dans b.rangees
    nbcol = max(nbcol, #r)
  suivant
  si nbcol = 0
    retourner
  finsi
  locale pad = 4
  si b.cache_tab <> nul et b.cache_tab.largeur = largeur_tab
    locale bc0 = sisinon(st.border <> "", st.border, "#c8ccd2")
    pour r = 1 a #b.rangees
      DESSINER_RANGEE(ms, b, r, b.cache_tab.largeurs, x0, pad, bc0)
    suivant
    retourner
  finsi
  locale nat = {}
  pour c = 1 a nbcol
    inserer(nat, 36)
  suivant
  pour chaque r dans b.rangees
    pour c = 1 a #r
      locale w = 0
      pour chaque t dans JETONS(r[c])
        w += t.w
      suivant
      nat[c] = max(nat[c], min(w, largeur_tab * 0.6) + 2 * pad)
    suivant
  suivant
  locale total = 0
  pour c = 1 a nbcol
    total += nat[c]
  suivant
  locale largeurs = {}
  pour c = 1 a nbcol
    inserer(largeurs, nat[c] * largeur_tab / total)
  suivant
  b.cache_tab = {largeur = largeur_tab, largeurs = largeurs, cels = {}}
  locale bc = sisinon(st.border <> "", st.border, "#c8ccd2")
  pour r = 1 a #b.rangees
    DESSINER_RANGEE(ms, b, r, largeurs, x0, pad, bc)
  suivant
retourner

procedure DESSINER_RANGEE(ms, b, r, largeurs, x0, pad, bc)
  locale entete = r = 1
  locale rangee = b.rangees[r]
  locale cs = sisinon(entete, b.stth, b.sttd)
  locale cels = {}
  locale hmax = 0
  locale memo = nul
  si b.cache_tab <> nul
    memo = b.cache_tab.cels[r]
  finsi
  si memo <> nul
    cels = memo.cels
    hmax = memo.hmax
  sinon
    pour c = 1 a #largeurs
      locale cel = sisinon(c <= #rangee, rangee[c], {})
      locale ls = COUPER_LIGNES(JETONS(cel), largeurs[c] - 2 * pad, cs)
      locale h = 0
      pour chaque l dans ls
        h += l.hauteur
      suivant
      hmax = max(hmax, h)
      inserer(cels, ls)
    suivant
    si b.cache_tab <> nul
      b.cache_tab.cels[r] = {cels = cels, hmax = hmax}
    finsi
  finsi
  locale h = hmax + 2 * pad
  si ms.y + h > ms.bas et non EN_HAUT(ms)
    NOUVELLE_PAGE(ms, ms.page.setup, ms.page.titre)
    si non entete et #b.rangees > 0
      && en-tête répété en haut de la page
      DESSINER_RANGEE(ms, b, 1, largeurs, x0, pad, bc)
    finsi
  finsi
  locale x = x0
  locale y0 = ms.y
  pour c = 1 a #largeurs
    si cs.bg <> ""
      inserer(ms.page.fonds, {k = "f", x = x, y = y0, w = largeurs[c], h = h, c = cs.bg})
    finsi
    inserer(ms.page.dessus, {k = "s", x = x, y = y0, w = largeurs[c], h = h, c = bc, ep = 0.6})
    ms.y = y0 + pad
    locale cst = copier(cs)
    cst.align = sisinon(c <= #b.aligns, b.aligns[c], "left")
    pour chaque l dans cels[c]
      DESSINER_LIGNE(ms, l, x + pad, largeurs[c] - 2 * pad, cst)
    suivant
    x += largeurs[c]
  suivant
  ms.y = y0 + h
retourner

procedure MISE_EN_PAGE_CODE(ms, b)
  locale st = copier(b.st)
  st.align = "left"
  si st.frame = "" et st.bg = ""
    st.bg = "#f4f5f7"
  finsi
  locale maxw = ms.droite - ms.gauche - st.indent - 10
  locale cw = max(MESURE("0", st), 1)
  locale parcol = max(8, entier(maxw / cw))
  locale lgs = {}
  pour chaque brut dans decouper(TEXTE_RUNS(b.runs), car(10))
    locale reste = remplacertexte(brut, car(9), "    ")
    tantque vrai
      locale bout = gauche(reste, parcol)
      locale t = JETON(sisinon(bout = "", " ", bout), MESURE(bout, st), st, "", faux, faux)
      inserer(lgs, {jetons = {t}, largeur = t.w, hauteur = st.size * st.line, taillemax = st.size, derniere = vrai})
      si #reste <= parcol
        sortir
      finsi
      reste = souschaine(reste, parcol + 1)
    fintantque
  suivant
  si #lgs = 0
    inserer(lgs, {jetons = {}, largeur = 0, hauteur = st.size * st.line, taillemax = st.size, derniere = vrai})
  finsi
  COULER_LIGNES(ms, lgs, st, "")
retourner

procedure MISE_EN_PAGE_BLOC(ms, b)
  locale st = b.st
  locale g = b.genre
  si g = "pagebreak"
    si non EN_HAUT(ms)
      NOUVELLE_PAGE(ms, ms.page.setup, ms.page.titre)
    finsi
    retourner
  finsi
  si g = "hr"
    ms.y += st.before
    ASSURER(ms, 4)
    inserer(ms.page.dessus, {k = "l", x1 = ms.gauche + st.indent, y1 = ms.y, x2 = ms.droite, y2 = ms.y, ;
                             c = sisinon(st.border <> "", st.border, "#bbbbbb"), ep = 0.8})
    ms.y += st.after
    retourner
  finsi
  && le saut avant le titre d'une note est traité au début de la section
  si st.brk et g <> "title" et non EN_HAUT(ms)
    NOUVELLE_PAGE(ms, ms.page.setup, ms.page.titre)
  finsi
  si non EN_HAUT(ms)
    ms.y += st.before
  finsi
  faire cas
  cas g = "image"
    MISE_EN_PAGE_IMAGE(ms, b)
  cas g = "table"
    MISE_EN_PAGE_TABLEAU(ms, b)
  cas g = "code"
    MISE_EN_PAGE_CODE(ms, b)
  autrement
    locale x0 = ms.gauche + st.indent
    locale padh = sisinon(st.bg <> "" ou st.frame = "box" ou st.frame = "left", 5, 0)
    locale dispo = ms.droite - x0 - 2 * padh - sisinon(st.frame = "left", 4, 0)
    && lignes mémorisées sur le bloc : un bloc réutilisé (cache des sections) n'est pas
    && redécoupé tant que la largeur disponible est la même
    locale lgs = nul
    si b.cache_lignes <> nul et b.cache_dispo = dispo
      lgs = b.cache_lignes
    sinon
      lgs = COUPER_LIGNES(JETONS(b.runs), dispo, st)
      b.cache_lignes = lgs
      b.cache_dispo = dispo
    finsi
    COULER_LIGNES(ms, lgs, st, b.marque)
  fincas
  ms.y += st.after
retourner

&& Figure : l'image à la largeur demandée (ou à sa taille naturelle), centrée, sa légende dessous.
procedure MISE_EN_PAGE_IMAGE(ms, b)
  globale pub
  si pub = nul
    pub = paquet("publication")
  finsi
  locale st = b.st
  locale dim = nul
  si b.src <> nul et fichier.estfichier(b.src)
    essayer
      dim = pub.tailleimage(b.src)
    capturer e
      dim = nul
    finessayer
  finsi
  locale x0 = ms.gauche + st.indent
  locale dispo = ms.droite - x0
  si dim = nul ou dim.largeur <= 0
    locale rs = {{texte = "[image : " + sisinon(b.alt <> "", b.alt, sisinon(b.src = nul, "?", fichier.nom(b.src))) + "]", st = st, lien = ""}}
    COULER_LIGNES(ms, COUPER_LIGNES(JETONS(rs), dispo, st), st, "")
    retourner
  finsi
  locale w = min(dispo, dim.largeur * 0.75)
  si b.echelle > 0
    w = dispo * min(b.echelle, 1)
  finsi
  locale h = w * dim.hauteur / dim.largeur
  locale hmax = (ms.bas - ms.haut) * 0.85
  si h > hmax
    w = w * hmax / h
    h = hmax
  finsi
  locale leg = b.alt <> ""
  ASSURER(ms, h + sisinon(leg, st.size * 2, 0))
  locale x = x0 + (dispo - w) / 2
  si st.align = "left"
    x = x0
  sinonsi st.align = "right"
    x = x0 + dispo - w
  finsi
  inserer(ms.page.dessus, {k = "i", x = x, y = ms.y, w = w, h = h, href = b.src})
  ms.y += h + 3
  si leg
    locale ls = copier(st)
    ls.align = "center"
    ls.size = max(st.size - 1, 7)
    COULER_LIGNES(ms, COUPER_LIGNES(JETONS({{texte = b.alt, st = ls, lien = ""}}), dispo, ls), ls, "")
  finsi
retourner

&& Pastilles des étiquettes au début d'une section.
procedure PASTILLES(ms, sec)
  si #sec.etiquettes = 0
    retourner
  finsi
  ASSURER(ms, 22)
  locale st = STYLE_DEFAUT()
  st.font = "Sans"
  st.size = 7.5
  st.bold = vrai
  locale x = ms.gauche
  pour chaque l dans sec.etiquettes
    locale w = MESURE(l, st) + 12
    inserer(ms.page.dessus, {k = "p", x = x, y = ms.y, w = w, h = 13, c = sisinon(sec.couleur <> "", sec.couleur, "#6b7a8f"), texte = l})
    x += w + 5
  suivant
  ms.y += 19
retourner

&& Met en page un document : {pages, ancres = {[id] = {page, y}}, signets = {{titre, page, y, niveau}}}.
fonction METTRE_EN_PAGE(doc)
  locale ms = {pages = {}, page = nul, y = 0, doc = doc, ancres = {}, signets = {}, lignes = {}}
  pour chaque sec dans doc.sections
    si ms.page = nul ou non MEME_PAGE(ms.page.setup, sec.page)
      NOUVELLE_PAGE(ms, sec.page, sec.titre)
    sinonsi EN_HAUT(ms)
      ms.page.titre = sec.titre
    finsi
    si #sec.blocs > 0 et sec.blocs[1].st.brk et non EN_HAUT(ms)
      NOUVELLE_PAGE(ms, sec.page, sec.titre)
    finsi
    si non EN_HAUT(ms)
      ASSURER(ms, 60)
    finsi
    ms.ancres[sec.id] = {page = #ms.pages, y = ms.y}
    inserer(ms.signets, {titre = sec.titre, page = #ms.pages, y = ms.y, niveau = sec.profondeur + 1})
    PASTILLES(ms, sec)
    && position de chaque bloc (ligne du texte source -> page, y) : la consultation s'ouvre
    && sur la page qui contient le curseur de l'éditeur
    locale pos_blocs = {}
    ms.lignes[sec.id] = pos_blocs
    pour chaque b dans sec.blocs
      si b.genre = "title" et EN_HAUT(ms)
        ms.page.titre = sec.titre
      finsi
      locale np_ = #ms.pages
      locale y_ = ms.y
      locale ni_ = #ms.page.dessus + #ms.page.fonds
      MISE_EN_PAGE_BLOC(ms, b)
      si b.ligne <> nul
        && bloc reporté entièrement en haut de la page suivante : rien n'a été ajouté à
        && l'ancienne page
        si #ms.pages > np_ et #ms.pages[np_].dessus + #ms.pages[np_].fonds = ni_
          np_ = np_ + 1
          y_ = ms.pages[np_].setup.haut * MM()
        finsi
        inserer(pos_blocs, {ligne = b.ligne, page = np_, y = y_})
      finsi
    suivant
  suivant
  si #ms.pages = 0
    NOUVELLE_PAGE(ms, RESOUDRE_PAGE(MODELE_INTEGRE(), "Standard"), doc.titre)
  finsi
  ENTETES_PIEDS(ms)
retourner {pages = ms.pages, ancres = ms.ancres, signets = ms.signets, lignes = ms.lignes}

procedure ENTETES_PIEDS(ms)
  locale total = #ms.pages
  locale k = MM()
  pour i = 1 a total
    locale pg = ms.pages[i]
    locale s = pg.setup
    locale x0 = s.gauche * k
    locale x1 = pg.largeur - s.droite * k
    pour chaque e dans {{s.entete, s.stentete, s.haut * k * 0.5, vrai}, {s.pied, s.stpied, pg.hauteur - s.bas * k * 0.42, faux}}
      si e[1] = ""
        boucler
      finsi
      locale st = e[2]
      locale t = REMPLIR_CHAMPS(e[1], ms.doc.projet, pg.titre, i, total, ms.doc.date)
      locale largeur_tab = MESURE(t, st)
      locale x = x0
      si st.align = "center"
        x = (x0 + x1 - largeur_tab) / 2
      sinonsi st.align = "right"
        x = x1 - largeur_tab
      finsi
      inserer(pg.dessus, {k = "t", x = x, y = e[3], texte = t, fam = FAMILLE_RENDU(st.font), taille = st.size, gras = st.bold, ;
                          ital = st.italic, couleur = sisinon(st.color = "", "#888888", st.color)})
      si e[4]
        inserer(pg.dessus, {k = "l", x1 = x0, y1 = e[3] + st.size * 0.6, x2 = x1, y2 = e[3] + st.size * 0.6, c = "#dddddd", ep = 0.4})
      finsi
    suivant
  suivant
retourner

&&
&& SVG
&&

&& Éléments SVG d'une page, décalés de (ox, oy). mode : « apercu » (zones de lien cliquables,
&& décor verrouillé) ou « pdf » (liens du PDF).
procedure SVG_PAGE(out, pg, ox, oy, mode, ancres)
  locale v = sisinon(mode = "apercu", ' data-verrou="1"', "")
  locale fond = sisinon(pg.setup.fond <> "", pg.setup.fond, "#ffffff")
  si mode = "apercu"
    inserer(out, '<rect x="' + NUM(ox) + '" y="' + NUM(oy) + '" width="' + NUM(pg.largeur) + '" height="' + NUM(pg.hauteur) + ;
                 '" fill="' + fond + '" stroke="#d3d7de" stroke-width="0.6" data-ombre="1"' + v + '/>')
  sinonsi pg.setup.fond <> ""
    inserer(out, '<rect x="0" y="0" width="' + NUM(pg.largeur) + '" height="' + NUM(pg.hauteur) + '" fill="' + fond + '"/>')
  finsi
  locale attrs_txt = {}
  pour chaque liste dans {pg.fonds, pg.dessus}
    pour chaque it dans liste
      locale k = it.k
      faire cas
      cas k = "t"
        && à l'écran, le rendu des petits corps (lissage au pixel) est un peu plus large que la mesure :
        && le texte de l'aperçu est très légèrement réduit pour garder les espaces entre les mots
        && attributs de police et de couleur : une chaîne par style (mémorisée)
        locale ks = it.fam + "|" + it.taille + "|" + it.gras + "|" + it.ital + "|" + it.couleur
        locale att = attrs_txt[ks]
        si att = nul
          att = '" font-family="' + it.fam + '" font-size="' + NUM(sisinon(mode = "apercu", it.taille * 0.965, it.taille)) + '"' + ;
                sisinon(it.gras, ' font-weight="bold"', "") + sisinon(it.ital, ' font-style="italic"', "") + ;
                ' fill="' + it.couleur + '"' + v + '>'
          attrs_txt[ks] = att
        finsi
        inserer(out, '<text x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + att + XML(it.texte) + '</text>')
      cas k = "f"
        inserer(out, '<rect x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                     '" fill="' + it.c + '"' + v + '/>')
      cas k = "s"
        inserer(out, '<rect x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                     '" fill="none" stroke="' + it.c + '" stroke-width="' + NUM(it.ep) + '"' + v + '/>')
      cas k = "l"
        inserer(out, '<line x1="' + NUM(ox + it.x1) + '" y1="' + NUM(oy + it.y1) + '" x2="' + NUM(ox + it.x2) + '" y2="' + NUM(oy + it.y2) + ;
                     '" stroke="' + it.c + '" stroke-width="' + NUM(it.ep) + '"' + v + '/>')
      cas k = "p"
        inserer(out, '<rect x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                     '" rx="6.5" fill="' + it.c + '"' + v + '/>')
        inserer(out, '<text x="' + NUM(ox + it.x + 6) + '" y="' + NUM(oy + it.y + 9.4) + '" font-family="Poppins" font-size="7.5" font-weight="bold" fill="#ffffff"' + ;
                     v + '>' + XML(it.texte) + '</text>')
      cas k = "i"
        inserer(out, '<image x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                     '" href="' + XML(it.href) + '" preserveAspectRatio="none"' + v + '/>')
      cas k = "a"
        si mode = "apercu"
          inserer(out, '<rect x="' + NUM(ox + it.x) + '" y="' + NUM(oy + it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                       '" fill="#ffffff" fill-opacity="0.01" data-composant="' + XML(it.lien) + '"/>')
        sinon
          locale cible = ""
          si commencepar(it.lien, "note:")
            locale id = souschaine(it.lien, 6)
            si ancres[id] <> nul
              cible = "#note-" + id
            finsi
          sinonsi commencepar(it.lien, "http") ou commencepar(it.lien, "mailto:")
            cible = it.lien
          finsi
          si cible <> ""
            inserer(out, '<rect x="' + NUM(it.x) + '" y="' + NUM(it.y) + '" width="' + NUM(it.w) + '" height="' + NUM(it.h) + ;
                         '" fill="#ffffff" fill-opacity="0" data-composant="lien=' + XML(cible) + '"/>')
          finsi
        finsi
      fincas
    suivant
  suivant
retourner

&& Scène de l'aperçu : toutes les pages l'une sous l'autre ; ancres « note-<id> » (pour
&& toile:montrer) ; renvoie {svg, positions = {[id] = y}}.
fonction SVG_APERCU(mp)
  locale ecart = 26
  locale lmax = 0
  pour chaque pg dans mp.pages
    lmax = max(lmax, pg.largeur)
  suivant
  locale htot = ecart
  pour chaque pg dans mp.pages
    htot += pg.hauteur + ecart
  suivant
  locale out = {'<svg xmlns="http://www.w3.org/2000/svg" width="' + NUM(lmax + 2 * ecart) + '" height="' + NUM(htot) + '">'}
  locale y = ecart
  locale haut_pages = {}
  pour chaque pg dans mp.pages
    locale ox = ecart + (lmax - pg.largeur) / 2
    inserer(haut_pages, {x = ox, y = y})
    SVG_PAGE(out, pg, ox, y, "apercu", nul)
    y += pg.hauteur + ecart
  suivant
  && haut de chaque page (repère invisible) : positionnement sur une ligne du texte
  pour i = 1 a #haut_pages
    inserer(out, '<rect id="haut-page-' + i + '" x="' + NUM(haut_pages[i].x) + '" y="' + NUM(haut_pages[i].y) + ;
                 '" width="1" height="1" fill="#ffffff" fill-opacity="0" data-verrou="1"/>')
  suivant
  pour chaque id, a dans mp.ancres
    locale hp = haut_pages[a.page]
    inserer(out, '<rect id="note-' + XML(id) + '" x="' + NUM(hp.x + 4) + '" y="' + NUM(hp.y + max(a.y - 70, 0)) + ;
                 '" width="1" height="1" fill="#ffffff" fill-opacity="0" data-verrou="1"/>')
  suivant
  inserer(out, '</svg>')
retourner joindre(out, car(10))

&& Une page autonome (PDF).
fonction SVG_PAGE_PDF(pg, ancres)
  locale out = {'<svg xmlns="http://www.w3.org/2000/svg" width="' + NUM(pg.largeur) + '" height="' + NUM(pg.hauteur) + ;
                '" viewBox="0 0 ' + NUM(pg.largeur) + ' ' + NUM(pg.hauteur) + '">'}
  SVG_PAGE(out, pg, 0, 0, "pdf", ancres)
  inserer(out, '</svg>')
retourner joindre(out, car(10))

&& PDF vectoriel (texte réel, polices incorporées, signets, liens internes et web).
fonction EXPORTER_PDF(doc, chemin)
  globale pub
  si pub = nul
    pub = paquet("publication")
  finsi
  locale mp = METTRE_EN_PAGE(doc)
  locale svgs = {}
  pour chaque pg dans mp.pages
    inserer(svgs, SVG_PAGE_PDF(pg, mp.ancres))
  suivant
  locale ancres = {}
  pour chaque id, a dans mp.ancres
    inserer(ancres, {id = "note-" + id, page = a.page, y = a.y})
  suivant
  locale signets = {}
  pour chaque s dans mp.signets
    inserer(signets, {titre = s.titre, page = s.page, niveau = s.niveau, y = s.y})
  suivant
  pub.pdfsvg(chemin, svgs, {titre = doc.titre, auteur = doc.projet, signets = signets, ancres = ancres, accessible = faux})
retourner #mp.pages
