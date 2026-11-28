![](wdnotes.png)
# wdnotes — notes Markdown arborescentes, liées et mises en forme (édition Lexis+)

wdnotes est un carnet de notes écrit en **Lexis+** (wdlexis+). Chaque note est un fichier
Markdown ; les notes sont rangées en arbre, se citent par des liens `[[…]]`, se relisent mises
en page comme un livre et s'exportent en PDF, en site HTML, en RTF, pour LibreOffice ou en un
seul fichier Markdown.

Cette édition reprend l'application wdnotes de **nim.wdgui** (`apps/wdnotes`, en Nim) : même
format de projet, mêmes notions (formats, étiquettes, modèles, balises, instructions `{ }`,
lexique), avec l'apparence et l'ergonomie des autres applications Lexis+ et un moteur de mise
en page unique pour l'écran et le PDF.

## Lancer

```
wdlexis+ exemples/wdnotes/principal.prg [dossier_projet]
```

- Sans argument, wdnotes rouvre le dernier projet, sinon la démonstration « Jardin partagé des
  Sables » (`demo/`). **Fichier › Nouveau projet… / Ouvrir un projet… / Ouvrir la démonstration**
  changent de projet.
- Les réglages (thème, position des séparateurs, panneaux, police, favoris, projets récents)
  sont dans `~/.wdnotes-lexis.json`.
- Le guide pas à pas est `Guide-de-prise-en-main-de-wdnotes.md`, également affiché par
  **Aide › Guide de prise en main**.

## Le projet

Un projet est un dossier, compatible dans les deux sens avec la version wdgui :

| Élément | Contenu |
|---|---|
| `wdnotes.json` | arbre des notes, titres, étiquettes, formats, note principale ★ et note lexique ◈ |
| `notes/<id>.md` | une note par fichier, en Markdown |
| `templates/*.json` | modèles de mise en forme du projet |
| `images/` | images insérées depuis wdnotes (copiées dans le projet) |

## L'interface

- **Barre d'outils** compacte : panneau de gauche (`<<` / `>>`, `⧉` pour le détacher dans sa
  propre fenêtre), `+ Note`, `↳ Sous-note`, Enregistrer, recherche dans tout le projet,
  historique `◀ ▶`, favori `☆`, `◉ Consulter`, `⇩ PDF`, puis le **fil d'Ariane** cliquable.
- **Panneau de gauche** à onglets : Notes (arbre filtrable, boutons et menu contextuel),
  Chercher, Favoris, Récents, Fiche (format et origine, étiquettes, mots, dates, liens).
- **Vues centrales** :
  - ✎ **Conception** : barre Markdown, bandeau de la note, éditeur **à onglets** (une note par
    onglet), coloration, complétion des titres après `[[`, minicarte, rechercher / remplacer ;
  - ◉ **Consultation** : les pages exactes du PDF, ouvertes sur la page du curseur, ascenseur
    vertical, liens cliquables, zoom, trois portées ; un aller-retour avec la conception est
    immédiat si rien n'a changé ;
  - ⬡ **Graphe** : boîtes colorées par étiquette ou par branche, jauge du nombre de liens,
    hiérarchie en pointillés, fiche, création d'un lien `[[…]]` à la souris ;
  - ¶ **Formats** : modèles, formats, page, grille des balises, étiquettes, application.
- **Panneau de droite** : Termes, Familles (exploration terme › note › ligne) et Plan de la note,
  tenus à jour en tâche de fond pendant la saisie.
- **Barre d'état** sombre : message, format, mots et liens, position du curseur, projet.
- **Outils** : statistiques, vérification du projet, liens vers des notes absentes, notes sans
  lien. **Aide** : guide, syntaxe, raccourcis et architecture, mis en page par le moteur de
  wdnotes.

## Ligne de commande

```
wdlexis+ exemples/wdnotes/principal.prg <dossier> export pdf|html|rtf|fodt|md <sortie> ["Titre de note"]
wdlexis+ exemples/wdnotes/principal.prg <dossier> stats | mots [n] | familles | liens | orphelins | aide
```

## Évolutions par rapport à la version wdgui

| Domaine | wdgui (Nim) | Lexis+ |
|---|---|---|
| Apparence | barre Markdown unique, boutons sous l'arbre | barre d'outils Lexis+, fil d'Ariane, barre d'état sombre, panneau de gauche à onglets masquable et détachable |
| Navigation | arbre et recherche | + historique ◀ ▶, favoris, notes récentes, fiche, plan de la note |
| Éditeur | une note à la fois | onglets (jusqu'à 12 notes ouvertes), complétion `[[`, minicarte, remplacer, aller à la ligne, taille de police |
| Consultation | rendu à l'écran distinct du PDF | **même mise en page** que le PDF (paquet publication), pages identiques |
| PDF | polices standard (Times, Helvetica, Courier) | polices embarquées (Lora, Poppins, chasse fixe) ; liens internes et signets conservés |
| Tableaux | coupés en bas de page | ligne d'en-tête répétée sur chaque page |
| Images | lien vers un fichier | copiées dans `images/`, figures centrées, largeur réglable `{largeur: 60%}` |
| Graphe | points et traits | boîtes, jauges, pastilles ; création d'un lien par glisser-déposer |
| Renommage | met à jour les liens | met aussi à jour le titre `#` de la note |
| Export HTML | dossier, sommaire, recherche, thème sombre | + images copiées, surlignage des résultats, numérotation des notes, thème mémorisé |
| Export | PDF, HTML, RTF, FODT | + Markdown en un fichier, + PDF d'une branche |
| Outils | — | statistiques, vérification du projet, liens absents, notes isolées |
| Enregistrement | au changement de note ou de vue | + automatique après une pause de frappe |
| Aide | fenêtre de syntaxe | guide, syntaxe, raccourcis, architecture, dans l'application |
| Saisie | lexique, plan et comptes recalculés à chaque enregistrement | calculés en tâche de fond (fil d'exécution) pendant la frappe, sans la ralentir |
| Consultation | s'ouvre en haut du document ou de la note | s'ouvre sur la page qui contient le curseur de l'éditeur |
| Rapidité | analyse et mise en page complètes à chaque affichage | caches : notes inchangées non réanalysées, paragraphes non redécoupés, pages gardées si rien n'a changé |

## Limites connues

- L'éditeur ne masque pas la syntaxe Markdown (choix volontaire, comme la version wdgui) ; le
  rendu final se lit en Consultation.
- Les polices des formats se ramènent à trois familles (Serif, Sans, Mono) pour l'écran et le
  PDF ; les exports RTF, FODT et HTML transmettent le nom demandé.
- Les liens supprimés dans le graphe ne sont pas retirés du texte : on modifie la note.
- La version v2.1.3 ou ultérieure de (wd)Lexis+ est requise pour compiler ce projet. 

---

CC BY-NC-SA 4.0 — Jean-Marc QUÉRÉ 2026 · https://sonaliwan.fr

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
