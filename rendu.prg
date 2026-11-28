&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : document mis en forme, commun à la consultation et à tous les exports.
&&
&& Les notes et le modèle deviennent un document dont chaque bloc porte son style résolu ;
&& la consultation, le PDF, le HTML, le RTF et le document LibreOffice lisent tous ce même
&& document : formats, étiquettes, balises et instructions { … } y sont respectés de la même
&& façon.
&&
&& Document : {projet, titre, date, sections}
&& Section  : {id, titre, format, profondeur, etiquettes, couleur, page, blocs}
&& Bloc     : {genre, niveau, marque, st, runs, rangees, aligns, stth, sttd, ligne}
&&            genre : title heading para quote li code hr table pagebreak meta
&& Run      : {texte, st, lien}  lien : « note:<id> », « absente:<titre> » ou une adresse.

procedure AJOUTER_RUN(runs, txt, st, lien)
  si txt = nul ou txt = ""
    retourner
  finsi
  si lien = nul
    lien = ""
  finsi
  locale t = sisinon(st.upper, majuscule(txt), txt)
  si #runs > 0
    locale dernier = runs[#runs]
    si dernier.lien = lien et STYLE_EGAL(dernier.st, st)
      dernier.texte = dernier.texte + t
      retourner
    finsi
  finsi
  inserer(runs, {texte = t, st = st, lien = lien})
retourner

&& rc : contexte de construction {p, t, fmt}
procedure RUNS_EN_LIGNE(rc, inls, st0, runs, lien)
  pour chaque nd dans inls
    locale g = nd.genre
    faire cas
    cas g = "texte"
      AJOUTER_RUN(runs, nd.texte, st0, lien)
    cas g = "saut"
      AJOUTER_RUN(runs, car(10), st0, lien)
    cas g = "code"
      AJOUTER_RUN(runs, nd.texte, RESOUDRE_STYLE(rc.t, rc.fmt, "code", nd.attrs, st0, vrai), lien)
    cas g = "gras"
      RUNS_EN_LIGNE(rc, nd.enfants, RESOUDRE_STYLE(rc.t, rc.fmt, "strong", nd.attrs, st0, vrai), runs, lien)
    cas g = "ital"
      RUNS_EN_LIGNE(rc, nd.enfants, RESOUDRE_STYLE(rc.t, rc.fmt, "em", nd.attrs, st0, vrai), runs, lien)
    cas g = "barre"
      RUNS_EN_LIGNE(rc, nd.enfants, RESOUDRE_STYLE(rc.t, rc.fmt, "strike", nd.attrs, st0, vrai), runs, lien)
    cas g = "span"
      RUNS_EN_LIGNE(rc, nd.enfants, RESOUDRE_STYLE(rc.t, rc.fmt, "", nd.attrs, st0, vrai), runs, lien)
    cas g = "lien"
      RUNS_EN_LIGNE(rc, nd.enfants, RESOUDRE_STYLE(rc.t, rc.fmt, "link", nd.attrs, st0, vrai), runs, nd.texte)
    cas g = "wiki"
      locale cible = TROUVER_PAR_TITRE(rc.p, nd.texte)
      locale st = RESOUDRE_STYLE(rc.t, rc.fmt, "wikilink", nd.attrs, st0, vrai)
      si cible = ""
        st.strike = faux
        st.color = "#b0483c"
        st.underline = vrai
        RUNS_EN_LIGNE(rc, nd.enfants, st, runs, "absente:" + nd.texte)
      sinon
        RUNS_EN_LIGNE(rc, nd.enfants, st, runs, "note:" + cible)
      finsi
    cas g = "image"
      locale st = RESOUDRE_STYLE(rc.t, rc.fmt, "image", nd.attrs, st0, vrai)
      locale alt = TEXTE_BRUT(nd.enfants)
      AJOUTER_RUN(runs, "[image : " + sisinon(alt <> "", alt, nd.texte) + "]", st, nd.texte)
    fincas
  suivant
retourner

procedure AVEC_PREFIXE(st, runs)
  si st.prefix <> ""
    locale ps = copier(st)
    ps.bold = vrai
    inserer(runs, {texte = st.prefix, st = ps, lien = ""}, 1)
  finsi
retourner

fonction STYLE_BLOC(rc, balise, attrs, extra)
  locale at = ATTRS_COPIE(extra)
  ATTRS_FUSION(at, attrs)
retourner RESOUDRE_STYLE(rc.t, rc.fmt, balise, at, STYLE_DEFAUT(), faux)

fonction RBLOC(genre, st, ligne)
retourner {genre = genre, niveau = 0, marque = "", st = st, runs = {}, rangees = {}, aligns = {}, stth = nul, sttd = nul, ligne = ligne}

procedure CONVERTIR(rc, liste_blocs, ctx, extra, prof, sortie)
  pour chaque bl dans liste_blocs
    locale g = bl.genre
    faire cas
    cas g = "titre"
      locale st = STYLE_BLOC(rc, "h" + bl.niveau, bl.attrs, extra)
      locale rb = RBLOC("heading", st, bl.ligne)
      rb.niveau = bl.niveau
      RUNS_EN_LIGNE(rc, bl.inlines, st, rb.runs, "")
      AVEC_PREFIXE(st, rb.runs)
      inserer(sortie, rb)
    cas g = "para" et IMAGE_SEULE(bl.inlines) <> nul
      && figure : paragraphe fait d'une seule image
      locale im = IMAGE_SEULE(bl.inlines)
      locale at = ATTRS_COPIE(im.attrs)
      ATTRS_FUSION(at, bl.attrs)
      locale st = STYLE_BLOC(rc, "image", at, extra)
      locale rb = RBLOC("image", st, bl.ligne)
      rb.src = CHEMIN_IMAGE(rc.p, im.texte)
      rb.alt = TEXTE_BRUT(im.enfants)
      rb.echelle = 0
      pour chaque pr dans at.props
        si pr[1] = "largeur" ou pr[1] = "width"
          rb.echelle = NOMBRE_OU(remplacertexte(pr[2], "%", ""), 0) / 100
        finsi
      suivant
      inserer(sortie, rb)
    cas g = "para"
      locale balise = sisinon(ctx <> "", ctx, "p")
      locale st = STYLE_BLOC(rc, balise, bl.attrs, extra)
      locale rb = RBLOC(sisinon(ctx = "quote", "quote", "para"), st, bl.ligne)
      RUNS_EN_LIGNE(rc, bl.inlines, st, rb.runs, "")
      AVEC_PREFIXE(st, rb.runs)
      inserer(sortie, rb)
    cas g = "citation"
      locale at = ATTRS_COPIE(extra)
      ATTRS_FUSION(at, bl.attrs)
      CONVERTIR(rc, bl.enfants, "quote", at, prof, sortie)
    cas g = "division"
      locale at = ATTRS_COPIE(extra)
      ATTRS_FUSION(at, bl.attrs)
      CONVERTIR(rc, bl.enfants, ctx, at, prof, sortie)
    cas g = "liste"
      locale numero = bl.debut
      pour chaque el dans bl.elements
        locale balise = sisinon(el.tache >= 0, "task", "li")
        locale ia = ATTRS_COPIE(bl.attrs)
        ATTRS_FUSION(ia, el.attrs)
        locale st = STYLE_BLOC(rc, balise, ia, extra)
        st.indent = st.indent + prof * 16
        locale marque = ""
        faire cas
        cas el.tache = 0
          marque = "☐"
        cas el.tache = 1
          marque = "☑"
        cas bl.ordonnee
          marque = chaine(numero) + "."
        autrement
          marque = sisinon(prof % 2 = 0, "•", "◦")
        fincas
        numero += 1
        locale premier = vrai
        pour chaque sb dans el.blocs
          si sb.genre = "para" et premier
            locale rb = RBLOC("li", st, sb.ligne)
            rb.niveau = prof
            rb.marque = marque
            locale rs = st
            si el.tache = 1
              rs = copier(st)
              rs.strike = vrai
              rs.color = "#888888"
            finsi
            RUNS_EN_LIGNE(rc, sb.inlines, rs, rb.runs, "")
            AVEC_PREFIXE(st, rb.runs)
            inserer(sortie, rb)
            premier = faux
          sinonsi sb.genre = "para"
            locale rb = RBLOC("li", st, sb.ligne)
            rb.niveau = prof
            RUNS_EN_LIGNE(rc, sb.inlines, st, rb.runs, "")
            inserer(sortie, rb)
          sinonsi sb.genre = "liste"
            si premier
              locale rb = RBLOC("li", st, sb.ligne)
              rb.niveau = prof
              rb.marque = marque
              inserer(sortie, rb)
              premier = faux
            finsi
            CONVERTIR(rc, {sb}, ctx, extra, prof + 1, sortie)
          sinon
            CONVERTIR(rc, {sb}, ctx, extra, prof + 1, sortie)
          finsi
        suivant
        si premier
          locale rb = RBLOC("li", st, bl.ligne)
          rb.niveau = prof
          rb.marque = marque
          inserer(sortie, rb)
        finsi
      suivant
    cas g = "code"
      locale st = STYLE_BLOC(rc, "codeblock", bl.attrs, extra)
      locale rb = RBLOC("code", st, bl.ligne)
      inserer(rb.runs, {texte = bl.code, st = st, lien = ""})
      inserer(sortie, rb)
    cas g = "filet"
      inserer(sortie, RBLOC("hr", STYLE_BLOC(rc, "hr", bl.attrs, extra), bl.ligne))
    cas g = "saut"
      inserer(sortie, RBLOC("pagebreak", STYLE_DEFAUT(), bl.ligne))
    cas g = "tableau"
      locale st = STYLE_BLOC(rc, "table", bl.attrs, extra)
      locale rb = RBLOC("table", st, bl.ligne)
      rb.aligns = bl.aligns
      rb.stth = RESOUDRE_STYLE(rc.t, rc.fmt, "th", nul, st, faux)
      rb.sttd = RESOUDRE_STYLE(rc.t, rc.fmt, "td", nul, st, faux)
      pour r = 1 a #bl.rangees
        locale cels = {}
        pour chaque cel dans bl.rangees[r]
          locale runs = {}
          RUNS_EN_LIGNE(rc, cel, sisinon(r = 1, rb.stth, rb.sttd), runs, "")
          inserer(cels, runs)
        suivant
        inserer(rb.rangees, cels)
      suivant
      inserer(sortie, rb)
    fincas
  suivant
retourner

&&
&& Cache des sections (consultation) : une note dont le texte, le titre, le format, les
&& étiquettes, la profondeur et les rétroliens n'ont pas changé n'est pas réanalysée ; le
&& contexte (modèle, format global, titres des notes, dossier) invalide tout le cache.
&& Actif seulement pendant ACTUALISER_CONSULTATION (cache_sec <> nul) : les exports
&& construisent toujours un document neuf.
&&

fonction CONTEXTE_RENDU(p)
  locale parts = {MODELE_VERS_TEXTE(MODELE(p)), p.formatglobal, p.dossier, p.titre, p.principale, p.lexique}
  pour chaque id, n dans p.notes
    inserer(parts, id + "=" + n.titre)
  suivant
retourner joindre(parts, car(1))

&& Rétroliens de la note id, calculés une fois par document (table remise à nul au début
&& de chaque construction) : évite de relire tous les textes pour chaque section.
fonction RETRO_DE(p, id)
  globale retro_table
  si retro_table = nul
    retro_table = {}
    pour chaque l dans LIENS(p)
      si retro_table[l.vers] = nul
        retro_table[l.vers] = {}
      finsi
      si INDICE(retro_table[l.vers], l.de) = 0
        inserer(retro_table[l.vers], l.de)
      finsi
    suivant
  finsi
  locale r = retro_table[id]
  si r = nul
    retourner {}
  finsi
retourner r

fonction CONSTRUIRE_SECTION(p, id, prof, avecmeta)
  globale cache_sec
  si cache_sec = nul
    retourner CONSTRUIRE_SECTION_BRUTE(p, id, prof, avecmeta)
  finsi
  locale n = p.notes[id]
  locale retro = ""
  si avecmeta
    retro = joindre(RETRO_DE(p, id), ",")
  finsi
  locale cle = n.texte + car(1) + n.titre + car(1) + FORMAT_EFFECTIF(p, id) + car(1) + joindre(n.etiquettes, ",") + ;
               car(1) + prof + car(1) + avecmeta + car(1) + retro
  locale k = id + "|" + prof + "|" + avecmeta
  locale c = cache_sec.sections[k]
  si c <> nul et c.cle = cle
    retourner c.sec
  finsi
  locale sec = CONSTRUIRE_SECTION_BRUTE(p, id, prof, avecmeta)
  cache_sec.sections[k] = {cle = cle, sec = sec}
  cache_sec.manques += 1
retourner sec

fonction CONSTRUIRE_SECTION_BRUTE(p, id, prof, avecmeta)
  locale n = p.notes[id]
  locale t = MODELE(p)
  locale f = FORMAT_EFFECTIF(p, id)
  locale sec = {id = id, titre = n.titre, format = f, profondeur = prof, etiquettes = n.etiquettes, ;
                couleur = COULEUR_ETIQUETTE(p, id), page = RESOUDRE_PAGE(t, f), blocs = {}}
  locale rc = {p = p, t = t, fmt = f}
  locale ast = MARKDOWN(n.texte)
  locale vide_ = ATTRS_VIDES()
  && titre automatique, sauf si la note commence par un titre de niveau 1
  si #ast > 0 et ast[1].genre = "titre" et ast[1].niveau = 1
    locale st = STYLE_BLOC(rc, "title", ast[1].attrs, vide_)
    si prof > 0
      st.size = max(st.size * (1 - 0.1 * min(prof, 3)), 12)
    finsi
    locale rb = RBLOC("title", st, 1)
    rb.niveau = prof
    RUNS_EN_LIGNE(rc, ast[1].inlines, st, rb.runs, "")
    si #rb.runs = 0
      AJOUTER_RUN(rb.runs, TEXTE_BRUT(ast[1].inlines), st, "")
    finsi
    inserer(sec.blocs, rb)
    retirer(ast, 1)
  sinon
    locale st = STYLE_BLOC(rc, "title", vide_, vide_)
    si prof > 0
      st.size = max(st.size * (1 - 0.1 * min(prof, 3)), 12)
    finsi
    locale rb = RBLOC("title", st, 0)
    rb.niveau = prof
    AJOUTER_RUN(rb.runs, n.titre, st, "")
    inserer(sec.blocs, rb)
  finsi
  CONVERTIR(rc, ast, "", vide_, 0, sec.blocs)
  si avecmeta
    locale retro = RETRO_DE(p, id)
    si #retro > 0
      locale st = STYLE_BLOC(rc, "p", vide_, vide_)
      st.size = max(st.size - 2, 7)
      st.italic = vrai
      st.color = "#8a8f98"
      st.before = 10
      st.align = "left"
      st.bg = ""
      st.frame = ""
      st.prefix = ""
      locale rb = RBLOC("meta", st, 0)
      AJOUTER_RUN(rb.runs, "Référencée par : ", st, "")
      pour k = 1 a #retro
        si k > 1
          AJOUTER_RUN(rb.runs, ", ", st, "")
        finsi
        locale ls = copier(st)
        ls.color = "#0f7b6c"
        ls.underline = vrai
        AJOUTER_RUN(rb.runs, p.notes[retro[k]].titre, ls, "note:" + retro[k])
      suivant
      inserer(sec.blocs, rb)
    finsi
  finsi
retourner sec

&& Document : racine "" = tout le projet dans l'ordre de l'arbre ; sinon la note (et ses
&& sous-notes si avecenfants).
fonction CONSTRUIRE_DOC(p, racine_id, avecenfants, avecmeta)
  globale retro_table
  retro_table = nul
  locale doc = {projet = p.titre, titre = p.titre, date = DATE_FR(), sections = {}}
  locale ids = {}
  si racine_id = ""
    pour chaque id dans PREORDRE(p)
      inserer(ids, {id, PROFONDEUR(p, id)})
    suivant
  sinon
    inserer(ids, {racine_id, 0})
    si avecenfants
      locale d0 = PROFONDEUR(p, racine_id)
      pour chaque d dans DESCENDANTS(p, racine_id)
        inserer(ids, {d, PROFONDEUR(p, d) - d0})
      suivant
    finsi
    doc.titre = p.notes[racine_id].titre
  finsi
  pour chaque x dans ids
    si x[1] = p.lexique et racine_id <> x[1]
      boucler
    finsi
    inserer(doc.sections, CONSTRUIRE_SECTION(p, x[1], x[2], avecmeta))
  suivant
retourner doc

&& Tout le projet en un document : la note principale et sa branche d'abord, puis les autres
&& notes dans l'ordre de l'arbre (la note lexique est laissée de côté).
fonction CONSTRUIRE_DOC_PROJET(p, avecmeta)
  globale retro_table
  retro_table = nul
  si p.principale = "" ou p.notes[p.principale] = nul
    retourner CONSTRUIRE_DOC(p, "", vrai, avecmeta)
  finsi
  locale doc = {projet = p.titre, titre = p.notes[p.principale].titre, date = DATE_FR(), sections = {}}
  locale ids = {{p.principale, 0}}
  locale d0 = PROFONDEUR(p, p.principale)
  pour chaque d dans DESCENDANTS(p, p.principale)
    inserer(ids, {d, PROFONDEUR(p, d) - d0})
  suivant
  pour chaque id dans PREORDRE(p)
    si id = p.principale ou EST_ANCETRE(p, p.principale, id) ou id = p.lexique
      boucler
    finsi
    inserer(ids, {id, PROFONDEUR(p, id)})
  suivant
  pour chaque x dans ids
    inserer(doc.sections, CONSTRUIRE_SECTION(p, x[1], x[2], avecmeta))
  suivant
retourner doc

&& Le nœud image si les éléments en ligne ne contiennent qu'une image (et des blancs).
fonction IMAGE_SEULE(inls)
  locale im = nul
  pour chaque nd dans inls
    si nd.genre = "image" et im = nul
      im = nd
    sinonsi nd.genre <> "texte" ou rogner(nd.texte) <> ""
      retourner nul
    finsi
  suivant
retourner im

&& Chemin d'une image : absolu, ou relatif au dossier du projet ; nul pour une adresse web.
fonction CHEMIN_IMAGE(p, src)
  si commencepar(src, "http://") ou commencepar(src, "https://") ou commencepar(src, "data:")
    retourner nul
  finsi
  si commencepar(src, "/") ou (#src > 2 et souschaine(src, 2, 1) = ":")
    retourner src
  finsi
retourner fichier.joindre(p.dossier, src)

fonction TEXTE_RUNS(runs)
  locale r = {}
  pour chaque x dans runs
    inserer(r, x.texte)
  suivant
retourner joindre(r, "")
