&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : analyseur Markdown étendu par les instructions « { … } ».
&&
&& Blocs : # titres, paragraphes, > citations, listes - * + 1. 1), tâches - [ ] / - [x],
&& tableaux | a | b |, filets --- *** ___, blocs de code ``` / ~~~, ::: balise … ::: (division
&& stylée), sauts de page \pagebreak \newpage \saut <<<.
&& En ligne : **gras** *italique* ~~barré~~ `code` [texte](url) ![légende](image) <http://…>
&& [[Note]] [[Note|libellé]] [texte]{.balise couleur: rouge} et les adresses http(s) nues.
&& Tout bloc ou élément en ligne peut être suivi de { .balise clé: valeur; … } ; une ligne
&& qui ne contient que { … } met en forme le bloc précédent.
&&
&& Bloc   : {genre, niveau, ordonnee, debut, elements, inlines, enfants, langage, code,
&&           rangees, aligns, attrs, ligne}  genre : titre para citation liste code filet
&&           tableau division saut ; ligne : numéro de la ligne source (à partir de 1).
&& Élément de liste : {tache (-1 aucune, 0 à faire, 1 faite), blocs, attrs}
&& En ligne : {genre, texte, enfants, attrs}  genre : texte gras ital barre code lien wiki
&&            image span saut.
&& Attributs : {classes = {...}, props = {{clé, valeur}, ...}}

fonction ATTRS_VIDES()
retourner {classes = {}, props = {}}

procedure ATTRS_FUSION(dest, src)
  pour chaque c dans src.classes
    si INDICE(dest.classes, c) = 0
      inserer(dest.classes, c)
    finsi
  suivant
  pour chaque p dans src.props
    inserer(dest.props, {p[1], p[2]})
  suivant
retourner

fonction ATTRS_COPIE(src)
  locale r = ATTRS_VIDES()
  ATTRS_FUSION(r, src)
retourner r

fonction ATTRS_VIDE(at)
retourner #at.classes = 0 et #at.props = 0

fonction SANS_GUILLEMETS(s)
  locale t = rogner(s)
  si #t >= 2
    locale c1 = gauche(t, 1)
    si (c1 = '"' ou c1 = "'") et droite(t, 1) = c1
      retourner souschaine(t, 2, #t - 2)
    finsi
  finsi
retourner t

&& Contenu d'un « { … } » : « .balise1 .balise2 couleur: #c00; taille = 14; gras ».
fonction LIRE_ATTRS(s)
  locale r = ATTRS_VIDES()
  pour chaque part dans decouper(s, ";")
    locale p = rogner(part)
    si p = ""
      boucler
    finsi
    locale p1 = position(":", p)
    locale p2 = position("=", p)
    locale sep = p1
    si sep = 0 ou (p2 > 0 et p2 < sep)
      sep = p2
    finsi
    si sep = 0
      pour chaque tok dans MOTS_ESPACES(p)
        si commencepar(tok, ".") et #tok > 1
          inserer(r.classes, minuscule(souschaine(tok, 2)))
        sinonsi commencepar(tok, "#") et #tok > 1
          inserer(r.props, {"id", souschaine(tok, 2)})
        sinon
          inserer(r.props, {minuscule(tok), "true"})
        finsi
      suivant
    sinon
      locale toks = MOTS_ESPACES(gauche(p, sep - 1))
      tantque #toks > 1 et commencepar(toks[1], ".")
        inserer(r.classes, minuscule(souschaine(toks[1], 2)))
        retirer(toks, 1)
      fintantque
      locale cle = minuscule(joindre(toks, " "))
      si cle <> ""
        inserer(r.props, {cle, SANS_GUILLEMETS(souschaine(p, sep + 1))})
      finsi
    finsi
  suivant
retourner r

fonction ATTRS_TEXTE(at)
  locale parts = {}
  pour chaque c dans at.classes
    inserer(parts, "." + c)
  suivant
  pour chaque p dans at.props
    inserer(parts, p[1] + ": " + p[2])
  suivant
retourner "{" + joindre(parts, "; ") + "}"

&& « ## Titre {color: red} » -> {corps = "## Titre", attrs = "color: red", trouve = vrai}.
fonction SEPARER_ATTRS(ligne)
  locale s = rognerd(ligne)
  locale r = {corps = ligne, attrs = "", trouve = faux}
  si #s < 2 ou droite(s, 1) <> "}"
    retourner r
  finsi
  locale cs = CARS(s)
  locale prof = 0
  locale i = #cs
  tantque i >= 1
    si cs[i] = "}"
      prof += 1
    sinonsi cs[i] = "{"
      prof -= 1
      si prof = 0
        sortir
      finsi
    finsi
    i -= 1
  fintantque
  si i < 1
    retourner r
  finsi
  si i > 1 et cs[i - 1] = "\\"
    retourner r
  finsi
  si i = 1 ou cs[i - 1] = " " ou cs[i - 1] = car(9)
    r.corps = rognerd(MORCEAU(cs, 1, i - 1))
    r.attrs = MORCEAU(cs, i + 1, #cs - 1)
    r.trouve = vrai
  finsi
retourner r

&&
&& Éléments en ligne
&&

fonction EN_LIGNE(genre, txt)
retourner {genre = genre, texte = txt, enfants = {}, attrs = ATTRS_VIDES()}

procedure VIDER_TAMPON(res, tp)
  si #tp.car > 0
    inserer(res, EN_LIGNE("texte", joindre(tp.car, "")))
    tp.car = {}
  finsi
retourner

fonction ESSAYER_ATTRS(cs, i, f, nd)
  si i <= f et cs[i] = "{"
    locale e = CHERCHE_CS(cs, "}", i + 1, f)
    si e > i
      ATTRS_FUSION(nd.attrs, LIRE_ATTRS(MORCEAU(cs, i + 1, e - 1)))
      retourner e + 1
    finsi
  finsi
retourner i

fonction CROCHET_FERMANT(cs, debut, f)
  locale prof = 0
  locale j = debut
  tantque j <= f
    locale c = cs[j]
    si c = "\\"
      j += 1
    sinonsi c = "["
      prof += 1
    sinonsi c = "]"
      prof -= 1
      si prof = 0
        retourner j
      finsi
    finsi
    j += 1
  fintantque
retourner 0

&& Délimiteur fermant (non précédé d'un espace), 0 s'il manque.
fonction FERMANT(cs, delim, debut, f)
  locale j = debut
  locale d1 = souschaine(delim, 1, 1)
  tantque j <= f
    si cs[j] = "\\"
      j += 2
      boucler
    finsi
    si cs[j] = "`"
      locale e = CHERCHE_CS(cs, "`", j + 1, f)
      si e > 0
        j = e + 1
        boucler
      finsi
    finsi
    si COMMENCE_A(cs, j, f, delim)
      si #delim = 1 et j + 1 <= f et cs[j + 1] = d1
        j += 2
        boucler
      finsi
      si j > debut et non ESTESPACE(cs[j - 1])
        retourner j
      finsi
    finsi
    j += 1
  fintantque
