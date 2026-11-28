&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : notes Markdown arborescentes, liées et mises en forme — écrit en Lexis+.
&&
&&   wdlexisrt principal.prg [dossier_du_projet]
&&   wdlexisrt principal.prg <dossier> export pdf|html|rtf|fodt|md <sortie> ["Titre de note"]
&&   wdlexisrt principal.prg <dossier> stats | mots [n] | familles | liens | orphelins
&&
&& Fichiers (le runtime les charge tous) :
&&   principal.prg     fenêtre, barre d'outils, panneaux, navigation (arbre, fil d'Ariane,
&&                     historique, favoris, récents, recherche), fiche de la note, démarrage
&&   edition.prg       conception : éditeur Markdown à onglets, barre Markdown, plan
&&   consultation.prg  consultation paginée (les pages mêmes du PDF), liens cliquables
&&   graphe.prg        graphe des liens (diagramme), fiche du nœud
&&   lexiquevue.prg    panneau Lexique : termes, familles, plan de la note
&&   formats.prg       onglet ¶ Formats : modèles, formats, balises, étiquettes, application
&&   menus.prg         menus, raccourcis, projets, exports, aide, ligne de commande
&&   projet.prg        modèle du projet, arbre, liens, héritage des formats, persistance
&&   markdown.prg      analyseur Markdown étendu par les instructions { … }
&&   styles.prg        styles, formats, étiquettes, modèles (modèle intégré « Classique »)
&&   rendu.prg         document mis en forme commun à la consultation et aux exports
&&   pages.prg         mise en page paginée, SVG de l'aperçu, PDF
&&   exports.prg       HTML/CSS/JS, RTF, LibreOffice (.fodt), Markdown
&&   lexique.prg       occurrences par note et par ligne, familles de mots
&&   texte.prg         utilitaires de texte
ui = paquet("interface")
pub = paquet("publication")

reglages = LIRE_REGLAGES()
projet = nul
courant = ""                && id de la note courante
historique = {}             && ids visités (◀ ▶)
poshist = 0
maj_ui = faux               && vrai pendant une mise à jour par programme (événements ignorés)
sale = faux                 && modifications à enregistrer
en_fermeture = faux         && vrai dès que la fermeture commence (minuterie et rafraîchissements coupés)
ligne_curseur = nul         && ligne du curseur de l'éditeur (consultation ouverte sur sa page)
info_note_fond = nul            && dernière réponse « note » de la tâche de fond {id, mots, sortants}
retro_comptes = nul         && nombre de rétroliens par note (tâche de fond)
fil_calcul = nul           && fil des calculs en tâche de fond (tachefond.prg) ; faux : indisponible
lex_occupe = faux           && une demande « projet » est en cours
lex_attente = faux          && une autre demande attend la réponse
lex_a_rafraichir = faux     && textes modifiés depuis le dernier calcul du lexique
note_curseur = ""           && note à laquelle se rapporte ligne_curseur
horloge = nul               && minuterie des rafraîchissements différés et de l'enregistrement automatique
noeuds = {}                 && arbre : chemin -> id
chemins = {}                && id -> chemin dans l'arbre
uid_note = {}               && éditeur : uid du document -> id de la note
note_uid = {}               && id -> uid
resultats = {}              && recherche : {id, ligne}
favoris_ids = {}
recents_ids = {}
fenpanneau = nul            && panneau de gauche détaché dans sa fenêtre
derniere_frappe = 0         && horloge de la dernière modification (rafraîchissements différés)
a_rafraichir = faux

&& ligne de commande : exports et statistiques sans interface
locale code_cli = LIGNE_DE_COMMANDE()
si code_cli <> nul
  systeme.quitter(code_cli)
finsi

locale depart = systeme.args[1]
si depart = nul ou depart = ""
  depart = reglages.projet
finsi
si depart = nul ou depart = "" ou non EST_DOSSIER_PROJET(depart)
  depart = DOSSIER_DEMO()
finsi
OUVRIR_PROJET_DOSSIER(depart, faux)

essayer
  ui.icone(fichier.joindre(systeme.dossierprogramme(), "wdnotes.png"))
capturer e
finessayer
fen = ui.fenetre{titre = "wdnotes", largeur = 1560, hauteur = 960, disposition = "bordure", sombre = reglages.sombre, ;
                 etat = "agrandie", densite = "compacte"}
fen.marge = 0
fen.espacement = 0
fen.surfermeture = @FERMETURE
fen.surtouchebas = @TOUCHE

barremenus = fen:ajouter(ui.barremenu())
CONSTRUIRE_MENUS(barremenus)
barremenus.surselection = @MENU

&& barre d'outils : panneau · notes · enregistrer · recherche et navigation · consulter, PDF · fil d'Ariane
barre = fen:ajouter(ui.rangee())
barre.ancrage = "haut"
barre.marge = 3
barre.espacement = 2
bpanneau = OUTIL(barre, "<<", @PANNEAU_BASCULER, "Masquer le panneau de gauche (notes, recherche, favoris, fiche)")
bpanneau.largeurfixe = 30
bfenpan = OUTIL(barre, "⧉", @PANNEAU_FENETRE, "Ouvrir le panneau de gauche dans une fenêtre séparée (second écran)")
bfenpan.largeurfixe = 30
ESPACE_BARRE(barre)
OUTIL(barre, "+ Note", @CMD_NOUVELLE_NOTE, "Nouvelle note au même niveau (Ctrl+N)")
OUTIL(barre, "↳ Sous-note", @CMD_NOUVELLE_SOUS_NOTE, "Nouvelle note à l'intérieur de la note courante (Ctrl+Maj+N)")
OUTIL(barre, "Enregistrer", @CMD_ENREGISTRER, "Enregistrer le projet (Ctrl+S) ; l'enregistrement est aussi automatique")
ESPACE_BARRE(barre)
champrech = barre:ajouter(ui.saisie{indication = "Rechercher dans les notes… (Ctrl+F)"})
champrech.largeurfixe = 250
champrech.surchangement = @RECHERCHE
champrech.surtouchebas = @RECHERCHE_TOUCHE
bprec = OUTIL(barre, "◀", @PRECEDENT, "Note précédente (Alt+←)")
bprec.largeurfixe = 28
bsuiv = OUTIL(barre, "▶", @SUIVANT, "Note suivante (Alt+→)")
bsuiv.largeurfixe = 28
bfavori = OUTIL(barre, "☆", @BASCULER_FAVORI, "Ajouter la note aux favoris (Ctrl+D)")
bfavori.largeurfixe = 28
ESPACE_BARRE(barre)
OUTIL(barre, "◉ Consulter", @CMD_CONSULTER, "Relire la note mise en page (Ctrl+E)")
OUTIL(barre, "⇩ PDF", @CMD_PDF_RAPIDE, "Exporter le projet en PDF")
ESPACE_BARRE(barre)
ariane = barre:ajouter(ui.rangee())
ariane.poids = 1
ariane.marge = 0
ariane.espacement = 0
indic = barre:ajouter(ui.etiquette(""))
indic.couleur = "#FBBF24"

