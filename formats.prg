&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : onglet ¶ Formats — modèles, formats, balises, étiquettes et application.
&&
&& Le modèle intégré « Classique » est en lecture seule : toute modification propose de le
&& cloner. Dans la grille des balises, une cellule vide hérite du format par défaut du
&& modèle. Les modèles clonés sont enregistrés dans templates/*.json (avec le projet).

fonction COLONNES_BALISES()
  && {nom de colonne, clé de style, titre, genre, largeur}
retourner {{"font", "font", "Police", "combo", 80}, {"size", "size", "Taille", "texte", 54}, {"bold", "bold", "G", "case", 40}, ;
           {"italic", "italic", "I", "case", 40}, {"underline", "underline", "S", "case", 40}, {"color", "color", "Couleur", "texte", 74}, ;
           {"bg", "bg", "Fond", "texte", 74}, {"align", "align", "Align.", "combo", 76}, {"before", "before", "Avant", "texte", 50}, ;
           {"after", "after", "Après", "texte", 50}, {"indent", "indent", "Retrait", "texte", 54}, {"frame", "frame", "Cadre", "combo", 70}, ;
           {"border", "border", "Bordure", "texte", 74}, {"prefix", "prefix", "Préfixe", "texte", 110}}

procedure CONSTRUIRE_FORMATS(page)
  globale fmodele, fformat, flblformat, fpapier, forient, fmarges, fent, fpied, ffond, gbal, getq, flblcible, fpol, fetiq, ;
          fmt_nom, fmt_cible, bal_ligne, etq_ligne
  fmt_nom = ""
  fmt_cible = ""
  bal_ligne = 0
  etq_ligne = 0
  locale pan = page:ajouter(ui.panneau{disposition = "vertical", defilement = "vertical"})
  pan.ancrage = "centre"
  pan.espacement = 6
  && modèle
  locale c1 = pan:ajouter(ui.cadre("Modèle du projet", "horizontal"))
  fmodele = c1:ajouter(ui.combo())
  fmodele.largeurfixe = 260
  fmodele.surselection = @FMT_MODELE_CHOIX
  OUTIL(c1, "Cloner…", @FMT_CLONER, "Copier le modèle sous un nouveau nom (modifiable)")
  OUTIL(c1, "Renommer…", @FMT_RENOMMER_MODELE, "Renommer le modèle (copies seulement)")
  OUTIL(c1, "Supprimer", @FMT_SUPPRIMER_MODELE, "Supprimer le modèle (copies seulement)")
  OUTIL(c1, "Importer…", @FMT_IMPORTER, "Importer un modèle (.json) d'un autre projet")
  OUTIL(c1, "Exporter…", @FMT_EXPORTER, "Enregistrer le modèle dans un fichier .json")
  && format
  locale c2 = pan:ajouter(ui.cadre("Format", "horizontal"))
  fformat = c2:ajouter(ui.combo())
  fformat.largeurfixe = 260
  fformat.surselection = @FMT_FORMAT_CHOIX
  OUTIL(c2, "Nouveau…", @FMT_NOUVEAU, "Nouveau format vide : il hérite du format par défaut")
  OUTIL(c2, "Dupliquer…", @FMT_DUPLIQUER, "Copie du format affiché")
  OUTIL(c2, "Par défaut", @FMT_DEFAUT, "Faire du format affiché le format de base du modèle")
  OUTIL(c2, "Supprimer", @FMT_SUPPRIMER, "Supprimer le format (les notes qui l'utilisent héritent)")
  flblformat = c2:ajouter(ui.etiquette(""))
  flblformat.couleur = "#6B7280"
  && page
  locale c3 = pan:ajouter(ui.cadre("Page, en-tête et pied de page", "vertical"))
  locale g3 = c3:ajouter(ui.conteneur("grille", 6))
  g3:ajouter(ui.etiquette("Papier"))
  fpapier = g3:ajouter(ui.combo())
  pour chaque x dans PAPIERS()
    fpapier:ajouter(x)
  suivant
  g3:ajouter(ui.etiquette("Orientation"))
  forient = g3:ajouter(ui.combo("Portrait", "Paysage"))
  g3:ajouter(ui.etiquette("Fond de page"))
  ffond = g3:ajouter(ui.saisie{indication = "#fffbea (vide : blanc)"})
  fmarges = {}
  pour chaque x dans {{"haut", "Marge haut (mm)"}, {"bas", "Marge bas"}, {"gauche", "Marge gauche"}, {"droite", "Marge droite"}}
    g3:ajouter(ui.etiquette(x[2]))
    fmarges[x[1]] = g3:ajouter(ui.saisie(""))
    fmarges[x[1]].largeurfixe = 80
  suivant
  g3:ajouter(ui.etiquette("En-tête"))
  fent = g3:ajouter(ui.saisie{indication = "{project} — {title}"})
  g3:ajouter(ui.etiquette("Pied de page"))
  fpied = g3:ajouter(ui.saisie{indication = "{page} / {pages}"})
  locale r3 = c3:ajouter(ui.rangee())
  OUTIL(r3, "Appliquer la page", @FMT_APPLIQUER_PAGE, "Enregistrer papier, orientation, marges, en-tête, pied et fond du format")
  OUTIL(r3, "Couleur du fond…", @FMT_COULEUR_FOND, "Choisir la couleur du fond de page")
  locale aide3 = r3:ajouter(ui.etiquette("Champs : {project} {title} {page} {pages} {date}"))
  aide3.couleur = "#6B7280"
  && balises
  locale c4 = pan:ajouter(ui.cadre("Balises — cellule vide : valeur héritée du format par défaut", "vertical"))
  gbal = c4:ajouter(ui.grille())
  gbal.hauteurfixe = 380
  gbal:ajoutercolonne{nom = "balise", titre = "Balise", largeur = 96}
  pour chaque col dans COLONNES_BALISES()
    faire cas
    cas col[1] = "font"
      gbal:ajoutercolonne{nom = col[1], titre = col[3], genre = "combo", largeur = col[5], choix = {"", "Serif", "Sans", "Mono"}}
    cas col[1] = "align"
      gbal:ajoutercolonne{nom = col[1], titre = col[3], genre = "combo", largeur = col[5], choix = {"", "left", "center", "right", "justify"}}
    cas col[1] = "frame"
      gbal:ajoutercolonne{nom = col[1], titre = col[3], genre = "combo", largeur = col[5], choix = {"", "left", "box", "bottom", "top"}}
    cas col[4] = "case"
      gbal:ajoutercolonne{nom = col[1], titre = col[3], genre = "case", largeur = col[5]}
    autrement
      gbal:ajoutercolonne{nom = col[1], titre = col[3], largeur = col[5]}
    fincas
  suivant
  gbal:ajoutercolonne{nom = "autres", titre = "Autres { }", largeur = 170}
  gbal:fixermodifiable(vrai)
  gbal.surchangement = @BALISES_MODIF
  gbal.surselection = @BALISE_LIGNE
  locale r4 = c4:ajouter(ui.rangee())
  OUTIL(r4, "Couleur…", @FMT_COULEUR_BALISE, "Couleur du texte de la balise sélectionnée")
  OUTIL(r4, "Fond…", @FMT_FOND_BALISE, "Couleur de fond de la balise sélectionnée")
  OUTIL(r4, "Police…", @FMT_POLICE_BALISE, "Police, taille, gras et italique de la balise sélectionnée")
  OUTIL(r4, "Nouvelle balise…", @FMT_NOUVELLE_BALISE, "Balise personnalisée, utilisable par {.nom}, [texte]{.nom} ou ::: nom")
  OUTIL(r4, "Supprimer la balise", @FMT_SUPPRIMER_BALISE, "Retirer une balise personnalisée du modèle")
  && étiquettes
  locale c5 = pan:ajouter(ui.cadre("Étiquettes — couleur et format associé", "vertical"))
  getq = c5:ajouter(ui.grille())
  getq.hauteurfixe = 170
  getq:ajoutercolonne{nom = "nom", titre = "Étiquette", largeur = 170}
  getq:ajoutercolonne{nom = "couleur", titre = "Couleur", largeur = 90}
  getq:ajoutercolonne{nom = "format", titre = "Format associé", largeur = 180}
  getq:fixermodifiable(vrai)
  getq.surchangement = @ETIQ_MODIF
  getq.surselection = @ETIQ_LIGNE
  locale r5 = c5:ajouter(ui.rangee())
  OUTIL(r5, "Nouvelle étiquette…", @FMT_NOUVELLE_ETIQ, "Déclarer une étiquette (couleur, format associé)")
  OUTIL(r5, "Couleur…", @FMT_COULEUR_ETIQ, "Couleur de l'étiquette sélectionnée")
  OUTIL(r5, "Format associé…", @FMT_FORMAT_ETIQ, "Choisir le format associé à l'étiquette sélectionnée")
  OUTIL(r5, "Supprimer l'étiquette", @FMT_SUPPRIMER_ETIQ, "Retirer l'étiquette du modèle (les notes la gardent)")
  && application
  locale c6 = pan:ajouter(ui.cadre("Application du format", "vertical"))
  flblcible = c6:ajouter(ui.etiquette(""))
  locale r6 = c6:ajouter(ui.rangee())
  OUTIL(r6, "Cible = note courante", @FMT_CIBLE_NOTE, "Appliquer à la note sélectionnée dans l'arbre")
  OUTIL(r6, "Cible = projet (global)", @FMT_CIBLE_PROJET, "Mise en forme globale : toutes les notes sans autre format")
  locale r7 = c6:ajouter(ui.rangee())
  r7:ajouter(ui.etiquette("Politique"))
  fpol = r7:ajouter(ui.combo())
  pour chaque x dans POLITIQUES()
    fpol:ajouter(x)
  suivant
  fpol:selectionner(1)
  fpol.largeurfixe = 330
  r7:ajouter(ui.etiquette("Étiquette"))
  fetiq = r7:ajouter(ui.combo())
  fetiq.largeurfixe = 170
  locale r8 = c6:ajouter(ui.rangee())
  OUTIL(r8, "✔ Appliquer le format", @FMT_APPLIQUER, "Appliquer le format affiché à la cible selon la politique")
  OUTIL(r8, "Retirer (hériter)", @FMT_RETIRER, "Effacer le format propre de la cible : elle hérite de son parent")
retourner

&& Remplit l'onglet pour le modèle et le format affichés.
procedure FORMATS_RAFRAICHIR
  globale fmt_nom, maj_ui
  si projet = nul
    retourner
  finsi
  maj_ui = vrai
  locale t = MODELE(projet)
  fmodele:vider()
  pour i = 1 a #projet.modeles
    fmodele:ajouter(projet.modeles[i].nom + sisinon(projet.modeles[i].integre, "  (intégré, lecture seule)", ""))
    si projet.modeles[i].nom = t.nom
      fmodele:selectionner(i)
    finsi
  suivant
  si TROUVER_FORMAT(t, fmt_nom) = 0
    fmt_nom = t.formatdefaut
  finsi
  fformat:vider()
  pour i = 1 a #t.formats
    fformat:ajouter(t.formats[i].nom + sisinon(t.formats[i].nom = t.formatdefaut, "  (défaut)", ""))
    si EGAL_I(t.formats[i].nom, fmt_nom)
      fformat:selectionner(i)
    finsi
  suivant
  flblformat.libelle = sisinon(t.integre, "Modèle intégré en lecture seule : clonez-le pour le modifier.", ;
                               sisinon(fmt_nom = t.formatdefaut, "Format par défaut : il fournit les valeurs de base.", ;
                                       "Cellules vides = valeurs héritées de « " + t.formatdefaut + " »."))
  locale f = t.formats[TROUVER_FORMAT(t, fmt_nom)]
  && page (valeurs propres au format ; vides : héritées)
  locale pg = RESOUDRE_PAGE(t, fmt_nom)
  pour i = 1 a #PAPIERS()
    si EGAL_I(PAPIERS()[i], pg.papier)
      fpapier:selectionner(i)
    finsi
  suivant
  forient:selectionner(sisinon(pg.paysage, 2, 1))
  fmarges["haut"].valeur = chaine(pg.haut)
  fmarges["bas"].valeur = chaine(pg.bas)
  fmarges["gauche"].valeur = chaine(pg.gauche)
  fmarges["droite"].valeur = chaine(pg.droite)
  fent.valeur = pg.entete
  fpied.valeur = pg.pied
  ffond.valeur = pg.fond
  && balises
  gbal:vider()
  pour chaque bal dans TOUTES_BALISES(t)
    locale pr = f.tags[bal]
    si pr = nul
      pr = {}
    finsi
    locale ligne = {bal}
    pour chaque col dans COLONNES_BALISES()
      locale v = pr[col[2]]
      si col[4] = "case"
        inserer(ligne, sisinon(v <> nul et VRAI_TEXTE(v), "1", "0"))
      sinon
        inserer(ligne, sisinon(v = nul, "", chaine(v)))
      finsi
    suivant
    inserer(ligne, AUTRES_PROPS(pr))
    gbal:ajouterligne(ligne[1], ligne[2], ligne[3], ligne[4], ligne[5], ligne[6], ligne[7], ligne[8], ligne[9], ligne[10], ;
                      ligne[11], ligne[12], ligne[13], ligne[14], ligne[15], ligne[16])
  suivant
  && étiquettes
  getq:vider()
  pour chaque l dans t.etiquettes
    getq:ajouterligne(l.nom, l.couleur, l.format)
  suivant
  fetiq:vider()
  fetiq:ajouter("")
  pour chaque e dans TOUTES_ETIQUETTES(projet)
    fetiq:ajouter(e)
  suivant
  fetiq:selectionner(1)
  CIBLE_AFFICHER()
  maj_ui = faux
retourner

&& Propriétés qui n'ont pas de colonne : « line: 1.5; upper; break ».
fonction AUTRES_PROPS(pr)
  locale cols = {}
  pour chaque col dans COLONNES_BALISES()
    cols[col[2]] = vrai
  suivant
  locale r = {}
  pour chaque k, v dans pr
    si cols[k] = nul
      si VRAI_TEXTE(v) et (k = "upper" ou k = "strike" ou k = "break")
        inserer(r, k)
      sinon
        inserer(r, k + ": " + v)
      finsi
    finsi
  suivant
retourner joindre(r, "; ")

&& Le modèle courant s'il est modifiable ; sinon propose de cloner le modèle intégré.
fonction MODELE_MODIFIABLE()
  locale t = MODELE(projet)
  si non t.integre
    retourner t
  finsi
  si non ui.confirmer("Le modèle « " + t.nom + " » est le modèle intégré, en lecture seule." + car(10) + ;
                      "Le cloner pour pouvoir le modifier ?", "question")
    retourner nul
  finsi
  locale nom = ui.demander("Nom du nouveau modèle :", t.nom + " (copie)")
  si nom = nul ou rogner(nom) = ""
    retourner nul
  finsi
  si INDICE_MODELE(projet, rogner(nom)) > 0
    ui.alerte("Un modèle porte déjà ce nom.", "attention")
    retourner nul
  finsi
  locale c = CLONER_MODELE(t, rogner(nom))
  inserer(projet.modeles, c)
  projet.modele = c.nom
  MARQUER_SALE()
  STATUT("Modèle « " + c.nom + " » créé et utilisé par le projet.")
retourner c

procedure APRES_FORMAT
  MARQUER_SALE()
  FORMATS_RAFRAICHIR()
  ARBRE_NOTES()
  BANDEAU_NOTE()
  INFOS_NOTE()
retourner

&&
&& Modèles
&&

procedure FMT_MODELE_CHOIX(ev)
  si maj_ui
    retourner
  finsi
  locale k = fmodele:selection()
  si k >= 1 et k <= #projet.modeles
    projet.modele = projet.modeles[k].nom
    APRES_FORMAT()
    STATUT("Modèle du projet : " + projet.modele)
  finsi
retourner

procedure FMT_CLONER(ev)
  locale t = MODELE(projet)
  locale nom = ui.demander("Nom du nouveau modèle (clone de « " + t.nom + " ») :", t.nom + " (copie)")
  si nom = nul ou rogner(nom) = ""
    retourner
  finsi
  si INDICE_MODELE(projet, rogner(nom)) > 0
    ui.alerte("Un modèle porte déjà ce nom.", "attention")
    retourner
  finsi
  locale c = CLONER_MODELE(t, rogner(nom))
  inserer(projet.modeles, c)
  projet.modele = c.nom
  APRES_FORMAT()
  STATUT("Modèle « " + c.nom + " » créé et utilisé par le projet.")
retourner

procedure FMT_RENOMMER_MODELE(ev)
  locale t = MODELE(projet)
  si t.integre
    ui.alerte("Le modèle intégré ne peut pas être renommé : clonez-le.", "information")
    retourner
  finsi
  locale nom = ui.demander("Nouveau nom du modèle :", t.nom)
  si nom = nul ou rogner(nom) = "" ou rogner(nom) = t.nom
    retourner
  finsi
  locale ancien = fichier.joindre(projet.dossier, "templates", NOM_FICHIER_SUR(t.nom) + ".json")
  si fichier.existe(ancien)
    fichier.supprimer(ancien)
  finsi
  t.nom = rogner(nom)
  projet.modele = t.nom
  APRES_FORMAT()
retourner

procedure FMT_SUPPRIMER_MODELE(ev)
  locale t = MODELE(projet)
  si t.integre
    ui.alerte("Le modèle intégré ne peut pas être supprimé.", "information")
    retourner
  finsi
  si non ui.confirmer("Supprimer le modèle « " + t.nom + " » ? Le projet reviendra au modèle intégré.", "attention")
    retourner
  finsi
  locale f = fichier.joindre(projet.dossier, "templates", NOM_FICHIER_SUR(t.nom) + ".json")
  si fichier.existe(f)
    fichier.supprimer(f)
  finsi
  retirer(projet.modeles, INDICE_MODELE(projet, t.nom))
  projet.modele = projet.modeles[1].nom
  APRES_FORMAT()
retourner

procedure FMT_IMPORTER(ev)
  locale f = ui.ouvrirfichier{titre = "Importer un modèle wdnotes", filtre = "Modèle wdnotes|*.json"}
  si f = nul
    retourner
  finsi
  locale t = nul
  essayer
    t = MODELE_DEPUIS_JSON(json.lire(f))
  capturer e
    ui.alerte("Modèle illisible : " + e, "stop")
    retourner
  finessayer
  tantque INDICE_MODELE(projet, t.nom) > 0
    t.nom = t.nom + " (importé)"
  fintantque
  inserer(projet.modeles, t)
  projet.modele = t.nom
  APRES_FORMAT()
  STATUT("Modèle « " + t.nom + " » importé et utilisé par le projet.")
retourner

procedure FMT_EXPORTER(ev)
  locale t = MODELE(projet)
  locale f = ui.enregistrerfichier{nom = NOM_FICHIER_SUR(t.nom) + ".json", filtre = "Modèle wdnotes|*.json"}
  si f <> nul
    fichier.ecrire(AVEC_EXTENSION(f, ".json"), MODELE_VERS_TEXTE(t))
    STATUT("Modèle exporté : " + f)
  finsi
retourner

&&
&& Formats
&&

procedure FMT_FORMAT_CHOIX(ev)
  globale fmt_nom
  si maj_ui
    retourner
  finsi
  locale t = MODELE(projet)
  locale k = fformat:selection()
  si k >= 1 et k <= #t.formats
    fmt_nom = t.formats[k].nom
    FORMATS_RAFRAICHIR()
  finsi
retourner

procedure FMT_NOUVEAU(ev)
  FMT_CREER(faux)
retourner

procedure FMT_DUPLIQUER(ev)
  FMT_CREER(vrai)
retourner

procedure FMT_CREER(copie)
  globale fmt_nom
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  locale nom = ui.demander("Nom du format :", sisinon(copie, fmt_nom + " 2", "Nouveau format"))
  si nom = nul ou rogner(nom) = ""
    retourner
  finsi
  si TROUVER_FORMAT(t, rogner(nom)) > 0
    ui.alerte("Un format porte déjà ce nom.", "attention")
    retourner
  finsi
  locale f = {nom = rogner(nom), page = {}, tags = {}}
  si copie et TROUVER_FORMAT(t, fmt_nom) > 0
    f = COPIE_PROFONDE(t.formats[TROUVER_FORMAT(t, fmt_nom)])
    f.nom = rogner(nom)
  finsi
  inserer(t.formats, f)
  fmt_nom = f.nom
  APRES_FORMAT()
retourner

procedure FMT_DEFAUT(ev)
  locale t = MODELE_MODIFIABLE()
  si t <> nul
    t.formatdefaut = fmt_nom
    APRES_FORMAT()
  finsi
retourner

procedure FMT_SUPPRIMER(ev)
  globale fmt_nom
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  si EGAL_I(fmt_nom, t.formatdefaut)
    ui.alerte("Le format par défaut ne peut pas être supprimé.", "information")
    retourner
  finsi
  si non ui.confirmer("Supprimer le format « " + fmt_nom + " » ? Les notes qui l'utilisent hériteront.", "attention")
    retourner
  finsi
  retirer(t.formats, TROUVER_FORMAT(t, fmt_nom))
  fmt_nom = t.formatdefaut
  APRES_FORMAT()
retourner

fonction FORMAT_AFFICHE(t)
  locale k = TROUVER_FORMAT(t, fmt_nom)
  si k = 0
    retourner nul
  finsi
retourner t.formats[k]

procedure FMT_APPLIQUER_PAGE(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  locale f = FORMAT_AFFICHE(t)
  locale pg = f.page
  pg["paper"] = PAPIERS()[max(fpapier:selection(), 1)]
  pg["orientation"] = sisinon(forient:selection() = 2, "landscape", "portrait")
  pg["margin-top"] = chaine(NOMBRE_OU(fmarges["haut"].valeur, 25))
  pg["margin-bottom"] = chaine(NOMBRE_OU(fmarges["bas"].valeur, 22))
  pg["margin-left"] = chaine(NOMBRE_OU(fmarges["gauche"].valeur, 25))
  pg["margin-right"] = chaine(NOMBRE_OU(fmarges["droite"].valeur, 22))
  pg["header"] = sisinon(fent.valeur = nul, "", fent.valeur)
  pg["footer"] = sisinon(fpied.valeur = nul, "", fpied.valeur)
  pg["background"] = NORMCOULEUR(sisinon(ffond.valeur = nul, "", ffond.valeur))
  APRES_FORMAT()
  STATUT("Mise en page du format « " + fmt_nom + " » enregistrée.")
retourner

procedure FMT_COULEUR_FOND(ev)
  locale c = ui.couleur(sisinon(ffond.valeur = nul ou ffond.valeur = "", "#ffffff", ffond.valeur))
  si c <> nul
    ffond.valeur = c
    FMT_APPLIQUER_PAGE(nul)
  finsi
retourner

&&
&& Balises
&&

procedure BALISE_LIGNE(ev)
  globale bal_ligne
  si ev.index <> nul
    bal_ligne = ev.index
  finsi
retourner

&& Cellule modifiée : la propriété du format affiché suit (vide : retirée, donc héritée).
procedure BALISES_MODIF(ev)
  si maj_ui ou ev.index = nul ou ev.index < 1
    retourner
  finsi
  locale t = MODELE_MODIFIABLE()
  si t = nul
    FORMATS_RAFRAICHIR()
    retourner
  finsi
  locale f = FORMAT_AFFICHE(t)
  locale bal = gbal:cellule(ev.index, "balise")
  si f.tags[bal] = nul
    f.tags[bal] = {}
  finsi
  locale pr = f.tags[bal]
  pour chaque col dans COLONNES_BALISES()
    locale v = gbal:cellule(ev.index, col[1])
    v = sisinon(v = nul, "", rogner(chaine(v)))
    si col[4] = "case"
      pr[col[2]] = sisinon(VRAI_TEXTE(v), "true", nul)
    sinon
      pr[col[2]] = sisinon(v = "", nul, v)
    finsi
  suivant
  && « Autres { } » : remplace les autres propriétés
  locale cols = {}
  pour chaque col dans COLONNES_BALISES()
    cols[col[2]] = vrai
  suivant
  pour chaque k dans clefs(pr)
    si cols[k] = nul
      pr[k] = nul
    finsi
  suivant
  locale autres = gbal:cellule(ev.index, "autres")
  si autres <> nul et rogner(chaine(autres)) <> ""
    pour chaque p dans LIRE_ATTRS(chaine(autres)).props
      pr[NORMCLE(p[1])] = p[2]
    suivant
  finsi
  MARQUER_SALE()
  STATUT("Balise « " + bal + " » du format « " + fmt_nom + " » modifiée.")
retourner

procedure FIXER_PROP_BALISE(cle, val)
  si bal_ligne < 1
    ui.alerte("Sélectionnez d'abord une balise dans la grille.", "information")
    retourner
  finsi
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  locale f = FORMAT_AFFICHE(t)
  locale bal = gbal:cellule(bal_ligne, "balise")
  si f.tags[bal] = nul
    f.tags[bal] = {}
  finsi
  f.tags[bal][cle] = val
retourner

procedure FMT_COULEUR_BALISE(ev)
  locale c = ui.couleur("#1f3a5f")
  si c <> nul
    FIXER_PROP_BALISE("color", c)
    APRES_FORMAT()
  finsi
retourner

procedure FMT_FOND_BALISE(ev)
  locale c = ui.couleur("#fff3a3")
  si c <> nul
    FIXER_PROP_BALISE("bg", c)
    APRES_FORMAT()
  finsi
retourner

procedure FMT_POLICE_BALISE(ev)
  locale r = ui.police("Lora", 12)
  si r = nul
    retourner
  finsi
  locale fam = minuscule(r.famille)
  locale gen = "Sans"
  si "mono" $ fam ou "courier" $ fam
    gen = "Mono"
  sinonsi "serif" $ fam et non ("sans" $ fam) ou "lora" $ fam ou "times" $ fam ou "georgia" $ fam
    gen = "Serif"
  finsi
  FIXER_PROP_BALISE("font", gen)
  FIXER_PROP_BALISE("size", chaine(r.taille))
  FIXER_PROP_BALISE("bold", sisinon(r.gras, "true", nul))
  FIXER_PROP_BALISE("italic", sisinon(r.italique, "true", nul))
  APRES_FORMAT()
retourner

procedure FMT_NOUVELLE_BALISE(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  locale nom = ui.demander("Nom de la nouvelle balise (utilisable par {.nom}, [texte]{.nom} ou ::: nom) :", "")
  si nom = nul
    retourner
  finsi
  nom = minuscule(rogner(remplacertexte(nom, ".", "")))
  si nom = "" ou TROUVER_BALISE(t, nom) > 0 ou INDICE(BALISES_STD(), nom) > 0
    ui.alerte("Nom vide ou déjà utilisé.", "attention")
    retourner
  finsi
  locale enligne = ui.confirmer("La balise « " + nom + " » s'applique-t-elle à un passage de texte ([texte]{." + nom + "}) ?" + car(10) + ;
                                "OK : en ligne · Annuler : bloc (paragraphe entier).", "question")
  inserer(t.balises, {nom = nom, enligne = enligne, props = {}})
  APRES_FORMAT()
retourner

procedure FMT_SUPPRIMER_BALISE(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul ou bal_ligne < 1
    retourner
  finsi
  locale bal = gbal:cellule(bal_ligne, "balise")
  locale k = TROUVER_BALISE(t, bal)
  si k = 0
    ui.alerte("Seules les balises personnalisées peuvent être supprimées.", "information")
    retourner
  finsi
  si ui.confirmer("Supprimer la balise « " + bal + " » du modèle ?", "attention")
    retirer(t.balises, k)
    pour chaque f dans t.formats
      f.tags[bal] = nul
    suivant
    APRES_FORMAT()
  finsi
retourner

&&
&& Étiquettes
&&

procedure ETIQ_LIGNE(ev)
  globale etq_ligne
  si ev.index <> nul
    etq_ligne = ev.index
  finsi
retourner

procedure ETIQ_MODIF(ev)
  si maj_ui ou ev.index = nul ou ev.index < 1
    retourner
  finsi
  locale t = MODELE_MODIFIABLE()
  si t = nul
    FORMATS_RAFRAICHIR()
    retourner
  finsi
  si ev.index > #t.etiquettes
    retourner
  finsi
  locale l = t.etiquettes[ev.index]
  l.nom = rogner(chaine(getq:cellule(ev.index, "nom")))
  l.couleur = NORMCOULEUR(chaine(getq:cellule(ev.index, "couleur")))
  locale fmt = rogner(chaine(sisinon(getq:cellule(ev.index, "format") = nul, "", getq:cellule(ev.index, "format"))))
  si fmt <> "" et TROUVER_FORMAT(t, fmt) = 0
    STATUT("Format inconnu : « " + fmt + " » (formats : " + joindre(NOMS_FORMATS(t), ", ") + ").")
    fmt = l.format
  finsi
  l.format = fmt
  APRES_FORMAT()
retourner

procedure FMT_NOUVELLE_ETIQ(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul
    retourner
  finsi
  locale nom = ui.demander("Nom de la nouvelle étiquette :", "")
  si nom = nul
    retourner
  finsi
  nom = rogner(remplacertexte(nom, "#", ""))
  si nom = "" ou TROUVER_ETIQUETTE(t, nom) > 0
    retourner
  finsi
  inserer(t.etiquettes, {nom = nom, couleur = "#6b7a8f", format = ""})
  APRES_FORMAT()
retourner

procedure FMT_COULEUR_ETIQ(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul ou etq_ligne < 1 ou etq_ligne > #t.etiquettes
    retourner
  finsi
  locale c = ui.couleur(t.etiquettes[etq_ligne].couleur)
  si c <> nul
    t.etiquettes[etq_ligne].couleur = c
    APRES_FORMAT()
  finsi
retourner

procedure FMT_FORMAT_ETIQ(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul ou etq_ligne < 1 ou etq_ligne > #t.etiquettes
    retourner
  finsi
  locale noms = {"(aucun)"}
  pour chaque x dans NOMS_FORMATS(t)
    inserer(noms, x)
  suivant
  locale k = CHOISIR("Format associé", "Format de l'étiquette « " + t.etiquettes[etq_ligne].nom + " » :", noms)
  si k > 0
    t.etiquettes[etq_ligne].format = sisinon(k = 1, "", noms[k])
    APRES_FORMAT()
  finsi
retourner

procedure FMT_SUPPRIMER_ETIQ(ev)
  locale t = MODELE_MODIFIABLE()
  si t = nul ou etq_ligne < 1 ou etq_ligne > #t.etiquettes
    retourner
  finsi
  si ui.confirmer("Retirer l'étiquette « " + t.etiquettes[etq_ligne].nom + " » du modèle ?", "attention")
    retirer(t.etiquettes, etq_ligne)
    APRES_FORMAT()
  finsi
retourner

&&
&& Application
&&

&& La note devient la cible (forcer : même si l'onglet n'est pas affiché ; son format est montré).
procedure FORMATS_CIBLE_NOTE(id, forcer)
  globale fmt_cible, fmt_nom
  si forcer ou VUE_ACTIVE() = 4
    fmt_cible = id
    si forcer et projet.notes[id] <> nul
      fmt_nom = FORMAT_EFFECTIF(projet, id)
      FORMATS_RAFRAICHIR()
    sinon
      CIBLE_AFFICHER()
    finsi
  finsi
retourner

procedure CIBLE_AFFICHER
  si fmt_cible = "" ou projet.notes[fmt_cible] = nul
    flblcible.libelle = "Cible : projet entier (mise en forme globale) — format global « " + ;
                        sisinon(projet.formatglobal = "", "(aucun : défaut du modèle)", projet.formatglobal) + " »"
  sinon
    locale n = projet.notes[fmt_cible]
    flblcible.libelle = "Cible : « " + n.titre + " » — format actuel « " + FORMAT_EFFECTIF(projet, fmt_cible) + " » (" + ;
                        ORIGINE_FORMAT(projet, fmt_cible) + ")"
  finsi
retourner

procedure FMT_CIBLE_NOTE(ev)
  globale fmt_cible
  fmt_cible = courant
  CIBLE_AFFICHER()
retourner

procedure FMT_CIBLE_PROJET(ev)
  globale fmt_cible
  fmt_cible = ""
  CIBLE_AFFICHER()
retourner

procedure FMT_APPLIQUER(ev)
  locale pol = max(fpol:selection(), 1)
  locale etq = ""
  si fetiq:selection() > 1
    etq = fetiq:element(fetiq:selection())
  finsi
  si (pol = 4 ou pol = 5) et etq = ""
    ui.alerte("Choisissez une étiquette pour cette politique.", "information")
    retourner
  finsi
  locale nb = APPLIQUER_FORMAT(projet, fmt_cible, fmt_nom, pol, etq)
  APRES_FORMAT()
  STATUT("Format « " + fmt_nom + " » appliqué" + sisinon(fmt_cible = "", " au projet", "") + " : " + nb + " note(s) modifiée(s).")
retourner

procedure FMT_RETIRER(ev)
  si fmt_cible = ""
    projet.formatglobal = ""
    APRES_FORMAT()
    STATUT("Format global retiré : les notes prennent le format par défaut du modèle.")
    retourner
  finsi
  locale rec = faux
  si #DESCENDANTS(projet, fmt_cible) > 0
    rec = ui.confirmer("Retirer aussi le format propre de toutes les sous-notes ?", "question")
  finsi
  RETIRER_FORMAT(projet, fmt_cible, rec)
  APRES_FORMAT()
  STATUT("Format retiré : la note hérite à nouveau.")
retourner