retourner 0

fonction INLINES(s)
  locale cs = CARS(s)
retourner INLINES_CS(cs, 1, #cs)

fonction INLINES_CS(cs, d, f)
  locale res = {}
  locale tp = {car = {}}
  locale i = d
  tantque i <= f
    locale c = cs[i]
    faire cas
    cas c = "\\"
      si i + 1 <= f et cs[i + 1] = car(10)
        VIDER_TAMPON(res, tp)
        inserer(res, EN_LIGNE("saut", ""))
        i += 2
      sinonsi i + 1 <= f et ESTPONCT(cs[i + 1])
        inserer(tp.car, cs[i + 1])
        i += 2
      sinon
        inserer(tp.car, c)
        i += 1
      finsi
    cas c = car(10)
      locale nb = #tp.car
      si nb >= 2 et tp.car[nb] = " " et tp.car[nb - 1] = " "
        retirer(tp.car)
        retirer(tp.car)
        VIDER_TAMPON(res, tp)
        inserer(res, EN_LIGNE("saut", ""))
      sinon
        inserer(tp.car, " ")
      finsi
      i += 1
    cas c = "`"
      locale k = 0
      tantque i + k <= f et cs[i + k] = "`"
        k += 1
      fintantque
      locale marque_code = repliquer("`", k)
      locale e = CHERCHE_CS(cs, marque_code, i + k, f)
      si e = 0
        inserer(tp.car, marque_code)
        i += k
      sinon
        VIDER_TAMPON(res, tp)
        locale nd = EN_LIGNE("code", rogner(MORCEAU(cs, i + k, e - 1)))
        i = ESSAYER_ATTRS(cs, e + k, f, nd)
        inserer(res, nd)
      finsi
    cas c = "!" et i + 1 <= f et cs[i + 1] = "["
      locale rb = CROCHET_FERMANT(cs, i + 1, f)
      locale rp = 0
      si rb > 0 et rb + 1 <= f et cs[rb + 1] = "("
        rp = CHERCHE_CS(cs, ")", rb + 2, f)
      finsi
      si rp > 0
        VIDER_TAMPON(res, tp)
        locale nd = EN_LIGNE("image", rogner(MORCEAU(cs, rb + 2, rp - 1)))
        inserer(nd.enfants, EN_LIGNE("texte", MORCEAU(cs, i + 2, rb - 1)))
        i = ESSAYER_ATTRS(cs, rp + 1, f, nd)
        inserer(res, nd)
      sinon
        inserer(tp.car, c)
        i += 1
      finsi
    cas c = "["
      locale fait = faux
      si i + 1 <= f et cs[i + 1] = "["
        locale e = CHERCHE_CS(cs, "]]", i + 2, f)
        si e > 0
          VIDER_TAMPON(res, tp)
          locale dedans = MORCEAU(cs, i + 2, e - 1)
          locale pos_barre = position("|", dedans)
          locale cible = rogner(sisinon(pos_barre > 0, gauche(dedans, pos_barre - 1), dedans))
          locale lib = rogner(sisinon(pos_barre > 0, souschaine(dedans, pos_barre + 1), dedans))
          locale nd = EN_LIGNE("wiki", cible)
          inserer(nd.enfants, EN_LIGNE("texte", lib))
          i = ESSAYER_ATTRS(cs, e + 2, f, nd)
          inserer(res, nd)
          fait = vrai
        finsi
      finsi
      si non fait
        locale rb = CROCHET_FERMANT(cs, i, f)
        si rb > 0 et rb + 1 <= f et cs[rb + 1] = "("
          locale rp = CHERCHE_CS(cs, ")", rb + 2, f)
          si rp > 0
            VIDER_TAMPON(res, tp)
            locale nd = EN_LIGNE("lien", rogner(MORCEAU(cs, rb + 2, rp - 1)))
            nd.enfants = INLINES_CS(cs, i + 1, rb - 1)
            i = ESSAYER_ATTRS(cs, rp + 1, f, nd)
            inserer(res, nd)
            fait = vrai
          finsi
        finsi
        si non fait et rb > 0 et rb + 1 <= f et cs[rb + 1] = "{"
          VIDER_TAMPON(res, tp)
          locale nd = EN_LIGNE("span", "")
          nd.enfants = INLINES_CS(cs, i + 1, rb - 1)
          i = ESSAYER_ATTRS(cs, rb + 1, f, nd)
          inserer(res, nd)
          fait = vrai
        finsi
      finsi
      si non fait
        inserer(tp.car, c)
        i += 1
      finsi
    cas c = "<"
      locale e = CHERCHE_CS(cs, ">", i + 1, f)
      si e > 0 et (COMMENCE_A(cs, i + 1, f, "http://") ou COMMENCE_A(cs, i + 1, f, "https://") ou COMMENCE_A(cs, i + 1, f, "mailto:"))
        VIDER_TAMPON(res, tp)
        locale adr = MORCEAU(cs, i + 1, e - 1)
        locale nd = EN_LIGNE("lien", adr)
        inserer(nd.enfants, EN_LIGNE("texte", adr))
        inserer(res, nd)
        i = e + 1
      sinon
        inserer(tp.car, c)
        i += 1
      finsi
    cas c = "*" ou c = "_" ou c = "~"
      locale delim = ""
      si i + 1 <= f et cs[i + 1] = c
        delim = c + c
      sinonsi c <> "~"
        delim = c
      finsi
      locale ld = #delim
      faire cas
      cas delim = "" ou (c = "_" et i > d et ESTALNUM(cs[i - 1]))
        inserer(tp.car, c)
        i += 1
      cas i + ld > f ou ESTESPACE(cs[i + ld])
        inserer(tp.car, delim)
        i += ld
      autrement
        locale e = FERMANT(cs, delim, i + ld, f)
        si e = 0
          inserer(tp.car, delim)
          i += ld
        sinon
          VIDER_TAMPON(res, tp)
          locale g = sisinon(c = "~", "barre", sisinon(ld = 2, "gras", "ital"))
          locale nd = EN_LIGNE(g, "")
          nd.enfants = INLINES_CS(cs, i + ld, e - 1)
          i = ESSAYER_ATTRS(cs, e + ld, f, nd)
          inserer(res, nd)
        finsi
      fincas
    cas c = "h" et (COMMENCE_A(cs, i, f, "http://") ou COMMENCE_A(cs, i, f, "https://")) et ;
        (i = d ou ESTESPACE(cs[i - 1]) ou cs[i - 1] = "(")
      locale e = i
      tantque e <= f et non ESTESPACE(cs[e]) et cs[e] <> ")" et cs[e] <> "<"
        e += 1
      fintantque
      tantque e > i et position(cs[e - 1], ".,;:!?") > 0
        e -= 1
      fintantque
      VIDER_TAMPON(res, tp)
      locale adr = MORCEAU(cs, i, e - 1)
      locale nd = EN_LIGNE("lien", adr)
      inserer(nd.enfants, EN_LIGNE("texte", adr))
      inserer(res, nd)
      i = e
    autrement
      inserer(tp.car, c)
      i += 1
    fincas
  fintantque
  VIDER_TAMPON(res, tp)
retourner res

&& Texte brut d'une suite d'éléments en ligne.
fonction TEXTE_BRUT(inls)
  locale r = {}
  pour chaque nd dans inls
    si nd.genre = "texte" ou nd.genre = "code"
      inserer(r, nd.texte)
    sinonsi nd.genre = "saut"
      inserer(r, " ")
    sinon
      inserer(r, TEXTE_BRUT(nd.enfants))
    finsi
  suivant
retourner joindre(r, "")

&&
&& Blocs
&&

fonction NIVEAU_TITRE(s)
  si INDENT(s) > 3
    retourner 0
  finsi
  locale t = rognerg(s)
  locale n = 0
  tantque n < #t et souschaine(t, n + 1, 1) = "#"
    n += 1
  fintantque
  si n >= 1 et n <= 6 et (n = #t ou souschaine(t, n + 1, 1) = " ")
    retourner n
  finsi
retourner 0

fonction EST_FILET(s)
  locale t = rogner(s)
  si #t < 3
    retourner faux
  finsi
  locale c1 = gauche(t, 1)
  si c1 <> "-" et c1 <> "*" et c1 <> "_"
    retourner faux
  finsi
  locale nb = 0
  pour i = 1 a #t
    locale c = souschaine(t, i, 1)
    si c = c1
      nb += 1
    sinonsi c <> " "
      retourner faux
    finsi
  suivant
retourner nb >= 3

fonction CLOTURE(s)
  locale r = {ok = faux, car = "", long = 0, info = ""}
  si INDENT(s) > 3
    retourner r
  finsi
  locale t = rognerg(s)
  si #t < 3
    retourner r
  finsi
  locale c1 = gauche(t, 1)
  si c1 <> "`" et c1 <> "~"
    retourner r
  finsi
  locale n = 0
  tantque n < #t et souschaine(t, n + 1, 1) = c1
    n += 1
  fintantque
  si n >= 3
    r.ok = vrai
    r.car = c1
    r.long = n
    r.info = rogner(souschaine(t, n + 1))
  finsi
retourner r

fonction EST_SAUT(s)
  locale t = rogner(s)
retourner t = "\\pagebreak" ou t = "\\newpage" ou t = "<<<" ou t = "\\saut"

fonction EST_DIV_OUVRANTE(s)
  locale t = rogner(s)
retourner commencepar(t, ":::") et rogner(remplacertexte(t, ":", "")) <> ""

fonction EST_DIV_FERMANTE(s)
retourner rogner(s) = ":::"

fonction EST_CITATION(s)
retourner INDENT(s) <= 3 et commencepar(rognerg(s), ">")

&& Marque de liste : {ok, ordonnee, num, indent, largeur} (largeur : début du contenu).
fonction MARQUE_LISTE(s)
  locale r = {ok = faux, ordonnee = faux, num = 0, indent = 0, largeur = 0}
  locale ind = INDENT(s)
  si ind >= #s
    retourner r
  finsi
  locale t = souschaine(s, ind + 1)
  locale c1 = gauche(t, 1)
  si (c1 = "-" ou c1 = "*" ou c1 = "+") et (#t = 1 ou souschaine(t, 2, 1) = " ")
    r.ok = vrai
    r.indent = ind
    r.largeur = ind + sisinon(#t = 1, 1, 2)
    retourner r
  finsi
  locale n = 0
  tantque n < #t et n < 9 et ESTCHIFFRE(souschaine(t, n + 1, 1))
    n += 1
  fintantque
  si n > 0 et n + 2 <= #t
    locale p = souschaine(t, n + 1, 1)
    si (p = "." ou p = ")") et souschaine(t, n + 2, 1) = " "
      r.ok = vrai
      r.ordonnee = vrai
      r.num = nombre(gauche(t, n))
      r.indent = ind
      r.largeur = ind + n + 2
    finsi
  finsi
retourner r

fonction CELLULES(s)
  locale t = rogner(s)
  si commencepar(t, "|")
    t = souschaine(t, 2)
  finsi
  si finitpar(t, "|") et non finitpar(t, "\\|")
    t = gauche(t, #t - 1)
  finsi
  locale res = {}
  locale cour = {}
  locale cs = CARS(t)
  locale i = 1
  tantque i <= #cs
    si cs[i] = "\\" et i + 1 <= #cs et cs[i + 1] = "|"
      inserer(cour, "|")
      i += 2
      boucler
    finsi
    si cs[i] = "|"
      inserer(res, rogner(joindre(cour, "")))
      cour = {}
    sinon
      inserer(cour, cs[i])
    finsi
    i += 1
  fintantque
  inserer(res, rogner(joindre(cour, "")))
retourner res

fonction EST_SEP_TABLEAU(s)
  si position("-", s) = 0
    retourner faux
  finsi
  locale cells = CELLULES(s)
  si #cells = 0
    retourner faux
  finsi
  pour chaque c dans cells
    locale x = rogner(remplacertexte(c, ":", ""))
    si x = "" ou remplacertexte(x, "-", "") <> ""
      retourner faux
    finsi
  suivant
retourner vrai

fonction DEBUTE_BLOC(lgs, i)
  locale s = lgs[i]
  si NIVEAU_TITRE(s) > 0 ou EST_FILET(s) ou CLOTURE(s).ok ou EST_CITATION(s) ou MARQUE_LISTE(s).ok
    retourner vrai
  finsi
  si EST_SAUT(s) ou EST_DIV_OUVRANTE(s) ou EST_DIV_FERMANTE(s)
    retourner vrai
  finsi
retourner position("|", s) > 0 et i + 1 <= #lgs et EST_SEP_TABLEAU(lgs[i + 1])

&& Ligne faite seulement de « { … } » : le contenu, sinon nul.
fonction ATTRS_SEULS(s)
  locale t = rogner(s)
  si #t >= 2 et gauche(t, 1) = "{" et droite(t, 1) = "}" et position("}", t) = #t
    retourner souschaine(t, 2, #t - 2)
  finsi
retourner nul

fonction BLOC(genre, ligne)
retourner {genre = genre, niveau = 0, ordonnee = faux, debut = 1, elements = {}, inlines = {}, enfants = {}, ;
           langage = "", code = "", rangees = {}, aligns = {}, attrs = ATTRS_VIDES(), ligne = ligne}

fonction MARKDOWN(txt)
retourner BLOCS(LIGNES(txt), 0)

&& Analyse une liste de lignes ; base : numéro de ligne (0) de la première, moins un.
fonction BLOCS(src, decal)
  locale lgs = {}
  pour chaque l dans src
    inserer(lgs, remplacertexte(l, car(9), "    "))
  suivant
  locale res = {}
  locale i = 1
  locale n = #lgs
  tantque i <= n
    locale s = lgs[i]
    si ESTBLANC(s)
      i += 1
      boucler
    finsi
    locale seul = ATTRS_SEULS(s)
    si seul <> nul
      si #res > 0
        ATTRS_FUSION(res[#res].attrs, LIRE_ATTRS(seul))
      finsi
      i += 1
      boucler
    finsi
    si EST_SAUT(s)
      inserer(res, BLOC("saut", decal + i))
      i += 1
      boucler
    finsi
    locale clo = CLOTURE(s)
    si clo.ok
      locale b = BLOC("code", decal + i)
      locale sa = SEPARER_ATTRS(clo.info)
      b.langage = rogner(sa.corps)
      si sa.trouve
        b.attrs = LIRE_ATTRS(sa.attrs)
      finsi
      locale lignescode = {}
      i += 1
      tantque i <= n
        locale fc = CLOTURE(lgs[i])
        si fc.ok et fc.car = clo.car et fc.long >= clo.long et fc.info = ""
          i += 1
          sortir
        finsi
        inserer(lignescode, lgs[i])
        i += 1
      fintantque
      b.code = joindre(lignescode, car(10))
      inserer(res, b)
      boucler
    finsi
    locale niv = NIVEAU_TITRE(s)
    si niv > 0
      locale sa = SEPARER_ATTRS(rogner(s))
      locale t = rognerg(sa.corps)
      tantque commencepar(t, "#")
        t = souschaine(t, 2)
      fintantque
      t = rogner(t)
      && « ## Titre ## » : marques fermantes retirées
      tantque finitpar(t, "#") et (#t = 1 ou souschaine(t, #t - 1, 1) = " " ou souschaine(t, #t - 1, 1) = "#")
        t = rognerd(gauche(t, #t - 1))
      fintantque
      locale b = BLOC("titre", decal + i)
      b.niveau = niv
      b.inlines = INLINES(t)
      si sa.trouve
        b.attrs = LIRE_ATTRS(sa.attrs)
      finsi
      inserer(res, b)
      i += 1
      boucler
    finsi
    si (EST_FILET(SEPARER_ATTRS(s).corps) et non MARQUE_LISTE(s).ok) ou EST_FILET(s)
      locale sa = SEPARER_ATTRS(s)
      locale b = BLOC("filet", decal + i)
      si sa.trouve
        b.attrs = LIRE_ATTRS(sa.attrs)
      finsi
      inserer(res, b)
      i += 1
      boucler
    finsi
    si EST_DIV_OUVRANTE(s)
      locale sa = SEPARER_ATTRS(rogner(s))
      locale nom = rogner(remplacertexte(sa.corps, ":", ""))
      locale b = BLOC("division", decal + i)
      pour chaque tok dans MOTS_ESPACES(nom)
        si commencepar(tok, ".")
          tok = souschaine(tok, 2)
        finsi
        inserer(b.attrs.classes, minuscule(tok))
      suivant
      si sa.trouve
        ATTRS_FUSION(b.attrs, LIRE_ATTRS(sa.attrs))
      finsi
      locale dedans = {}
      locale prof = 1
      locale depart = i + 1
      i += 1
      tantque i <= n
        si EST_DIV_OUVRANTE(lgs[i])
          prof += 1
        sinonsi EST_DIV_FERMANTE(lgs[i])
          prof -= 1
          si prof = 0
            i += 1
            sortir
          finsi
        finsi
        inserer(dedans, lgs[i])
        i += 1
      fintantque
      b.enfants = BLOCS(dedans, decal + depart - 1)
      inserer(res, b)
      boucler
    finsi
    si EST_CITATION(s)
      locale dedans = {}
      locale depart = i
      tantque i <= n et non ESTBLANC(lgs[i])
        locale t = rognerg(lgs[i])
        si commencepar(t, ">")
          t = souschaine(t, 2)
          si commencepar(t, " ")
            t = souschaine(t, 2)
          finsi
        sinonsi DEBUTE_BLOC(lgs, i)
          sortir
        finsi
        inserer(dedans, t)
        i += 1
      fintantque
      locale b = BLOC("citation", decal + depart)
      b.enfants = BLOCS(dedans, decal + depart - 1)
      inserer(res, b)
      boucler
    finsi
    locale mk = MARQUE_LISTE(s)
    si mk.ok
      locale b = BLOC("liste", decal + i)
      b.ordonnee = mk.ordonnee
      b.debut = max(mk.num, 1)
      tantque i <= n
        locale m = MARQUE_LISTE(lgs[i])
        si non m.ok ou m.ordonnee <> mk.ordonnee ou m.indent > mk.indent + 1 ou m.indent + 1 < mk.indent
          sortir
        finsi
        locale el = {tache = -1, blocs = {}, attrs = ATTRS_VIDES()}
        locale premiere = souschaine(lgs[i], m.largeur + 1)
        locale pm = minuscule(premiere)
        si commencepar(premiere, "[ ] ") ou premiere = "[ ]"
          el.tache = 0
          premiere = souschaine(premiere, 5)
        sinonsi commencepar(pm, "[x] ") ou pm = "[x]"
          el.tache = 1
          premiere = souschaine(premiere, 5)
        finsi
        locale sa = SEPARER_ATTRS(premiere)
        si sa.trouve
          el.attrs = LIRE_ATTRS(sa.attrs)
          premiere = sa.corps
        finsi
        locale contenu = {premiere}
        locale ligneel = i
        i += 1
        tantque i <= n
          locale l = lgs[i]
          si ESTBLANC(l)
            si i + 1 <= n et non ESTBLANC(lgs[i + 1]) et INDENT(lgs[i + 1]) > m.indent et ;
               INDENT(lgs[i + 1]) >= min(m.largeur, m.indent + 2)
              inserer(contenu, "")
              i += 1
              boucler
            finsi
            sortir
          finsi
          locale ind = INDENT(l)
          si ind > m.indent
            inserer(contenu, souschaine(l, min(ind, m.largeur) + 1))
            i += 1
            boucler
          finsi
          si non DEBUTE_BLOC(lgs, i) et non ESTBLANC(contenu[#contenu])
            inserer(contenu, rogner(l))
            i += 1
            boucler
          finsi
          sortir
        fintantque
        el.blocs = BLOCS(contenu, decal + ligneel - 1)
        inserer(b.elements, el)
        tantque i <= n et ESTBLANC(lgs[i]) et i + 1 <= n et MARQUE_LISTE(lgs[i + 1]).ok et ;
                MARQUE_LISTE(lgs[i + 1]).indent = mk.indent
          i += 1
        fintantque
      fintantque
      inserer(res, b)
      boucler
    finsi
    si position("|", s) > 0 et i + 1 <= n et EST_SEP_TABLEAU(lgs[i + 1])
      locale b = BLOC("tableau", decal + i)
      locale sa = SEPARER_ATTRS(s)
      si sa.trouve
        b.attrs = LIRE_ATTRS(sa.attrs)
      finsi
      locale entete = {}
      pour chaque c dans CELLULES(sa.corps)
        inserer(entete, INLINES(c))
      suivant
      inserer(b.rangees, entete)
      pour chaque c dans CELLULES(lgs[i + 1])
        locale x = rogner(c)
        si commencepar(x, ":") et finitpar(x, ":")
          inserer(b.aligns, "center")
        sinonsi finitpar(x, ":")
          inserer(b.aligns, "right")
        sinon
          inserer(b.aligns, "left")
        finsi
      suivant
      i += 2
      tantque i <= n et non ESTBLANC(lgs[i]) et position("|", lgs[i]) > 0
        locale rangee = {}
        pour chaque c dans CELLULES(lgs[i])
          inserer(rangee, INLINES(c))
        suivant
        tantque #rangee < #entete
          inserer(rangee, {})
        fintantque
        inserer(b.rangees, rangee)
        i += 1
      fintantque
      inserer(res, b)
      boucler
    finsi
    && paragraphe
    locale para = {}
    locale depart = i
    tantque i <= n et non ESTBLANC(lgs[i])
      si #para > 0 et (DEBUTE_BLOC(lgs, i) ou ATTRS_SEULS(lgs[i]) <> nul)
        sortir
      finsi
      inserer(para, rognerg(lgs[i]))
      i += 1
    fintantque
    locale b = BLOC("para", decal + depart)
    locale sa = SEPARER_ATTRS(para[#para])
    si sa.trouve
      b.attrs = LIRE_ATTRS(sa.attrs)
      para[#para] = sa.corps
    finsi
    b.inlines = INLINES(joindre(para, car(10)))
    inserer(res, b)
  fintantque
retourner res

&&
&& Outils sur le texte d'une note
&&

&& Toutes les cibles [[cible]] ou [[cible|libellé]] hors des blocs de code.
fonction CIBLES_WIKI(txt)
  locale res = {}
  locale encode = faux
  pour chaque ligne dans LIGNES(txt)
    si CLOTURE(ligne).ok
      encode = non encode
      boucler
    finsi
    si encode
      boucler
    finsi
    locale p = 1
    tantque vrai
      locale d = TROUVER(ligne, "[[", p)
      si d = 0
        sortir
      finsi
      locale f = TROUVER(ligne, "]]", d + 2)
      si f = 0
        sortir
      finsi
      locale t = souschaine(ligne, d + 2, f - d - 2)
      locale pos_barre = position("|", t)
      si pos_barre > 0
        t = gauche(t, pos_barre - 1)
      finsi
      t = rogner(t)
      si t <> ""
        inserer(res, t)
      finsi
      p = f + 2
    fintantque
  suivant
retourner res

&& Premières lignes significatives d'une note, sans balisage.
fonction EXTRAIT(txt, maxi)
  si maxi = nul
    maxi = 280
  finsi
  locale parts = {}
  locale total = 0
  locale encode = faux
  pour chaque ligne dans LIGNES(txt)
    si CLOTURE(ligne).ok
      encode = non encode
      boucler
    finsi
    si encode ou ESTBLANC(ligne) ou NIVEAU_TITRE(ligne) = 1
      && le titre de niveau 1 est le titre de la note : il n'entre pas dans l'extrait
      boucler
    finsi
    locale l = rogner(SEPARER_ATTRS(ligne).corps)
    si ATTRS_SEULS(l) <> nul ou EST_FILET(l) ou EST_DIV_OUVRANTE(l) ou EST_DIV_FERMANTE(l) ou EST_SAUT(l)
      boucler
    finsi
    tantque commencepar(l, "#") ou commencepar(l, ">")
      l = rognerg(souschaine(l, 2))
    fintantque
    locale mk = MARQUE_LISTE(l)
    si mk.ok
      l = "• " + souschaine(l, mk.largeur + 1)
    finsi
    l = TEXTE_BRUT(INLINES(l))
    si l <> ""
      inserer(parts, l)
      total += #l + 1
    finsi
    si total >= maxi
      sortir
    finsi
  suivant
retourner COUPER(joindre(parts, " "), maxi)

&& Titre de niveau 1 en tête du texte (nul s'il n'y en a pas).
fonction TITRE_DU_TEXTE(txt)
  pour chaque ligne dans LIGNES(txt)
    si ESTBLANC(ligne)
      boucler
    finsi
    si NIVEAU_TITRE(ligne) = 1
      locale t = rogner(SEPARER_ATTRS(rogner(ligne)).corps)
      retourner rogner(souschaine(t, 2))
    finsi
    retourner nul
  suivant
retourner nul

&& Plan d'un texte : {libelle, ligne} pour chaque titre hors blocs de code (onglet Plan).
fonction PLAN_ITEMS(txt)
  locale r = {}
  locale lgs = LIGNES(txt)
  locale encode = faux
  pour i = 1 a #lgs
    si CLOTURE(lgs[i]).ok
      encode = non encode
    sinonsi non encode
      locale niv = NIVEAU_TITRE(lgs[i])
      si niv > 0
        locale t = rogner(SEPARER_ATTRS(rogner(lgs[i])).corps)
        locale puce = "· "
        si niv = 1
          puce = "■ "
        sinonsi niv = 2
          puce = "▸ "
        finsi
        inserer(r, {libelle = repliquer("    ", niv - 1) + puce + rogner(souschaine(t, niv + 1)), ligne = i})
      finsi
    finsi
  suivant
retourner r