&& barre d'état : une ligne fine, collée au bord
pied = fen:ajouter(ui.rangee())
pied.ancrage = "bas"
pied.marge = 2
pied.espacement = 14
pied.hauteurfixe = 22
pied.fond = "#111827"
etat = pied:ajouter(ui.etiquette("Prêt"))
etat.poids = 1
etat.couleur = "#9CA3AF"
lblinfo = pied:ajouter(ui.etiquette(""))
lblinfo.couleur = "#9CA3AF"
lblpos = pied:ajouter(ui.etiquette("Ln 1, Col 1"))
lblpos.couleur = "#9CA3AF"
lblprojet = pied:ajouter(ui.etiquette(""))
lblprojet.couleur = "#6B7280"

&& panneau de gauche | (vues | lexique)
sepg = fen:ajouter(ui.separateur{vertical = vrai, position = reglages.sep_gauche})
sepg.ancrage = "centre"
hote = sepg:ajouter(ui.conteneur("bordure"))
ongletsg = hote:ajouter(ui.onglets())
ongletsg.ancrage = "centre"
pnotes = ongletsg:ajouterpage("Notes", "bordure")
filtre = pnotes:ajouter(ui.saisie{indication = "Filtrer les notes… (titre, texte, #étiquette)"})
filtre.ancrage = "haut"
filtre.surchangement = @FILTRE_CHANGE
arbre = pnotes:ajouter(ui.arbre())
arbre.ancrage = "centre"
arbre.surselection = @ARBRE_CHOIX
arbre.surdoubleclic = @ARBRE_DOUBLE
arbre.surclicdroit = @ARBRE_MENU
bas_arbre = pnotes:ajouter(ui.rangee())
bas_arbre.ancrage = "bas"
bas_arbre.marge = 2
bas_arbre.espacement = 1
OUTIL(bas_arbre, "+", @CMD_NOUVELLE_NOTE, "Nouvelle note au même niveau (Ctrl+N)")
OUTIL(bas_arbre, "↳", @CMD_NOUVELLE_SOUS_NOTE, "Nouvelle sous-note")
OUTIL(bas_arbre, "↑", @CMD_MONTER, "Monter parmi ses sœurs (Alt+↑)")
OUTIL(bas_arbre, "↓", @CMD_DESCENDRE, "Descendre parmi ses sœurs (Alt+↓)")
OUTIL(bas_arbre, "→", @CMD_INDENTER, "Indenter : devient l'enfant de la note précédente")
OUTIL(bas_arbre, "←", @CMD_DESINDENTER, "Désindenter : remonte d'un niveau")
OUTIL(bas_arbre, "⇥", @CMD_DEPLACER_VERS, "Déplacer vers… (choisir le nouveau parent)")
OUTIL(bas_arbre, "✎", @CMD_RENOMMER, "Renommer (les liens [[…]] suivent)")
OUTIL(bas_arbre, "✕", @CMD_SUPPRIMER, "Supprimer la note et ses sous-notes")
prech = ongletsg:ajouterpage("Chercher", "bordure")
lrech = prech:ajouter(ui.liste())
lrech.ancrage = "centre"
lrech.surselection = @RECHERCHE_CHOIX
pfav = ongletsg:ajouterpage("Favoris", "bordure")
lfav = pfav:ajouter(ui.liste())
lfav.ancrage = "centre"
lfav.surselection = @FAVORI_CHOIX
prec = ongletsg:ajouterpage("Récents", "bordure")
lrec = prec:ajouter(ui.liste())
lrec.ancrage = "centre"
lrec.surselection = @RECENT_CHOIX
pfiche = ongletsg:ajouterpage("Fiche", "bordure")
fiche = pfiche:ajouter(ui.markdown(""))
fiche.ancrage = "centre"
fiche.surselection = @LIEN_FICHE

centre = sepg:ajouter(ui.conteneur("bordure"))
centre.marge = 0
centre.espacement = 0
sepd = centre:ajouter(ui.separateur{vertical = vrai, position = reglages.sep_droite})
sepd.ancrage = "centre"
vues = sepd:ajouter(ui.onglets())
vues.surchangement = @VUE_CHANGEE
pconception = vues:ajouterpage("✎ Conception", "bordure")
CONSTRUIRE_CONCEPTION(pconception)
pconsult = vues:ajouterpage("◉ Consultation", "bordure")
CONSTRUIRE_CONSULTATION(pconsult)
pgraphe = vues:ajouterpage("⬡ Graphe", "bordure")
CONSTRUIRE_GRAPHE(pgraphe)
pformats = vues:ajouterpage("¶ Formats", "bordure")
CONSTRUIRE_FORMATS(pformats)
lexhote = sepd:ajouter(ui.conteneur("bordure"))
CONSTRUIRE_LEXIQUE_VUE(lexhote)
si reglages.lexique_masque = vrai
  lexhote.visible = faux
finsi
si reglages.panneau_masque = vrai
  hote.visible = faux
finsi
ETAT_PANNEAU()

PROJET_AFFICHE()
horloge = ui.minuterie(400, @TOP_HORLOGE, vrai)
ui.executer()
&& fenêtre fermée : rien ne doit plus toucher l'interface
en_fermeture = vrai
consultation_doc = nul
cache_consult = nul

&&
&& Outils communs de l'interface
&&

fonction OUTIL(conteneur, libelle, proc, infobulle)
  && bouton de barre d'outils : plat (relief au survol), juste à la taille de son libellé
  locale b = conteneur:ajouter(ui.bouton(libelle, {plat = vrai}))
  b.surclic = proc
  si infobulle <> nul
    b.infobulle = infobulle
  finsi
retourner b

procedure ESPACE_BARRE(barre_)
  && petit blanc entre deux groupes de boutons
  locale e = barre_:ajouter(ui.etiquette(""))
  e.largeurfixe = 10
retourner

procedure STATUT(m)
  essayer
    etat.libelle = m
  capturer e
  finessayer
retourner

fonction DOSSIER_DEMO()
retourner fichier.joindre(systeme.dossierprogramme(), "demo")

&&
&& Réglages (~/.wdnotes-lexis.json)
&&

fonction FICHIER_REGLAGES()
retourner fichier.joindre(fichier.dossierperso(), ".wdnotes-lexis.json")

