&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : onglet ◉ Consultation — le document mis en page, page par page.
&&
&& Les pages affichées sont celles du PDF (même moteur, mêmes polices) : en-têtes et pieds
&& numérotés, fonds, formats, étiquettes, balises et instructions { … }. Les liens sont
&& cliquables : [[note]] (navigation), note absente (proposition de la créer), adresse web
&& (navigateur). Molette : défilement ; glisser une page : défilement ; − / ＋ : zoom.

fonction PORTEES()
retourner {"Document du projet", "Note courante", "Note courante et ses sous-notes"}

procedure CONSTRUIRE_CONSULTATION(page)
  globale toile, cportee, lblcons, zoom_cons, consultation_info, consultation_doc
  locale b = page:ajouter(ui.rangee())
  b.ancrage = "haut"
  b.marge = 3
  b.espacement = 2
  b:ajouter(ui.etiquette("Afficher"))
  cportee = b:ajouter(ui.combo())
  pour chaque x dans PORTEES()
    cportee:ajouter(x)
  suivant
  cportee:selectionner(1)
  cportee.largeurfixe = 260
  cportee.surselection = @PORTEE_CHANGEE
  ESPACE_BARRE(b)
  OUTIL(b, "−", @CONS_ZOOM_MOINS, "Réduire")
  OUTIL(b, "+", @CONS_ZOOM_PLUS, "Agrandir")
  OUTIL(b, "⤢ Ajuster", @CONS_AJUSTER, "Pages à la largeur de la vue")
  ESPACE_BARRE(b)
  OUTIL(b, "⟳ Actualiser", @CONS_ACTUALISER, "Recalculer la mise en page (F5)")
  OUTIL(b, "✎ Éditer", @CONS_EDITER, "Revenir à la conception de la note courante")
  OUTIL(b, "⇩ PDF", @CMD_PDF_RAPIDE, "Exporter le projet en PDF : ces mêmes pages")
  ESPACE_BARRE(b)
  lblcons = b:ajouter(ui.etiquette(""))
  lblcons.couleur = "#6B7280"
  toile = page:ajouter(ui.toile{mode = "galerie"})
  toile.ancrage = "centre"
  toile.surselection = @CONS_CLIC
  zoom_cons = 0
  consultation_info = ""
  consultation_doc = nul
retourner

procedure PORTEE_CHANGEE(ev)
  si non maj_ui
    ACTUALISER_CONSULTATION(vrai)
  finsi
retourner

procedure CONS_ACTUALISER(ev)
  SYNCHRONISER()
  ACTUALISER_CONSULTATION_EX(vrai, vrai)
retourner

procedure CONS_EDITER(ev)
  vues.valeur = 1
  ed:focus()
retourner

procedure CONS_ZOOM_PLUS(ev)
  CONS_ZOOM(1.15)
retourner

procedure CONS_ZOOM_MOINS(ev)
  CONS_ZOOM(1 / 1.15)
retourner

procedure CONS_ZOOM(f)
  locale z = toile:zoom()
  toile:zoom(max(20, min(400, z * f)))
  lblcons.libelle = consultation_info + " · " + arrondi(toile:zoom()) + " %"
retourner

procedure CONS_AJUSTER(ev)
  toile:ajuster()
  lblcons.libelle = consultation_info
retourner

&& Recalcule la mise en page de la portée choisie et l'affiche ; se place sur la note courante.
&& Rapide en cas d'aller-retour : les notes inchangées ne sont pas réanalysées (cache des
&& sections, rendu.prg), leurs paragraphes ne sont pas redécoupés (lignes mémorisées sur les
&& blocs, pages.prg) et, si rien n'a changé, les pages affichées sont gardées telles quelles.
&& force : vide les caches (⟳ Actualiser, F5 : images modifiées sur le disque, par exemple).
procedure ACTUALISER_CONSULTATION(vers_courante)
  ACTUALISER_CONSULTATION_EX(vers_courante, faux)
retourner

