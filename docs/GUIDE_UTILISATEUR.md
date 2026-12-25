# qLOOKS : guide utilisateur

Version 1.7.0, macOS 15 ou plus, Apple Silicon. DESKTOP MAC TOOLKIT.

qLOOKS ajoute à macOS des aperçus Coup d'œil (barre d'espace) et des vignettes du Finder pour des fichiers que le système n'affiche pas, ou affiche mal : vidéos à transparence, anciens codecs, modèles 3D, archives, polices et d'autres. L'interface est en français, anglais, espagnol et italien.

## Installation

1. Téléchargez `qLOOKS-<version>.zip` depuis la page [Releases](https://github.com/starbudweiser/qLOOKS/releases).
2. Décompressez, déplacez qLOOKS dans Applications et ouvrez-la une fois.
3. Sur la page Réglages, vérifiez que l'aperçu et les vignettes sont marqués « Activée ». Sinon, cliquez sur « Activer ».
4. Pour les vidéos, activez aussi les extensions de médias de qLOOKS dans Réglages Système > Général > Ouverture et extensions > Extensions de médias.

## Réglages

![Page Réglages](img/settings-fr.png)

- Fond derrière la vidéo : damier, sombre ou clair.
- « Lire en boucle » et « Lancer la lecture à l'ouverture de l'aperçu ».
- État des deux extensions, avec un bouton « Activer » si l'une est coupée.
- « Ouvrir les réglages des extensions » mène aux réglages de macOS.
- « Recalculer les vignettes » vide le cache pour que le Finder les refasse.

## Utiliser Coup d'œil

Sélectionnez un fichier dans le Finder et appuyez sur la barre d'espace. Les vignettes apparaissent d'elles-mêmes.

![Vignettes calculées par qLOOKS à partir de fichiers fictifs](img/thumbs-fr.png)

| Fichier | Aperçu |
| --- | --- |
| Modèle 3D | rotation lente puis à la souris, molette pour zoomer, format, triangles et dimensions en pied |
| Archive ou dossier | arborescence avec les tailles ; DMG (volumes HFS+ et APFS) lu sans montage |
| Police TrueType ou OpenType | nom, alphabet, chiffres, pangramme, corps de texte, sans installer la police |
| ePUB | couverture, informations, résumé, table des matières, début du texte |
| Markdown, code source | texte mis en forme, coloration syntaxique |
| Application ou module | version, signature, notarisation, architectures, droits |
| GPX | carte Apple du parcours, distance, durée, dénivelé, profil d'altitude |
| DDS | dimensions, compression, mipmaps |

![Aperçu d'une archive fictive](img/tree-fr.png)

## Vidéos

La page Essai lit une vidéo que vous glissez dans la zone ou choisissez avec « Choisir un fichier… ».

![Page Essai avec une vidéo à couche alpha](img/trial-fr.png)

La barre du lecteur contient la lecture, le curseur, le temps, le codec, la taille, la cadence, le choix du fond et la boucle. Un clic sur l'image met en pause.

| Vidéo | Comportement |
| --- | --- |
| MOV en PNG ou Animation | le décodeur de qLOOKS les rend lisibles par macOS ; la barre d'espace ouvre le lecteur du système |
| MOV avec couche alpha | vignette sur damier ; lecteur sur damier dans la page Essai |
| MKV | H.264, HEVC, VP9, AV1 ; vignettes pour H.264 et HEVC |
| WebM, AVI, WMV/ASF, FLV, OGV, RealMedia, MXF, DivX | image seule, sans le son (FFmpeg réduit) |

## Formats

La page Formats liste les 41 formats de la version 1.7.0, avec les mentions « Aperçu » et « Vignette ». Les boutons de version montrent la liste telle qu'elle était à chaque version, et la recherche accepte un nom ou une extension.

![Page Formats](img/formats-fr.png)

## Modèles 3D : cas particuliers

macOS fait passer son propre aperçu 3D avant celui de qLOOKS pour les `.glb` (et parfois les `.blend`). Pour avoir celui de qLOOKS, lancez dans le Terminal :

```
pluginkit -e ignore -i com.apple.SceneKitQLPreviewExtension
```

Cela coupe aussi l'aperçu d'Apple pour les autres formats 3D. Pour le rétablir, remplacez `-e ignore` par `-e default`.

- `.glb` : pas de vignette.
- `.blend` : formes, couleurs de base et modificateur miroir, sans textures ni autres modificateurs.
- Cinema 4D : modèle 3D si Cinema 4D est installé, sinon l'image d'aperçu du fichier.
- 3ds Max : image d'aperçu enregistrée dans le fichier.
- GBX (TrackMania) : les textures DDS doivent être rangées à côté.

## Mises à jour

![Page Mises à jour](img/updates-fr.png)

qLOOKS cherche une nouvelle version sur GitHub une fois par jour et l'installe, sauf si vous décochez « Installer automatiquement les mises à jour ». La nouvelle version doit porter la même signature de développeur.

## Dépannage

| Symptôme | À faire |
| --- | --- |
| Icône générique dans le Finder | activer les vignettes, puis « Recalculer les vignettes » |
| La barre d'espace n'affiche rien de neuf | vérifier que l'extension d'aperçu est activée |
| Un `.mov` PNG ou un MKV ne se lit pas | activer les extensions de médias dans les Réglages Système |
| Extension « Non enregistrée » | quitter qLOOKS, la placer dans Applications, la rouvrir, cliquer sur « Activer » |

## Vie privée et licence

qLOOKS ne modifie aucun fichier. Elle contacte GitHub pour les mises à jour ; la carte d'un GPX vient d'Apple Plans et un fichier Markdown peut charger ses images en ligne.

Licence MIT, © 2026 Starbudweiser, fourni en l'état et sans garantie. Sans lien avec Apple ni Video Copilot. FFmpeg réduit (LGPL v2.1 ou ultérieure) et zstd (BSD) sont inclus. Soutien facultatif : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