fonction LIRE_REGLAGES()
  locale r = {projet = "", sombre = faux, sep_gauche = 0.2, sep_droite = 0.72, panneau_masque = faux, lexique_masque = faux, ;
              minicarte = faux, taille = 0, zoom = 0, favoris = {}, projets = {}}
  essayer
    locale f = FICHIER_REGLAGES()
    si fichier.existe(f)
      && décodage exact : les clefs (chemins des projets dans les favoris) gardent leur casse
      locale lu = json.decoder(fichier.lire(f), vrai)
      pour chaque k, v dans lu
        r[k] = v
      suivant
    finsi
  capturer e
  finessayer
  si type(r.favoris) <> "table"
    r.favoris = {}
  finsi
  si type(r.projets) <> "table"
    r.projets = {}
  finsi
  && positions des séparateurs : fractions (0 à 1)
  si type(r.sep_gauche) <> "nombre" ou r.sep_gauche <= 0 ou r.sep_gauche >= 0.8
    r.sep_gauche = 0.2
  finsi
  si type(r.sep_droite) <> "nombre" ou r.sep_droite <= 0.3 ou r.sep_droite >= 1
    r.sep_droite = 0.72
  finsi
retourner r

procedure ECRIRE_REGLAGES
  essayer
    fichier.ecrire(FICHIER_REGLAGES(), json.encoder(reglages, vrai))
  capturer e
  finessayer
retourner

&&
&& Projet
&&

procedure OUVRIR_PROJET_DOSSIER(d, afficher)
  globale projet, courant, historique, poshist, uid_note, note_uid
  locale p = nul
  essayer
    p = CHARGER_PROJET(fichier.absolu(d))
  capturer e
    si afficher
      ui.alerte("Impossible d'ouvrir le projet « " + d + " » :" + car(10) + e, "stop", "wdnotes")
    finsi
    retourner
  finessayer
  si afficher et projet <> nul
    SYNCHRONISER()
    ENREGISTRER_TOUT(faux)
    FERMER_DOCUMENTS()
  finsi
  projet = p
  courant = ""
  historique = {}
  poshist = 0
  uid_note = {}
  note_uid = {}
  reglages.projet = p.dossier
  && projets récents (menu Fichier)
  ENLEVER(reglages.projets, p.dossier)
  inserer(reglages.projets, p.dossier, 1)
  tantque #reglages.projets > 8
    retirer(reglages.projets)
  fintantque
  ECRIRE_REGLAGES()
  si afficher
    PROJET_AFFICHE()
  finsi
retourner

