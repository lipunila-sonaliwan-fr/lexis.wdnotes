&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : menus, projets, exports, outils, aide, à propos et ligne de commande.

fonction MENUS()
retourner { ;
  {"Fichier", {"Nouveau projet…", "Ouvrir un projet…", "Ouvrir la démonstration", "-", "Enregistrer (Ctrl+S)", "-", ;
               "Exporter en PDF…", "Exporter en HTML/CSS/JS…", "Exporter en RTF…", "Exporter pour LibreOffice (.fodt)…", ;
               "Exporter en Markdown (un fichier)…", "Exporter la note et ses sous-notes en PDF…", "-", "Quitter"}}, ;
  {"Note", {"Nouvelle note (Ctrl+N)", "Nouvelle sous-note (Ctrl+Maj+N)", "Renommer… (F2)", "-", "Monter (Alt+↑)", ;
            "Descendre (Alt+↓)", "Indenter (devient enfant)", "Désindenter (remonte d'un niveau)", "Déplacer vers…", "-", ;
            "Étiquettes…", "Format…", "Définir comme note principale ★", "Définir comme note lexique ◈", "-", ;
            "Ajouter / retirer des favoris (Ctrl+D)", "Supprimer…"}}, ;
  {"Édition", {"Annuler (Ctrl+Z)", "Rétablir (Ctrl+Y)", "-", "Couper", "Copier", "Coller", "Tout sélectionner", ;
               "Dupliquer la ligne", "-", "Rechercher dans toutes les notes… (Ctrl+F)", "Rechercher / remplacer dans la note… (Ctrl+R)", ;
               "Aller à la ligne… (Ctrl+L)", "-", "Insérer un lien vers une note… (Ctrl+K)", "Insérer une image…", "Insérer un tableau", ;
               "Insérer un saut de page"}}, ;
  {"Affichage", {"Conception", "Consultation (Ctrl+E)", "Graphe des liens (Ctrl+G)", "Formats et modèles (Ctrl+T)", "-", ;
                 "Mise en forme globale…", "-", "Panneau de gauche : afficher / masquer", "Panneau de gauche : fenêtre dédiée", ;
                 "Lexique et plan : afficher / masquer", "Minicarte : afficher / masquer", "-", "Agrandir la police (Ctrl++)", ;
                 "Réduire la police (Ctrl+-)", "Taille de police par défaut (Ctrl+0)", "-", "Thème sombre / clair"}}, ;
  {"Outils", {"Statistiques du projet", "Vérifier le projet", "Liens vers des notes absentes", "Notes sans aucun lien", "-", ;
              "Actualiser le lexique", "Recalculer le graphe", "-", "Ouvrir le dossier du projet"}}, ;
  {"Aide", {"Guide de prise en main", "Syntaxe Markdown étendue", "Raccourcis clavier", "Architecture", "-", "À propos de wdnotes"}}}

procedure CONSTRUIRE_MENUS(m)
  pour chaque groupe dans MENUS()
    pour chaque e dans groupe[2]
      m:ajouter(groupe[1], e)
    suivant
  suivant
retourner