procedure ACTUALISER_CONSULTATION_EX(vers_courante, force)
  globale consultation_info, consultation_doc, cache_sec, cache_consult, signature_consult
  si projet = nul
    retourner
  finsi
  locale t0 = systeme.horloge()
  locale k = cportee:selection()
  locale ctx = CONTEXTE_RENDU(projet)
  si force ou cache_consult = nul ou cache_consult.ctx <> ctx ou cache_consult.dossier <> projet.dossier
    cache_consult = {ctx = ctx, dossier = projet.dossier, sections = {}, manques = 0}
    signature_consult = ""
  finsi
  cache_consult.manques = 0
  cache_sec = cache_consult
  locale doc = nul
  essayer
    si k = 2 et courant <> ""
      doc = CONSTRUIRE_DOC(projet, courant, faux, vrai)
    sinonsi k = 3 et courant <> ""
      doc = CONSTRUIRE_DOC(projet, courant, vrai, vrai)
    sinon
      doc = CONSTRUIRE_DOC_PROJET(projet, vrai)
    finsi
  capturer e
    cache_sec = nul
    cache_consult = nul
    STATUT("Consultation impossible : " + e)
    retourner
  finessayer
  cache_sec = nul
  && signature du document : portée, note de départ et suite des sections
  locale ids = {}
  pour chaque sec dans doc.sections
    inserer(ids, sec.id + ":" + sec.profondeur)
  suivant
  locale sig = k + "|" + sisinon(k = 1, "", courant) + "|" + joindre(ids, ",")
  si cache_consult.manques = 0 et sig = signature_consult et consultation_doc <> nul
    && rien n'a changé : les pages affichées restent valables
    lblcons.libelle = consultation_info
  sinon
    locale mp = METTRE_EN_PAGE(doc)
    consultation_doc = mp
    toile:chargersvg(SVG_APERCU(mp))
    signature_consult = sig
    consultation_info = #mp.pages + " p. · " + arrondi((systeme.horloge() - t0) * 1000) + " ms"
    lblcons.libelle = consultation_info
  finsi
  si vers_courante et courant <> ""
    CONSULTATION_VERS_CURSEUR(courant)
  finsi
  STATUT("Consultation : " + doc.titre + " — " + #doc.sections + " note(s), " + #consultation_doc.pages + " pages (" + ;
         arrondi((systeme.horloge() - t0) * 1000) + " ms)")
retourner

&& Place la vue sur la page qui contient la ligne du curseur de l'éditeur (dernier bloc
&& commençant avant ou sur cette ligne) ; à défaut, sur le début de la note.
procedure CONSULTATION_VERS_CURSEUR(id)
  si consultation_doc = nul
    retourner
  finsi
  globale ligne_curseur, note_curseur
  && position actuelle du curseur de l'éditeur (la note courante est l'onglet actif)
  si note_uid[id] <> nul
    essayer
      ligne_curseur = ed:curseur().ligne
      note_curseur = id
    capturer e
    finessayer
  finsi
  locale lp = consultation_doc.lignes[id]
  si note_curseur = id et ligne_curseur <> nul et lp <> nul et #lp > 0
    locale cible = nul
    && le bloc qui commence le plus près avant le curseur (les blocs ajoutés, comme
    && « Référencée par », ont la ligne 0 et sont ignorés)
    pour chaque pb dans lp
      si pb.ligne > 0 et pb.ligne <= ligne_curseur et (cible = nul ou pb.ligne >= cible.ligne)
        cible = pb
      finsi
    suivant
    si cible <> nul
      essayer
        && un peu de marge au-dessus du bloc
        toile:montrer("haut-page-" + cible.page, max(0, cible.y - 40))
        retourner
      capturer e
      finessayer
    finsi
  finsi
  CONSULTATION_VERS_NOTE(id)
retourner

procedure CONSULTATION_VERS_NOTE(id)
  si consultation_doc = nul ou consultation_doc.ancres[id] = nul
    retourner
  finsi
  essayer
    toile:montrer("note-" + id)
  capturer e
  finessayer
retourner

&& Clic sur une zone active : « note:<id> », « absente:<titre> » ou une adresse.
procedure CONS_CLIC(ev)
  locale l = ev.texte
  si l = nul ou l = ""
    retourner
  finsi
  faire cas
  cas commencepar(l, "note:")
    locale id = souschaine(l, 6)
    ALLER_NOTE(id, "consultation")
    si cportee:selection() = 1
      CONSULTATION_VERS_NOTE(id)
    sinon
      ACTUALISER_CONSULTATION(vrai)
    finsi
  cas commencepar(l, "absente:")
    CREER_DEPUIS_LIEN(souschaine(l, 9))
  cas commencepar(l, "http") ou commencepar(l, "mailto:")
    OUVRIR_URL(l)
  fincas
retourner