&& Remplit toutes les vues pour le projet ouvert.
procedure PROJET_AFFICHE
  fen.titre = "wdnotes — " + projet.titre
  lblprojet.libelle = "📁 " + projet.dossier
  ARBRE_NOTES()
  FAVORIS()
  RECENTS()
  NOMS_COMPLETION()
  FORMATS_RAFRAICHIR()
  locale premiere = projet.principale
  si premiere = "" ou projet.notes[premiere] = nul
    locale ids = PREORDRE(projet)
    premiere = sisinon(#ids > 0, ids[1], "")
  finsi
  si premiere <> ""
    ALLER_NOTE(premiere, "projet")
  sinon
    FICHE_PROJET()
  finsi
  LEXIQUE_RAFRAICHIR()
  STATUT("Projet ouvert : " + projet.dossier + " — " + #PREORDRE(projet) + " notes")
retourner

fonction NOTE_COURANTE()
retourner NOTE(projet, courant)

procedure MARQUER_SALE
  globale sale
  sale = vrai
  indic.libelle = "● modifié"
retourner

&& Enregistre le projet (texte des éditeurs compris).
procedure ENREGISTRER_TOUT(message)
  globale sale
  SYNCHRONISER()
  essayer
    ENREGISTRER_PROJET(projet, vrai)
  capturer e
    ui.alerte("Échec de l'enregistrement :" + car(10) + e, "stop", "wdnotes")
    retourner
  finessayer
  pour chaque uid, id dans uid_note
    essayer
      ed:marquer(faux, uid)
    capturer e
    finessayer
  suivant
  sale = faux
  indic.libelle = ""
  && le lexique suit les textes enregistrés (pas pendant la fermeture)
  si lexhote.visible et non en_fermeture
    LEXIQUE_RAFRAICHIR()
  finsi
  si message
    STATUT("Projet enregistré : " + projet.dossier)
  finsi
retourner

procedure CMD_ENREGISTRER(ev)
  ENREGISTRER_TOUT(vrai)
retourner

&&
&& Minuterie : rafraîchissements différés après la frappe, enregistrement automatique
&&

procedure TOP_HORLOGE(ev)
  globale a_rafraichir, lex_a_rafraichir
  si en_fermeture
    retourner
  finsi
  TACHES_RELEVER()
  si a_rafraichir et systeme.horloge() - derniere_frappe > 0.6
    a_rafraichir = faux
    APRES_FRAPPE()
  finsi
  && lexique tenu à jour pendant la saisie (en tâche de fond), après une pause plus longue
  si lex_a_rafraichir et systeme.horloge() - derniere_frappe > 1.5 et fil_calcul <> faux et fil_calcul <> nul
    lex_a_rafraichir = faux
    TACHE_PROJET()
  finsi
  && enregistrement automatique : 20 s après la dernière modification
  si sale et systeme.horloge() - derniere_frappe > 20
    ENREGISTRER_TOUT(faux)
    STATUT("Enregistrement automatique — " + heure())
  finsi
retourner

&&
&& Fermeture et clavier
&&

&& Fermeture (case de fermeture, Cmd+Q ou Fichier › Quitter) : une seule fois. La minuterie
&& est arrêtée d'abord ; l'enregistrement ne rafraîchit plus le lexique ; le panneau détaché
&& est fermé sans être remis dans la fenêtre principale.
procedure FERMETURE(ev)
  globale en_fermeture, fenpanneau
  si en_fermeture
    retourner
  finsi
  en_fermeture = vrai
  essayer
    si horloge <> nul
      horloge:arreter()
    finsi
  capturer e
  finessayer
  TACHES_ARRETER()
  essayer
    reglages.sep_gauche = nombre(sepg.valeur)
    reglages.sep_droite = nombre(sepd.valeur)
    reglages.panneau_masque = fenpanneau = nul et non hote.visible
    reglages.lexique_masque = non lexhote.visible
  capturer e
  finessayer
  essayer
    ECRIRE_REGLAGES()
  capturer e
  finessayer
  essayer
    ENREGISTRER_TOUT(faux)
  capturer e
  finessayer
  si fenpanneau <> nul
    locale fp = fenpanneau
    fenpanneau = nul
    essayer
      fp:fermer()
    capturer e
    finessayer
  finsi
retourner

fonction AVEC_CTRL(m)
retourner m <> nul et ((m % 256) >= 64 ou (m % 4096) >= 1024)

fonction AVEC_MAJ(m)
retourner m <> nul et (m % 4) > 0

fonction AVEC_ALT(m)
retourner m <> nul et (m % 1024) >= 256

procedure TOUCHE(ev)
  locale m = ev.modificateurs
  locale ctrl = AVEC_CTRL(m)
  locale maj = AVEC_MAJ(m)
  locale alt = AVEC_ALT(m)
  locale k = ev.touche
  faire cas
  cas ctrl et k = 115              && S
    ENREGISTRER_TOUT(vrai)
  cas ctrl et k = 110              && N
    si maj
      CMD_NOUVELLE_SOUS_NOTE(nul)
    sinon
      CMD_NOUVELLE_NOTE(nul)
    finsi
  cas ctrl et k = 102              && F
    ongletsg.valeur = 2
    champrech:focus()
  cas ctrl et k = 101              && E
    CMD_CONSULTER(nul)
  cas ctrl et k = 100              && D (dans l'éditeur : dupliquer la ligne)
    si VUE_ACTIVE() <> 1
      BASCULER_FAVORI(nul)
    finsi
  cas ctrl et k = 98               && B
    MD_ACTION("bold")
  cas ctrl et k = 105              && I
    MD_ACTION("italic")
  cas ctrl et k = 107              && K
    MD_ACTION("note")
  cas ctrl et k = 114              && R : rechercher / remplacer dans la note
    REMPLACER_DANS_NOTE()
  cas ctrl et k = 116              && T : formats et modèles
    vues.valeur = 4
  cas ctrl et k = 103              && G : graphe
    vues.valeur = 3
  cas alt et k = 1073741904        && Alt+←
    PRECEDENT(nul)
  cas alt et k = 1073741903        && Alt+→
    SUIVANT(nul)
  cas alt et k = 1073741906        && Alt+↑
    CMD_MONTER(nul)
  cas alt et k = 1073741905        && Alt+↓
    CMD_DESCENDRE(nul)
  cas k = 1073741886               && F5 : actualiser la consultation
    CMD_CONSULTER(nul)
  cas k = 1073741883               && F2 : renommer
    CMD_RENOMMER(nul)
  fincas
retourner

&&
&& Navigation : note courante, fil d'Ariane, historique, favoris, récents
&&

procedure ALLER_NOTE(id, origine)
  globale courant, poshist, historique, recents_ids
  si id = nul ou projet.notes[id] = nul
    retourner
  finsi
  courant = id
  si origine <> "historique"
    tantque #historique > poshist
      retirer(historique)
    fintantque
    si #historique = 0 ou historique[#historique] <> id
      inserer(historique, id)
    finsi
    poshist = #historique
  finsi
  ENLEVER(recents_ids, id)
  inserer(recents_ids, id, 1)
  tantque #recents_ids > 30
    retirer(recents_ids)
  fintantque
  RECENTS()
  SELECTION_ARBRE(id)
  TRACER_ARIANE()
  bfavori.libelle = sisinon(EST_FAVORI(id), "★", "☆")
  si origine <> "editeur"
    OUVRIR_DANS_EDITEUR(id)
  finsi
  BANDEAU_NOTE()
  FICHE_NOTE(id)
  INFOS_NOTE()
  PLAN_NOTE()
  si VUE_ACTIVE() = 2 et origine <> "consultation"
    CONSULTATION_VERS_NOTE(id)
  finsi
  si VUE_ACTIVE() = 3
    GRAPHE_SELECTION(id)
  finsi
  FORMATS_CIBLE_NOTE(id, faux)
retourner

procedure PRECEDENT(ev)
  globale poshist
  si poshist > 1
    poshist -= 1
    ALLER_NOTE(historique[poshist], "historique")
  finsi
retourner

procedure SUIVANT(ev)
  globale poshist
  si poshist < #historique
    poshist += 1
    ALLER_NOTE(historique[poshist], "historique")
  finsi
retourner

procedure TRACER_ARIANE
  globale miettes
  si miettes <> nul
    pour chaque m dans miettes
      m.ctl:detruire()
    suivant
  finsi
  miettes = {}
  locale l0 = ariane:ajouter(ui.etiquette(" ⌂ "))
  l0.couleur = "#6B7280"
  inserer(miettes, {ctl = l0})
  si courant = "" ou projet.notes[courant] = nul
    locale l1 = ariane:ajouter(ui.etiquette(projet.titre))
    l1.couleur = "#9CA3AF"
    inserer(miettes, {ctl = l1})
    retourner
  finsi
  locale ids = CHAINE_IDS(projet, courant)
  pour i = 1 a #ids
    locale n = projet.notes[ids[i]]
    locale b = ariane:ajouter(ui.bouton(COUPER(n.titre, 34), {plat = vrai}))
    b.surclic = @ARIANE_CLIC
    b.infobulle = n.titre
    si i = #ids
      b.couleur = "#93C5FD"
    finsi
    inserer(miettes, {ctl = b, id = ids[i]})
    si i < #ids
      locale sepm = ariane:ajouter(ui.etiquette("›"))
      sepm.couleur = "#6B7280"
      inserer(miettes, {ctl = sepm})
    finsi
  suivant
retourner

procedure ARIANE_CLIC(ev)
  pour chaque m dans miettes
    si m.id <> nul et ev.id = m.ctl
      ALLER_NOTE(m.id, "ariane")
      retourner
    finsi
  suivant
retourner

fonction LISTE_FAVORIS()
  locale l = reglages.favoris[projet.dossier]
  si l = nul
    l = {}
    reglages.favoris[projet.dossier] = l
  finsi
retourner l

fonction EST_FAVORI(id)
retourner INDICE(LISTE_FAVORIS(), id) > 0

procedure BASCULER_FAVORI(ev)
  si courant = ""
    retourner
  finsi
  locale l = LISTE_FAVORIS()
  si EST_FAVORI(courant)
    ENLEVER(l, courant)
    bfavori.libelle = "☆"
    STATUT("Retirée des favoris : " + projet.notes[courant].titre)
  sinon
    inserer(l, courant)
    bfavori.libelle = "★"
    STATUT("Ajoutée aux favoris : " + projet.notes[courant].titre)
  finsi
  ECRIRE_REGLAGES()
  FAVORIS()
retourner

procedure FAVORIS
  globale favoris_ids
  lfav:vider()
  favoris_ids = {}
  pour chaque id dans LISTE_FAVORIS()
    si projet.notes[id] <> nul
      lfav:ajouter("★ " + projet.notes[id].titre)
      inserer(favoris_ids, id)
    finsi
  suivant
retourner

procedure FAVORI_CHOIX(ev)
  si ev.index >= 1 et ev.index <= #favoris_ids
    ALLER_NOTE(favoris_ids[ev.index], "favori")
  finsi
retourner

procedure RECENTS
  globale recents_aff
  lrec:vider()
  recents_aff = {}
  pour chaque id dans recents_ids
    si projet.notes[id] <> nul
      lrec:ajouter("🕘 " + projet.notes[id].titre)
      inserer(recents_aff, id)
    finsi
  suivant
retourner

procedure RECENT_CHOIX(ev)
  si ev.index >= 1 et ev.index <= #recents_aff
    ALLER_NOTE(recents_aff[ev.index], "recent")
  finsi
retourner

&&
&& Arbre des notes
&&

&& Libellé d'une note dans l'arbre : marques ★ (principale), ◈ (lexique), étiquettes.
fonction LIBELLE_ARBRE(id)
  locale n = projet.notes[id]
  locale l = n.titre
  si id = projet.principale
    l = l + "  ★"
  finsi
  si id = projet.lexique
    l = l + "  ◈"
  finsi
  pour chaque e dans n.etiquettes
    l = l + "  #" + e
  suivant
retourner remplacertexte(l, ui.sep, "/")

procedure ARBRE_NOTES
  globale noeuds, chemins, maj_ui
  maj_ui = vrai
  arbre:vider()
  noeuds = {}
  chemins = {}
  locale q = rogner(sisinon(filtre.valeur = nul, "", filtre.valeur))
  locale garder = nul
  si q <> ""
    && notes retenues par le filtre et leurs ancêtres (pour garder le repère)
    garder = {}
    pour chaque id, v dans FILTRER_NOTES(projet, remplacertexte(q, "#", ""))
      pour chaque a dans CHAINE_IDS(projet, id)
        garder[a] = vrai
      suivant
    suivant
  finsi
  pour chaque id dans PREORDRE(projet)
    si garder = nul ou garder[id] <> nul
      locale n = projet.notes[id]
      locale ch = LIBELLE_ARBRE(id)
      si n.parent <> "" et chemins[n.parent] <> nul
        ch = chemins[n.parent] + ui.sep + ch
      finsi
      && deux sœurs de même titre : chemin rendu unique
      tantque noeuds[ch] <> nul
        ch = ch + " "
      fintantque
      chemins[id] = ch
      noeuds[ch] = id
      arbre:ajouter(ch)
    finsi
  suivant
  pour chaque id dans PREORDRE(projet)
    si chemins[id] <> nul et #projet.notes[id].enfants > 0
      arbre:deplier(chemins[id])
    finsi
  suivant
  si courant <> "" et chemins[courant] <> nul
    arbre:selectionner(chemins[courant])
  finsi
  maj_ui = faux
retourner

procedure SELECTION_ARBRE(id)
  globale maj_ui
  si chemins[id] <> nul
    maj_ui = vrai
    essayer
      arbre:selectionner(chemins[id])
    capturer e
    finessayer
    maj_ui = faux
  finsi
retourner

procedure FILTRE_CHANGE(ev)
  ARBRE_NOTES()
retourner

fonction MENU_ARBRE()
retourner {"Nouvelle note", "Nouvelle sous-note", "Renommer…", "-", "Monter", "Descendre", "Indenter (devient enfant)", ;
           "Désindenter (remonte d'un niveau)", "Déplacer vers…", "-", "Étiquettes…", "Format…", ;
           "Définir comme note principale ★", "Définir comme note lexique ◈", "-", "Consulter", "Ajouter aux favoris", "Supprimer…"}

procedure ARBRE_CHOIX(ev)
  si maj_ui
    retourner
  finsi
  && un choix du menu contextuel arrive aussi ici
  si INDICE(MENU_ARBRE(), ev.texte) > 0
    COMMANDE_NOTE(ev.texte)
    retourner
  finsi
  locale id = noeuds[ev.texte]
  si id <> nul et id <> courant
    ALLER_NOTE(id, "arbre")
  finsi
retourner

procedure ARBRE_DOUBLE(ev)
  locale id = noeuds[arbre.valeur]
  si id <> nul
    ALLER_NOTE(id, "arbre")
    vues.valeur = 2
  finsi
retourner

procedure ARBRE_MENU(ev)
  si ev.texte <> nul et noeuds[ev.texte] <> nul et noeuds[ev.texte] <> courant
    ALLER_NOTE(noeuds[ev.texte], "arbre")
  finsi
  arbre:menucontextuel(MENU_ARBRE())
retourner

&&
&& Commandes sur les notes (arbre, menu Note, barre d'outils)
&&

procedure COMMANDE_NOTE(choix)
  faire cas
  cas choix = "Nouvelle note"
    CMD_NOUVELLE_NOTE(nul)
  cas choix = "Nouvelle sous-note"
    CMD_NOUVELLE_SOUS_NOTE(nul)
  cas courant = ""
    retourner
  cas choix = "Renommer…"
    CMD_RENOMMER(nul)
  cas choix = "Monter"
    CMD_MONTER(nul)
  cas choix = "Descendre"
    CMD_DESCENDRE(nul)
  cas commencepar(choix, "Indenter")
    CMD_INDENTER(nul)
  cas commencepar(choix, "Désindenter")
    CMD_DESINDENTER(nul)
  cas choix = "Déplacer vers…"
    CMD_DEPLACER_VERS(nul)
  cas choix = "Étiquettes…"
    CMD_ETIQUETTES()
  cas choix = "Format…"
    FORMATS_CIBLE_NOTE(courant, vrai)
    vues.valeur = 4
  cas commencepar(choix, "Définir comme note principale")
    projet.principale = courant
    MARQUER_SALE()
    ARBRE_NOTES()
    STATUT("Note principale : " + projet.notes[courant].titre)
  cas commencepar(choix, "Définir comme note lexique")
    projet.lexique = courant
    MARQUER_SALE()
    ARBRE_NOTES()
    LEXIQUE_RAFRAICHIR()
    STATUT("Note lexique : " + projet.notes[courant].titre)
  cas choix = "Consulter"
    vues.valeur = 2
  cas choix = "Ajouter aux favoris"
    BASCULER_FAVORI(nul)
  cas choix = "Supprimer…"
    CMD_SUPPRIMER(nul)
  fincas
retourner

procedure CMD_NOUVELLE_NOTE(ev)
  NOUVELLE_NOTE(faux)
retourner

procedure CMD_NOUVELLE_SOUS_NOTE(ev)
  NOUVELLE_NOTE(vrai)
retourner

procedure NOUVELLE_NOTE(enfant)
  locale t = ui.demander(sisinon(enfant, "Titre de la nouvelle sous-note :", "Titre de la nouvelle note :"), "Nouvelle note")
  si t = nul ou rogner(t) = ""
    retourner
  finsi
  SYNCHRONISER()
  locale parent = ""
  locale apres = ""
  si courant <> ""
    si enfant
      parent = courant
    sinon
      parent = projet.notes[courant].parent
      apres = courant
    finsi
  finsi
  locale id = AJOUTER_NOTE(projet, rogner(t), parent, apres, "")
  ENREGISTRER_NOTE(projet, id)
  MARQUER_SALE()
  ENREGISTRER_TOUT(faux)
  ARBRE_NOTES()
  NOMS_COMPLETION()
  ALLER_NOTE(id, "nouvelle")
  vues.valeur = 1
  ALLER_LIGNE(3)
  STATUT("Note créée : " + rogner(t))
retourner

procedure APRES_DEPLACEMENT(ok, message)
  si ok
    MARQUER_SALE()
    ARBRE_NOTES()
    TRACER_ARIANE()
    BANDEAU_NOTE()
    STATUT(message)
  finsi
retourner

procedure CMD_MONTER(ev)
  si courant <> ""
    APRES_DEPLACEMENT(MONTER_NOTE(projet, courant), "Note montée.")
  finsi
retourner

procedure CMD_DESCENDRE(ev)
  si courant <> ""
    APRES_DEPLACEMENT(DESCENDRE_NOTE(projet, courant), "Note descendue.")
  finsi
retourner

procedure CMD_INDENTER(ev)
  si courant <> ""
    APRES_DEPLACEMENT(INDENTER_NOTE(projet, courant), "La note est devenue une sous-note.")
  finsi
retourner

procedure CMD_DESINDENTER(ev)
  si courant <> ""
    APRES_DEPLACEMENT(DESINDENTER_NOTE(projet, courant), "La note est remontée d'un niveau.")
  finsi
retourner

procedure CMD_DEPLACER_VERS(ev)
  si courant = ""
    retourner
  finsi
  locale libs = {"(racine du projet)"}
  locale ids = {""}
  pour chaque id dans PREORDRE(projet)
    si id <> courant et non EST_ANCETRE(projet, courant, id)
      inserer(libs, repliquer("    ", PROFONDEUR(projet, id)) + projet.notes[id].titre)
      inserer(ids, id)
    finsi
  suivant
  locale k = CHOISIR("Déplacer la note", "Nouveau parent de « " + projet.notes[courant].titre + " » :", libs)
  si k > 0
    APRES_DEPLACEMENT(DEPLACER_NOTE(projet, courant, ids[k], 0), "Note déplacée sous « " + sisinon(ids[k] = "", "la racine", ;
                      sisinon(ids[k] = "", "", projet.notes[ids[k]].titre)) + " ».")
  finsi
retourner

procedure CMD_RENOMMER(ev)
  si courant = ""
    retourner
  finsi
  SYNCHRONISER()
  locale n = projet.notes[courant]
  locale t = ui.demander("Nouveau titre (les liens [[…]] des autres notes seront mis à jour) :", n.titre)
  si t = nul ou rogner(t) = "" ou rogner(t) = n.titre
    retourner
  finsi
  locale changees = RENOMMER_NOTE(projet, courant, rogner(t), vrai)
  RECHARGER_EDITEURS(changees)
  MARQUER_SALE()
  ARBRE_NOTES()
  TRACER_ARIANE()
  NOMS_COMPLETION()
  STATUT("Note renommée ; " + max(#changees - 1, 0) + " autre(s) note(s) mise(s) à jour.")
retourner

procedure CMD_SUPPRIMER(ev)
  globale courant
  si courant = ""
    retourner
  finsi
  locale n = projet.notes[courant]
  locale nb = #DESCENDANTS(projet, courant)
  si non ui.confirmer("Supprimer « " + n.titre + " »" + sisinon(nb > 0, " et ses " + nb + " sous-note(s)", "") + " ?", "attention")
    retourner
  finsi
  SYNCHRONISER()
  locale suivante = n.parent
  locale fratrie = FRERES(projet, courant)
  locale k = INDICE(fratrie, courant)
  si k > 1
    suivante = fratrie[k - 1]
  sinonsi k < #fratrie
    suivante = fratrie[k + 1]
  finsi
  pour chaque d dans DESCENDANTS(projet, courant)
    FERMER_NOTE_EDITEUR(d)
  suivant
  FERMER_NOTE_EDITEUR(courant)
  SUPPRIMER_NOTE(projet, courant)
  courant = ""
  ENREGISTRER_TOUT(faux)
  ARBRE_NOTES()
  NOMS_COMPLETION()
  si suivante <> "" et projet.notes[suivante] <> nul
    ALLER_NOTE(suivante, "suppression")
  finsi
  STATUT("Note supprimée.")
retourner

procedure CMD_ETIQUETTES
  locale n = projet.notes[courant]
  locale dispo = TOUTES_ETIQUETTES(projet)
  locale s = ui.demander("Étiquettes de « " + n.titre + " », séparées par des virgules." + car(10) + ;
                         "Disponibles : " + joindre(dispo, ", "), joindre(n.etiquettes, ", "))
  si s = nul
    retourner
  finsi
  locale l = {}
  pour chaque x dans decouper(s, ",")
    locale e = rogner(remplacertexte(x, "#", ""))
    si e <> "" et INDICE(l, e) = 0
      inserer(l, e)
    finsi
  suivant
  n.etiquettes = l
  MARQUER_SALE()
  ARBRE_NOTES()
  BANDEAU_NOTE()
  FICHE_NOTE(courant)
  STATUT("Étiquettes : " + sisinon(#l = 0, "aucune", joindre(l, ", ")))
retourner

&&
&& Choix dans une liste (fenêtre modale avec filtre) : index choisi, 0 si annulé
&&

fonction CHOISIR(titre, message, elements)
  globale choix_etat
  choix_etat = {ouvert = vrai, resultat = 0, elements = elements, visibles = {}}
  locale f = ui.fenetre{titre = titre, largeur = 460, hauteur = 520, disposition = "bordure", parent = fen, modale = vrai, ;
                        sombre = reglages.sombre, densite = "compacte"}
  choix_etat.fen = f
  f.surfermeture = @CHOIX_FERME
  locale haut_ = f:ajouter(ui.colonne())
  haut_.ancrage = "haut"
  haut_:ajouter(ui.etiquette(message))
  locale fl = haut_:ajouter(ui.saisie{indication = "Filtrer…"})
  fl.surchangement = @CHOIX_FILTRE
  fl.surtouchebas = @CHOIX_TOUCHE
  choix_etat.filtre = fl
  locale l = f:ajouter(ui.liste())
  l.ancrage = "centre"
  l.surdoubleclic = @CHOIX_OK
  choix_etat.liste = l
  locale b = f:ajouter(ui.rangee())
  b.ancrage = "bas"
  locale ba = b:ajouter(ui.bouton("Annuler", {annuler = vrai}))
  ba.surclic = @CHOIX_ANNULER
  locale bo = b:ajouter(ui.bouton("Choisir", {defaut = vrai}))
  bo.surclic = @CHOIX_OK
  CHOIX_REMPLIR("")
  fl:focus()
  tantque choix_etat.ouvert
    systeme.attendre(0.05)
  fintantque
retourner choix_etat.resultat

procedure CHOIX_REMPLIR(q)
  locale l = choix_etat.liste
  l:vider()
  choix_etat.visibles = {}
  locale pq = PLIER(rogner(q))
  pour i = 1 a #choix_etat.elements
    si pq = "" ou pq $ PLIER(choix_etat.elements[i])
      l:ajouter(choix_etat.elements[i])
      inserer(choix_etat.visibles, i)
    finsi
  suivant
  si #choix_etat.visibles > 0
    l:selectionner(1)
  finsi
retourner

procedure CHOIX_FILTRE(ev)
  CHOIX_REMPLIR(choix_etat.filtre.valeur)
retourner

procedure CHOIX_TOUCHE(ev)
  si ev.touche = 13
    CHOIX_OK(nul)
  finsi
retourner

procedure CHOIX_OK(ev)
  locale k = choix_etat.liste:selection()
  si k <> nul et k >= 1 et k <= #choix_etat.visibles
    choix_etat.resultat = choix_etat.visibles[k]
  finsi
  choix_etat.ouvert = faux
  choix_etat.fen:fermer()
retourner

procedure CHOIX_ANNULER(ev)
  choix_etat.resultat = 0
  choix_etat.ouvert = faux
  choix_etat.fen:fermer()
retourner

procedure CHOIX_FERME(ev)
  choix_etat.ouvert = faux
retourner

&&
&& Recherche dans toutes les notes
&&

procedure RECHERCHE(ev)
  globale resultats, version_recherche
  version_recherche = sisinon(version_recherche = nul, 0, version_recherche) + 1
  locale v = version_recherche
  locale q = rogner(sisinon(champrech.valeur = nul, "", champrech.valeur))
  si #q < 2
    lrech:vider()
    resultats = {}
    retourner
  finsi
  SYNCHRONISER()
  locale lgs = RECHERCHER_NOTES(projet, q)
  si v <> version_recherche
    retourner
  finsi
  lrech:vider()
  resultats = {}
  pour chaque r dans lgs
    lrech:ajouter(projet.notes[r.id].titre + " · L" + r.ligne + " · " + COUPER(UNE_LIGNE(r.texte), 90))
    inserer(resultats, r)
  suivant
  ongletsg.valeur = 2
  STATUT(chaine(#resultats) + " ligne(s) contiennent « " + q + " »")
retourner

procedure RECHERCHE_TOUCHE(ev)
  si ev.touche = 13 et #resultats > 0
    ALLER_RESULTAT(resultats[1])
  finsi
retourner

procedure RECHERCHE_CHOIX(ev)
  si ev.index >= 1 et ev.index <= #resultats
    ALLER_RESULTAT(resultats[ev.index])
  finsi
retourner

procedure ALLER_RESULTAT(r)
  ALLER_NOTE(r.id, "recherche")
  vues.valeur = 1
  ALLER_LIGNE(r.ligne)
retourner

&&
&& Fiche de la note (panneau de gauche) et bandeau
&&

procedure FICHE_NOTE(id)
  locale n = projet.notes[id]
  si n = nul
    retourner
  finsi
  locale md = {}
  inserer(md, "# " + n.titre)
  locale ids = CHAINE_IDS(projet, id)
  locale ch = {}
  pour chaque x dans ids
    inserer(ch, projet.notes[x].titre)
  suivant
  inserer(md, "*" + joindre(ch, " › ") + "*")
  inserer(md, "")
  locale marques = {}
  si id = projet.principale
    inserer(marques, "★ note principale")
  finsi
  si id = projet.lexique
    inserer(marques, "◈ note lexique")
  finsi
  si #marques > 0
    inserer(md, joindre(marques, " · "))
    inserer(md, "")
  finsi
  inserer(md, "- **Format** : " + FORMAT_EFFECTIF(projet, id) + " (" + ORIGINE_FORMAT(projet, id) + ")")
  inserer(md, "- **Étiquettes** : " + sisinon(#n.etiquettes = 0, "—", "#" + joindre(n.etiquettes, " #")))
  inserer(md, "- **Mots** : " + NB_MOTS(n.texte) + " · **Sous-notes** : " + #DESCENDANTS(projet, id))
  inserer(md, "- **Créée** : " + remplacertexte(gauche(n.cree, 16), "T", " "))
  inserer(md, "- **Modifiée** : " + remplacertexte(gauche(n.modifie, 16), "T", " "))
  inserer(md, "- **Fichier** : `notes/" + id + ".md`")
  inserer(md, "")
  locale sortants = LIENS_SORTANTS(projet, id)
  inserer(md, "### → Cite (" + #sortants + ")")
  pour chaque x dans sortants
    inserer(md, "- [" + projet.notes[x].titre + "](wdn:" + x + ")")
  suivant
  locale entrants = RETROLIENS(projet, id)
  inserer(md, "")
  inserer(md, "### ← Citée par (" + #entrants + ")")
  pour chaque x dans entrants
    inserer(md, "- [" + projet.notes[x].titre + "](wdn:" + x + ")")
  suivant
  locale absentes = {}
  pour chaque c dans CIBLES_WIKI(n.texte)
    si TROUVER_PAR_TITRE(projet, c) = "" et INDICE(absentes, c) = 0
      inserer(absentes, c)
    finsi
  suivant
  si #absentes > 0
    inserer(md, "")
    inserer(md, "### ⚠ Liens vers des notes absentes")
    pour chaque c dans absentes
      inserer(md, "- " + c + " — [créer](wdn-creer:" + c + ")")
    suivant
  finsi
  inserer(md, "")
  inserer(md, "> " + EXTRAIT(n.texte, 240))
  fiche.valeur = joindre(md, car(10))
retourner

procedure FICHE_PROJET
  locale s = STATISTIQUES(projet)
  fiche.valeur = joindre({"# " + projet.titre, "", "- **" + s.notes + "** notes, **" + s.mots + "** mots", ;
                          "- **" + s.liens + "** liens entre notes, **" + s.orphelins + "** vers des notes absentes", ;
                          "- **" + s.etiquettes + "** étiquettes", "", "Créez une note avec **＋ Note** (Ctrl+N)."}, car(10))
retourner

procedure LIEN_FICHE(ev)
  locale u = ev.texte
  faire cas
  cas commencepar(u, "wdn:")
    ALLER_NOTE(souschaine(u, 5), "fiche")
  cas commencepar(u, "wdn-creer:")
    CREER_DEPUIS_LIEN(souschaine(u, 11))
  cas commencepar(u, "http")
    OUVRIR_URL(u)
  fincas
retourner

&& Note absente citée par [[titre]] : la créer comme sous-note de la note courante.
procedure CREER_DEPUIS_LIEN(titre)
  si non ui.confirmer("La note « " + titre + " » n'existe pas encore." + car(10) + "La créer comme sous-note de « " + ;
                      projet.notes[courant].titre + " » ?", "question")
    retourner
  finsi
  SYNCHRONISER()
  locale id = AJOUTER_NOTE(projet, titre, courant, "", "")
  ENREGISTRER_NOTE(projet, id)
  ENREGISTRER_TOUT(faux)
  ARBRE_NOTES()
  NOMS_COMPLETION()
  ALLER_NOTE(id, "nouvelle")
  vues.valeur = 1
retourner

procedure OUVRIR_URL(u)
  locale pf = systeme.plateforme()
  essayer
    faire cas
    cas pf = "macosx"
      systeme.executer("open '" + u + "'")
    cas pf = "windows"
      systeme.executer('start "" "' + u + '"')
    autrement
      systeme.executer("xdg-open '" + u + "' >/dev/null 2>&1 &")
    fincas
    STATUT("Ouvert dans le navigateur : " + u)
  capturer e
    STATUT("Impossible d'ouvrir " + u)
  finessayer
retourner

&& Barre d'état : format, étiquettes, mots, liens.
&& Barre d'état de la note : format et étiquettes tout de suite ; mots et liens depuis les
&& dernières réponses de la tâche de fond (info_note_fond, retro_comptes).
procedure INFOS_AFFICHER
  locale n = NOTE_COURANTE()
  si n = nul
    lblinfo.libelle = ""
    retourner
  finsi
  locale et_ = sisinon(#n.etiquettes = 0, "", " · #" + joindre(n.etiquettes, " #"))
  locale lib = "¶ " + FORMAT_EFFECTIF(projet, courant) + et_
  si info_note_fond <> nul et info_note_fond.id = courant
    lib += " · " + info_note_fond.mots + " mots"
    si info_note_fond.sortants <> nul
      lib += " · " + info_note_fond.sortants + " liens sortants"
    finsi
  finsi
  si retro_comptes <> nul
    lib += " · " + sisinon(retro_comptes[courant] = nul, 0, retro_comptes[courant]) + " entrants"
  finsi
  lblinfo.libelle = lib
retourner

procedure INFOS_NOTE
  && en tâche de fond quand c'est possible
  si TACHE_NOTE()
    retourner
  finsi
  locale n = NOTE_COURANTE()
  si n = nul
    lblinfo.libelle = ""
    retourner
  finsi
  locale txt = n.texte
  si note_uid[courant] <> nul
    txt = ed:texte(note_uid[courant])
  finsi
  locale et_ = sisinon(#n.etiquettes = 0, "", " · #" + joindre(n.etiquettes, " #"))
  lblinfo.libelle = "¶ " + FORMAT_EFFECTIF(projet, courant) + et_ + " · " + NB_MOTS(txt) + " mots · " + ;
                    #LIENS_SORTANTS(projet, courant) + " liens sortants · " + #RETROLIENS(projet, courant) + " entrants"
retourner

&&
&& Panneau de gauche : visible (<<), masqué (>>) ou détaché dans sa fenêtre (⧉)
&&

procedure ETAT_PANNEAU
  si fenpanneau <> nul
    bpanneau.libelle = ">>"
    bpanneau.infobulle = "Remettre le panneau à gauche (ferme sa fenêtre)"
    bfenpan.libelle = "⧈"
    bfenpan.infobulle = "Remettre le panneau dans la fenêtre principale"
  sinonsi hote.visible
    bpanneau.libelle = "<<"
    bpanneau.infobulle = "Masquer le panneau de gauche : toute la place pour l'édition"
    bfenpan.libelle = "⧉"
    bfenpan.infobulle = "Ouvrir le panneau de gauche dans une fenêtre séparée (second écran)"
  sinon
    bpanneau.libelle = ">>"
    bpanneau.infobulle = "Réafficher le panneau de gauche (à sa taille précédente)"
    bfenpan.libelle = "⧉"
    bfenpan.infobulle = "Ouvrir le panneau de gauche dans une fenêtre séparée (second écran)"
  finsi
retourner

procedure PANNEAU_BASCULER(ev)
  si fenpanneau <> nul
    PANNEAU_RATTACHER()
    retourner
  finsi
  hote.visible = non hote.visible
  ETAT_PANNEAU()
retourner

procedure LEXIQUE_BASCULER(ev)
  lexhote.visible = non lexhote.visible
  si lexhote.visible
    LEXIQUE_RAFRAICHIR()
  finsi
retourner

procedure PANNEAU_FENETRE(ev)
  globale fenpanneau
  si fenpanneau <> nul
    PANNEAU_RATTACHER()
    retourner
  finsi
  fenpanneau = ui.fenetre{titre = "wdnotes — Notes, recherche et fiche", largeur = 420, hauteur = 900, disposition = "bordure", ;
                          sombre = reglages.sombre, densite = "compacte"}
  fenpanneau.marge = 0
  fenpanneau.surfermeture = @PANNEAU_FERME
  fenpanneau.surtouchebas = @TOUCHE
  fenpanneau:ajouter(ongletsg)
  hote.visible = faux
  ETAT_PANNEAU()
  STATUT("Panneau détaché : fermez sa fenêtre (ou ⧈ / >>) pour le remettre à gauche.")
retourner

procedure PANNEAU_RATTACHER
  globale fenpanneau
  locale f = fenpanneau
  fenpanneau = nul
  hote:ajouter(ongletsg)
  hote.visible = vrai
  si f <> nul
    essayer
      f:fermer()
    capturer e
    finessayer
  finsi
  ETAT_PANNEAU()
  STATUT("Panneau remis à gauche.")
retourner

procedure PANNEAU_FERME(ev)
  globale fenpanneau
  si fenpanneau <> nul et non en_fermeture
    fenpanneau = nul
    hote:ajouter(ongletsg)
    hote.visible = vrai
    ETAT_PANNEAU()
    STATUT("Panneau remis à gauche.")
  finsi
retourner

&&
&& Vues centrales
&&

procedure VUE_CHANGEE(ev)
  si maj_ui
    retourner
  finsi
  SYNCHRONISER()
  locale v = VUE_ACTIVE()
  faire cas
  cas v = 2
    ACTUALISER_CONSULTATION(vrai)
  cas v = 3
    GRAPHE_CONSTRUIRE(faux)
  cas v = 4
    FORMATS_CIBLE_NOTE(courant, faux)
    FORMATS_RAFRAICHIR()
  fincas
  si sale
    ENREGISTRER_TOUT(faux)
  finsi
retourner

&& Onglet affiché au centre : 1 conception, 2 consultation, 3 graphe, 4 formats.
fonction VUE_ACTIVE()
  locale v = nombre(vues.valeur)
retourner sisinon(v = nul, 1, v)

procedure CMD_CONSULTER(ev)
  SYNCHRONISER()
  si VUE_ACTIVE() = 2
    ACTUALISER_CONSULTATION_EX(vrai, vrai)
  sinon
    vues.valeur = 2
  finsi
retourner

procedure CMD_PDF_RAPIDE(ev)
  EXPORTER_DIALOGUE("pdf", "")
retourner