procedure MENU(ev)
  locale choix = ev.texte
  si ev.chemin <> nul
    choix = ev.chemin[#ev.chemin]
  finsi
  && commandes de note (mêmes libellés que le menu contextuel de l'arbre)
  locale cmd = remplacertexte(remplacertexte(remplacertexte(choix, " (Ctrl+N)", ""), " (Ctrl+Maj+N)", ""), " (F2)", "")
  cmd = remplacertexte(remplacertexte(cmd, " (Alt+↑)", ""), " (Alt+↓)", "")
  si INDICE(MENU_ARBRE(), cmd) > 0
    COMMANDE_NOTE(cmd)
    retourner
  finsi
  faire cas
  cas choix = "Nouveau projet…"
    NOUVEAU_PROJET_DIALOGUE()
  cas choix = "Ouvrir un projet…"
    OUVRIR_PROJET_DIALOGUE()
  cas choix = "Ouvrir la démonstration"
    OUVRIR_PROJET_DOSSIER(DOSSIER_DEMO(), vrai)
  cas commencepar(choix, "Enregistrer")
    ENREGISTRER_TOUT(vrai)
  cas choix = "Exporter en PDF…"
    EXPORTER_DIALOGUE("pdf", "")
  cas choix = "Exporter en HTML/CSS/JS…"
    EXPORTER_DIALOGUE("html", "")
  cas choix = "Exporter en RTF…"
    EXPORTER_DIALOGUE("rtf", "")
  cas choix = "Exporter pour LibreOffice (.fodt)…"
    EXPORTER_DIALOGUE("fodt", "")
  cas choix = "Exporter en Markdown (un fichier)…"
    EXPORTER_DIALOGUE("md", "")
  cas choix = "Exporter la note et ses sous-notes en PDF…"
    si courant <> ""
      EXPORTER_DIALOGUE("pdf", courant)
    finsi
  cas choix = "Quitter"
    FERMETURE(nul)
    fen:fermer()
  cas commencepar(choix, "Ajouter / retirer des favoris")
    BASCULER_FAVORI(nul)
  cas commencepar(choix, "Annuler")
    ed:commande("annuler")
  cas commencepar(choix, "Rétablir")
    ed:commande("retablir")
  cas choix = "Couper"
    ed:commande("couper")
  cas choix = "Copier"
    ed:commande("copier")
  cas choix = "Coller"
    ed:commande("coller")
  cas choix = "Tout sélectionner"
    ed:commande("toutselectionner")
  cas choix = "Dupliquer la ligne"
    ed:commande("dupliquer")
  cas commencepar(choix, "Rechercher dans toutes les notes")
    ongletsg.valeur = 2
    champrech:focus()
  cas commencepar(choix, "Rechercher / remplacer")
    REMPLACER_DANS_NOTE()
  cas commencepar(choix, "Aller à la ligne")
    SIGNAL_ED({texte = "cmd:goto"})
  cas commencepar(choix, "Insérer un lien vers une note")
    MD_ACTION("note")
  cas choix = "Insérer une image…"
    MD_ACTION("image")
  cas choix = "Insérer un tableau"
    MD_ACTION("table")
  cas choix = "Insérer un saut de page"
    MD_ACTION("break")
  cas choix = "Conception"
    vues.valeur = 1
  cas commencepar(choix, "Consultation")
    vues.valeur = 2
  cas commencepar(choix, "Graphe des liens")
    vues.valeur = 3
  cas commencepar(choix, "Formats et modèles")
    vues.valeur = 4
  cas choix = "Mise en forme globale…"
    FMT_CIBLE_PROJET(nul)
    vues.valeur = 4
  cas choix = "Panneau de gauche : afficher / masquer"
    PANNEAU_BASCULER(nul)
  cas choix = "Panneau de gauche : fenêtre dédiée"
    PANNEAU_FENETRE(nul)
  cas commencepar(choix, "Lexique et plan")
    LEXIQUE_BASCULER(nul)
  cas commencepar(choix, "Minicarte")
    reglages.minicarte = non (reglages.minicarte = vrai)
    ed:minicarte(reglages.minicarte)
    ECRIRE_REGLAGES()
  cas commencepar(choix, "Agrandir la police")
    SIGNAL_ED({texte = "cmd:fontbigger"})
  cas commencepar(choix, "Réduire la police")
    SIGNAL_ED({texte = "cmd:fontsmaller"})
  cas commencepar(choix, "Taille de police par défaut")
    SIGNAL_ED({texte = "cmd:fontreset"})
  cas choix = "Thème sombre / clair"
    reglages.sombre = non (reglages.sombre = vrai)
    fen:fixertheme("natif", reglages.sombre, "compacte")
    si fenpanneau <> nul
      fenpanneau:fixertheme("natif", reglages.sombre, "compacte")
    finsi
    ECRIRE_REGLAGES()
  cas choix = "Statistiques du projet"
    SYNCHRONISER()
    FICHE_STATISTIQUES()
  cas choix = "Vérifier le projet"
    SYNCHRONISER()
    VERIFIER_PROJET()
  cas choix = "Liens vers des notes absentes"
    SYNCHRONISER()
    FICHE_ORPHELINS()
  cas choix = "Notes sans aucun lien"
    SYNCHRONISER()
    FICHE_ISOLEES()
  cas choix = "Actualiser le lexique"
    SYNCHRONISER()
    LEXIQUE_RAFRAICHIR()
    STATUT("Lexique actualisé.")
  cas choix = "Recalculer le graphe"
    vues.valeur = 3
    GRAPHE_CONSTRUIRE(vrai)
  cas choix = "Ouvrir le dossier du projet"
    OUVRIR_URL(projet.dossier)
  cas choix = "Guide de prise en main"
    AIDE_FENETRE("Guide de prise en main", fichier.joindre(systeme.dossierprogramme(), "Guide-de-prise-en-main-de-wdnotes.md"))
  cas choix = "Syntaxe Markdown étendue"
    AIDE_FENETRE("Syntaxe Markdown étendue", nul)
  cas choix = "Raccourcis clavier"
    ui.alerte(RACCOURCIS(), "information", "Raccourcis clavier")
  cas choix = "Architecture"
    AIDE_FENETRE("Architecture de wdnotes", fichier.joindre(systeme.dossierprogramme(), "ARCHITECTURE.md"))
  cas choix = "À propos de wdnotes"
    ui.alerte("\nwdnotes 2.0 (Lexis+)\n\n" + ;
              "Notes Markdown arborescentes avec mises en forme.\n" + ;
              "- Écrit en Lexis+ (wdlexis+)\n" + ;
              "- Consultation et PDF par le paquet publication\n" + ;
              "- Projets compatibles avec wdnotes (wdgui)\n\n" + ;
              "Tous droits réservés 2026 - Jean-Marc QUÉRÉ\n" + ;
              "⛶ https://sonaliwan.fr  ✉ metalab(at)sonaliwan.fr\n" + ;
              "SIRET 13033319800013", "information", "À propos")
  fincas
retourner

fonction RACCOURCIS()
retourner joindre({"Ctrl+S          enregistrer le projet (enregistrement automatique aussi)", ;
  "Ctrl+N          nouvelle note au même niveau ; Ctrl+Maj+N : sous-note", ;
  "F2              renommer la note (les liens [[…]] suivent)", ;
  "Ctrl+K          insérer un lien vers une note", ;
  "Ctrl+B / Ctrl+I gras / italique", ;
  "Ctrl+F          rechercher dans toutes les notes", ;
  "Ctrl+R          rechercher / remplacer dans la note ; F3 / Maj+F3 : suivant / précédent", ;
  "Ctrl+E ou F5    consulter (mise en page, mêmes pages que le PDF)", ;
  "Ctrl+G / Ctrl+T graphe des liens / formats et modèles", ;
  "Ctrl+D          dupliquer la ligne (éditeur) ; ailleurs : favori", ;
  "Alt+← / Alt+→   note précédente / suivante", ;
  "Alt+↑ / Alt+↓   monter / descendre la note dans l'arbre", ;
  "Ctrl+Z, Ctrl+Y  annuler, rétablir ; Ctrl+L : aller à la ligne", ;
  "Ctrl++ / Ctrl+- / Ctrl+0  taille de la police de l'éditeur", "", ;
  "Arbre : clic droit = toutes les commandes de note ; double-clic = consulter.", ;
  "Graphe : glisser une boîte la déplace ; glisser depuis la pastille d'un bord vers une autre boîte crée le lien [[…]]."}, car(10))

fonction SYNTAXE()
retourner joindre({"# Syntaxe Markdown étendue", "", ;
  "## Markdown", "", ;
  "| Vous tapez | Vous obtenez |", "|---|---|", ;
  "| `# Titre` … `###### Titre` | titres (le premier `#` est le titre de la note) |", ;
  "| `**gras**`, `*italique*`, `~~barré~~`, `` `code` `` | mise en forme en ligne |", ;
  "| `> citation` | citation |", "| `- puce`, `1. numéro`, `- [ ] tâche`, `- [x] faite` | listes |", ;
  "| `[[Note]]`, `[[Note|libellé]]` | lien vers une note |", "| `[texte](https://…)`, `<https://…>` | lien web |", ;
  "| `![légende](images/photo.png){largeur: 60%}` | image (figure, largeur facultative) |", ;
  "| `| a | b |` puis `|---|:---:|` | tableau (`:---:` centré, `---:` à droite) |", ;
  "| `---` | filet |", "| ` ``` ` … ` ``` ` | bloc de code |", "| `\\pagebreak` (ou `<<<`, `\\newpage`, `\\saut`) | saut de page |", "", ;
  "## Instructions { … }", "", ;
  "Placées en fin de ligne, elles mettent en forme la ligne ; une ligne qui ne contient que `{ … }` met en forme le bloc précédent.", "", ;
  "```", "# Titre centré {align: center; color: #7a2e2e}", "Un avertissement. {.alerte}", ;
  "Texte [surligné]{.surligne}, **gras rouge**{color: rouge}.", "::: encadre", "Plusieurs paragraphes dans un cadre.", ":::", ;
  "{ size: 9; italic }", "```", "", ;
  "Clés (alias français) : `font` (police), `size` (taille, `+2`, `120%`), `bold` (gras), `italic` (italique), " + ;
  "`underline` (souligne), `strike` (barre), `upper` (majuscules), `color` (couleur), `bg` (fond), " + ;
  "`align` (alignement : gauche, centre, droite, justifie), `before` (avant), `after` (apres), `indent` (retrait), " + ;
  "`line` (interligne), `border` (bordure), `frame` (cadre : left, box, bottom, top), `prefix` (prefixe), `break` (saut).", "", ;
  "Couleurs : `#rgb`, `#rrggbb` ou un nom (rouge, bleu, vert, marine, or, gris, orange, violet, rose, brun…).", "", ;
  "`.nom` applique une **balise du modèle** : alerte, astuce, encadre, centre, signature (blocs), surligne, petit, rouge (en ligne), " + ;
  "et vos propres balises (onglet ¶ Formats)."}, car(10))

&& Fenêtre d'aide : un document Markdown (fichier, ou la syntaxe intégrée) mis en page par le
&& moteur de wdnotes lui-même (modèle « Classique »), affiché comme la consultation.
procedure AIDE_FENETRE(titre, chemin)
  locale txt = ""
  si chemin = nul
    txt = SYNTAXE()
  sinon
    essayer
      txt = fichier.lire(chemin)
    capturer e
      txt = "# " + titre + car(10) + car(10) + "Fichier introuvable : `" + chemin + "`"
    finessayer
  finsi
  && le premier titre « # » passe en tête (il devient le titre de la page, avant une image de garde)
  locale ls_ = LIGNES(txt)
  pour k = 2 a #ls_
    si commencepar(ls_[k], "# ")
      titre = souschaine(ls_[k], 3)
      retirer(ls_, k)
      inserer(ls_, "# " + titre, 1)
      sortir
    finsi
  suivant
  txt = joindre(ls_, car(10))
  && un projet éphémère d'une seule note : le document d'aide (images relatives au fichier)
  locale base_ = systeme.dossierprogramme()
  si chemin <> nul
    base_ = fichier.dossier(chemin)
  finsi
  locale pa = NOUVEAU_PROJET(base_, "wdnotes — aide")
  locale id = AJOUTER_NOTE(pa, titre, "", "", txt)
  pa.principale = id
  locale mp = METTRE_EN_PAGE(CONSTRUIRE_DOC(pa, id, faux, faux))
  locale f = ui.fenetre{titre = "wdnotes — " + titre, largeur = 900, hauteur = 860, disposition = "bordure", ;
                        sombre = reglages.sombre, densite = "compacte"}
  locale t = f:ajouter(ui.toile{mode = "galerie"})
  t.ancrage = "centre"
  t.surselection = @AIDE_LIEN
  t:chargersvg(SVG_APERCU(mp))
retourner

procedure AIDE_LIEN(ev)
  si ev.texte <> nul et commencepar(ev.texte, "http")
    OUVRIR_URL(ev.texte)
  finsi
retourner

&&
&& Projets
&&

procedure NOUVEAU_PROJET_DIALOGUE
  locale d = ui.enregistrerfichier{nom = "MonProjet", filtre = "Dossier de projet|*"}
  si d = nul
    retourner
  finsi
  d = fichier.absolu(d)
  si EST_DOSSIER_PROJET(d)
    si ui.confirmer("Ce dossier contient déjà un projet wdnotes. L'ouvrir ?", "question")
      OUVRIR_PROJET_DOSSIER(d, vrai)
    finsi
    retourner
  finsi
  SYNCHRONISER()
  ENREGISTRER_TOUT(faux)
  essayer
    CREER_PROJET(d)
  capturer e
    ui.alerte("Impossible de créer le projet : " + e, "stop")
    retourner
  finessayer
  OUVRIR_PROJET_DOSSIER(d, vrai)
retourner

procedure OUVRIR_PROJET_DIALOGUE
  locale f = ui.ouvrirfichier{titre = "Ouvrir un projet wdnotes (wdnotes.json)", filtre = "Projet wdnotes|wdnotes.json|Tous les fichiers|*"}
  si f = nul
    retourner
  finsi
  locale d = sisinon(fichier.estdossier(f), f, fichier.dossier(f))
  si non EST_DOSSIER_PROJET(d)
    ui.alerte("Aucun fichier wdnotes.json dans " + d, "attention")
    retourner
  finsi
  OUVRIR_PROJET_DOSSIER(d, vrai)
retourner

&&
&& Exports
&&

fonction LIBELLE_EXPORT(genre)
  faire cas
  cas genre = "pdf"
    retourner {"PDF", ".pdf", "PDF|*.pdf"}
  cas genre = "html"
    retourner {"HTML/CSS/JS", "", "Dossier|*"}
  cas genre = "rtf"
    retourner {"RTF", ".rtf", "RTF|*.rtf"}
  cas genre = "fodt"
    retourner {"LibreOffice", ".fodt", "OpenDocument à plat|*.fodt"}
  fincas
retourner {"Markdown", ".md", "Markdown|*.md"}

procedure EXPORTER_DIALOGUE(genre, racine_id)
  SYNCHRONISER()
  locale lib = LIBELLE_EXPORT(genre)
  locale nombase = NOM_FICHIER_SUR(sisinon(racine_id = "", projet.titre, projet.notes[racine_id].titre))
  locale chemin = ui.enregistrerfichier{nom = sisinon(genre = "html", "site_" + nombase, nombase + lib[2]), filtre = lib[3]}
  si chemin = nul
    retourner
  finsi
  STATUT("Export " + lib[1] + " en cours…")
  locale t0 = systeme.horloge()
  locale ecrit = ""
  essayer
    ecrit = EXPORTER(projet, genre, chemin, racine_id)
  capturer e
    ui.alerte("Échec de l'export : " + e, "stop")
    STATUT("Échec de l'export.")
    retourner
  finessayer
  STATUT("Exporté : " + ecrit + " (" + arrondi((systeme.horloge() - t0) * 1000) + " ms)")
  si genre = "html" ou genre = "pdf"
    si ui.confirmer("Export terminé :" + car(10) + ecrit + car(10) + car(10) + "L'ouvrir maintenant ?", "question")
      OUVRIR_URL(ecrit)
    finsi
  sinon
    ui.alerte("Export terminé :" + car(10) + ecrit, "information", "Export " + lib[1])
  finsi
retourner

&&
&& Outils
&&

procedure FICHE_STATISTIQUES
  locale s = STATISTIQUES(projet)
  locale md = {"# Statistiques — " + projet.titre, "", "- **Notes** : " + s.notes, "- **Mots** : " + s.mots, ;
               "- **Liens entre notes** : " + s.liens, "- **Liens vers des notes absentes** : " + s.orphelins, ;
               "- **Étiquettes** : " + s.etiquettes, "- **Formats du modèle « " + MODELE(projet).nom + " »** : " + #MODELE(projet).formats, "", ;
               "### Les notes les plus citées"}
  locale cites = {}
  pour chaque id dans PREORDRE(projet)
    inserer(cites, {id = id, nb = #RETROLIENS(projet, id)})
  suivant
  trier(cites, @AVANT_NB)
  pour i = 1 a min(8, #cites)
    si cites[i].nb > 0
      inserer(md, "- [" + projet.notes[cites[i].id].titre + "](wdn:" + cites[i].id + ") — citée " + cites[i].nb + " fois")
    finsi
  suivant
  fiche.valeur = joindre(md, car(10))
  ongletsg.valeur = 5
retourner

procedure FICHE_ORPHELINS
  locale md = {"# Liens vers des notes absentes", ""}
  locale l = LIENS_ORPHELINS(projet)
  si #l = 0
    inserer(md, "Aucun : tous les liens [[…]] mènent à une note.")
  finsi
  pour chaque x dans l
    inserer(md, "- [" + projet.notes[x.de].titre + "](wdn:" + x.de + ") → **" + x.cible + "**")
  suivant
  fiche.valeur = joindre(md, car(10))
  ongletsg.valeur = 5
retourner

procedure FICHE_ISOLEES
  locale md = {"# Notes sans aucun lien", "", "Ni citées, ni citantes (la note lexique est ignorée).", ""}
  locale lns = LIENS(projet)
  locale lie = {}
  pour chaque l dans lns
    lie[l.de] = vrai
    lie[l.vers] = vrai
  suivant
  locale nb = 0
  pour chaque id dans PREORDRE(projet)
    si lie[id] = nul et id <> projet.lexique
      inserer(md, "- [" + projet.notes[id].titre + "](wdn:" + id + ")")
      nb += 1
    finsi
  suivant
  si nb = 0
    inserer(md, "Aucune : chaque note est reliée aux autres.")
  finsi
  fiche.valeur = joindre(md, car(10))
  ongletsg.valeur = 5
retourner

&& Contrôles : titres en double, notes vides, liens absents, formats inconnus, note principale.
procedure VERIFIER_PROJET
  locale md = {"# Vérification du projet", ""}
  locale pb = 0
  locale vus = {}
  locale t = MODELE(projet)
  pour chaque id dans PREORDRE(projet)
    locale n = projet.notes[id]
    locale k = minuscule(rogner(n.titre))
    si vus[k] <> nul
      inserer(md, "- ⚠ Titre en double : [" + n.titre + "](wdn:" + id + ") (les liens [[…]] visent la première)")
      pb += 1
    finsi
    vus[k] = vrai
    si NB_MOTS(n.texte) <= 2
      inserer(md, "- ○ Note presque vide : [" + n.titre + "](wdn:" + id + ")")
      pb += 1
    finsi
    si n.format <> "" et TROUVER_FORMAT(t, n.format) = 0
      inserer(md, "- ⚠ Format inconnu « " + n.format + " » : [" + n.titre + "](wdn:" + id + ")")
      pb += 1
    finsi
  suivant
  pour chaque x dans LIENS_ORPHELINS(projet)
    inserer(md, "- ⚠ Lien vers une note absente : [" + projet.notes[x.de].titre + "](wdn:" + x.de + ") → **" + x.cible + "**")
    pb += 1
  suivant
  si projet.principale = "" ou projet.notes[projet.principale] = nul
    inserer(md, "- ⚠ Pas de note principale ★ (clic droit sur une note › Définir comme note principale).")
    pb += 1
  finsi
  si projet.lexique = "" ou projet.notes[projet.lexique] = nul
    inserer(md, "- ○ Pas de note lexique ◈ : les familles de mots sont vides.")
  finsi
  si pb = 0
    inserer(md, "✔ Aucun problème.")
  finsi
  fiche.valeur = joindre(md, car(10))
  ongletsg.valeur = 5
  STATUT("Vérification : " + pb + " problème(s).")
retourner

&&
&& Ligne de commande (sans interface) :
&&   principal.prg <dossier> export pdf|html|rtf|fodt|md <sortie> ["Titre de note"]
&&   principal.prg <dossier> stats | mots [n] | familles | liens | orphelins | aide
&& Renvoie le code de retour (nul : pas de commande, l'interface s'ouvre).
&&

fonction LIGNE_DE_COMMANDE()
  locale args_ = systeme.args
  si args_[2] = nul ou args_[2] = ""
    retourner nul
  finsi
  locale cmd = minuscule(args_[2])
  si cmd = "aide" ou cmd = "help" ou cmd = "--aide"
    ? "wdnotes (Lexis+) — usage :"
    ? "  principal.prg <dossier> export pdf|html|rtf|fodt|md <sortie> [\"Titre de note\"]"
    ? "  principal.prg <dossier> stats | mots [n] | familles | liens | orphelins"
    retourner 0
  finsi
  si non EST_DOSSIER_PROJET(args_[1])
    ? "wdnotes : pas de projet (wdnotes.json) dans « " + args_[1] + " »"
    retourner 1
  finsi
  locale p = CHARGER_PROJET(fichier.absolu(args_[1]))
  faire cas
  cas cmd = "export"
    locale genre = minuscule(sisinon(args_[3] = nul, "", args_[3]))
    si args_[4] = nul ou INDICE({"pdf", "html", "rtf", "fodt", "odt", "md"}, genre) = 0
      ? "wdnotes : export pdf|html|rtf|fodt|md <sortie> [\"Titre de note\"]"
      retourner 1
    finsi
    si genre = "odt"
      genre = "fodt"
    finsi
    locale racine_id = ""
    si args_[5] <> nul et args_[5] <> ""
      racine_id = TROUVER_PAR_TITRE(p, args_[5])
      si racine_id = ""
        ? "wdnotes : note introuvable « " + args_[5] + " »"
        retourner 1
      finsi
    finsi
    locale t0 = systeme.horloge()
    ? "Exporté :", EXPORTER(p, genre, args_[4], racine_id), "(" + arrondi((systeme.horloge() - t0) * 1000) + " ms)"
  cas cmd = "stats"
    locale s = STATISTIQUES(p)
    ? p.titre
    ? "  notes      :", s.notes
    ? "  mots       :", s.mots
    ? "  liens      :", s.liens
    ? "  absents    :", s.orphelins
    ? "  étiquettes :", s.etiquettes
    ? "  modèle     :", MODELE(p).nom, "(" + #MODELE(p).formats + " formats)"
  cas cmd = "mots" ou cmd = "words"
    locale n = sisinon(args_[3] = nul ou nombre(args_[3]) = nul, 20, nombre(args_[3]))
    locale l = MOTS_TRIES(CONSTRUIRE_LEXIQUE(p), "", vrai)
    pour i = 1 a min(n, #l)
      ? chaine(l[i].total, 6), l[i].mot
    suivant
  cas cmd = "familles" ou cmd = "families"
    pour chaque f dans STATS_FAMILLES(CONSTRUIRE_LEXIQUE(p))
      ? f.nom, "(" + f.nbmots + " mots, " + f.occurrences + " occurrences)"
    suivant
  cas cmd = "liens" ou cmd = "links"
    pour chaque l dans LIENS(p)
      ? p.notes[l.de].titre, "->", p.notes[l.vers].titre
    suivant
  cas cmd = "orphelins"
    pour chaque x dans LIENS_ORPHELINS(p)
      ? p.notes[x.de].titre, "->", x.cible, "(absente)"
    suivant
  autrement
    ? "wdnotes : commande inconnue « " + cmd + " » (aide : principal.prg <dossier> aide)"
    retourner 1
  fincas
retourner 0
