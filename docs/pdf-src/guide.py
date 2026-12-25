"""qLOOKS, document « Guide d'utilisation » (FR | EN)."""
from socle_pdf import *

d = Doc("guide", ("Guide d'utilisation", "User Guide"), "cover-guide.jpg")
d.cover(("Installer qLOOKS, activer ses extensions, régler l'aperçu et savoir quoi attendre de chaque format.",
         "Install qLOOKS, enable its extensions, set up the preview and know what to expect from each format."))
d.toc()

d.opener("1", ("Installation et activation", "Install and enable"),
         ("Trois minutes, une seule fois.", "Three minutes, once."), "system.jpg", ("Démarrer", "Start"))

d.add(title(("Démarrer", "Start"), ("Installer l'appli", "Install the app")) +
      steps([("Téléchargez <code>qLOOKS-&lt;version&gt;.zip</code> depuis la page Releases du dépôt GitHub.",
              "Download <code>qLOOKS-&lt;version&gt;.zip</code> from the Releases page of the GitHub repository."),
             ("Décompressez et déplacez qLOOKS dans Applications, puis ouvrez-la une fois.",
              "Unzip, move qLOOKS to Applications and open it once."),
             ("Sur la page Réglages, vérifiez que l'aperçu et les vignettes sont marqués « Activée ». Sinon, cliquez sur <b>Activer</b>.",
              "On the Settings page, check that preview and thumbnails read “Enabled”. If not, click <b>Enable</b>."),
             ("Pour les vidéos, activez aussi les extensions de médias de qLOOKS dans Réglages Système > Général > Ouverture et extensions > Extensions de médias.",
              "For videos, also enable the qLOOKS media extensions in System Settings > General > Login Items & Extensions > Media Extensions.")]) +
      note(("Il faut macOS 15 ou plus sur un Mac Apple Silicon.", "You need macOS 15 or later on an Apple Silicon Mac.")),
      ("Démarrer", "Start"))

d.add(title(("Réglages", "Settings"), ("La page Réglages", "The Settings page")) +
      shot_marked("settings", [((71.5, 17), (68, 17)), (43, 22.3), (84, 52.5), (29, 64.5), (64, 64.5)],
            [("Fond derrière la vidéo : damier, sombre ou clair.", "Background behind the video: checkerboard, dark or light."),
             ("Boucle et lecture automatique à l'ouverture de l'aperçu.", "Loop and autoplay when the preview opens."),
             ("État des deux extensions.", "Status of both extensions."),
             ("Ouvre les réglages d'extensions de macOS.", "Opens the macOS extension settings."),
             ("Vide le cache des vignettes pour que le Finder les refasse.", "Clears the thumbnail cache so the Finder rebuilds them.")]),
      ("Réglages", "Settings"))

d.opener("2", ("Utiliser Coup d'œil", "Using Quick Look"),
         ("Dans le Finder, sélectionnez un fichier et appuyez sur la barre d'espace.",
          "In the Finder, select a file and press the space bar."),
         "start.jpg", ("Coup d'œil", "Quick Look"), right=True)

d.add(title(("Coup d'œil", "Quick Look"), ("Vignettes et archives", "Thumbnails and archives")) +
      full_fig('<div class="shot">' + img("../img/thumbs-fr.png") + '</div>',
               ("Vignettes calculées par qLOOKS à partir de fichiers fictifs.", "Thumbnails computed by qLOOKS from made-up files.")) +
      shot("tree", ("Aperçu d'un zip : arborescence et tailles, sans rien extraire sur le disque.",
                    "Preview of a zip: folder tree and sizes, with nothing extracted to disk."), width="100%"),
      ("Coup d'œil", "Quick Look"))

d.add(title(("Coup d'œil", "Quick Look"), ("Ce que montre l'aperçu", "What the preview shows")) +
      table((["Fichier", "Aperçu"], ["File", "Preview"]),
            [(["Modèle 3D", "rotation lente, puis à la souris ; molette pour zoomer ; format, triangles et dimensions en pied"], ["3D model", "slow spin, then drag to rotate; mouse wheel to zoom; format, triangles and size at the bottom"]),
             (["Archive ou dossier", "arborescence avec les tailles ; pour un DMG, volumes HFS+ et APFS lus sans montage"], ["Archive or folder", "folder tree with sizes; for a DMG, HFS+ and APFS volumes read without mounting"]),
             (["Police", "nom, alphabet, chiffres, pangramme et corps de texte, sans installer la police"], ["Font", "name, alphabet, digits, pangram and text sizes, without installing the font"]),
             (["ePUB", "couverture, informations, résumé, table des matières et début du texte"], ["ePUB", "cover, details, summary, table of contents and the beginning of the text"]),
             (["Markdown et code", "texte mis en forme, coloration syntaxique"], ["Markdown and code", "formatted text, syntax highlighting"]),
             (["Application ou module", "version, signature, notarisation, architectures, droits"], ["App or bundle", "version, signature, notarization, architectures, entitlements"]),
             (["GPX", "carte Apple du parcours, distance, durée, dénivelé et profil d'altitude"], ["GPX", "Apple map of the track, distance, duration, climb and elevation profile"]),
             (["DDS", "dimensions, compression et mipmaps"], ["DDS", "dimensions, compression and mipmaps"])]),
      ("Coup d'œil", "Quick Look"))

d.opener("3", ("Vidéos", "Videos"),
         ("Couche alpha, anciens codecs et conteneurs que macOS ignore.", "Alpha channels, older codecs and containers macOS ignores."),
         "video.jpg", ("Vidéos", "Videos"))

d.add(title(("Vidéos", "Videos"), ("La page Essai", "The Try it page")) +
      shot_marked("trial", [(32, 27), (27, 74), (78.5, 74), (95.5, 74), (48, 77)],
            [("La vidéo sur son fond. Un clic sur l'image met en pause ou relance.", "The video on its background. Click the picture to pause or resume."),
             ("Lecture, curseur et temps.", "Play button, slider and time."),
             ("Damier, fond sombre ou clair.", "Checkerboard, dark or light background."),
             ("Lecture en boucle.", "Loop."),
             ("Choisir une vidéo. On peut aussi la glisser dans la zone.", "Choose a video. You can also drop it onto the area.")]),
      ("Vidéos", "Videos"))

d.add(title(("Vidéos", "Videos"), ("Ce qui lit quoi", "What plays what")) +
      table((["Vidéo", "Comportement"], ["Video", "Behavior"]),
            [(["MOV en PNG ou Animation", "le décodeur de qLOOKS les rend lisibles par macOS ; la barre d'espace ouvre le lecteur du système"], ["PNG or Animation MOV", "the qLOOKS decoder lets macOS read them; the space bar opens the system player"]),
             (["MOV avec alpha", "vignette sur damier ; damier complet dans la page Essai"], ["MOV with alpha", "thumbnail on a checkerboard; full checkerboard player on the Try it page"]),
             (["MKV", "H.264, HEVC, VP9 et AV1 ; vignettes pour H.264 et HEVC"], ["MKV", "H.264, HEVC, VP9 and AV1; thumbnails for H.264 and HEVC"]),
             (["WebM, AVI, WMV, FLV, OGV, RealMedia, MXF, DivX", "image seule, sans le son, décodée par FFmpeg"], ["WebM, AVI, WMV, FLV, OGV, RealMedia, MXF, DivX", "picture only, no sound, decoded by FFmpeg"])]) +
      note(("Les réglages de fond et de boucle valent pour l'aperçu et les vignettes de qLOOKS. Le lecteur de macOS garde les siens.",
            "The background and loop settings apply to qLOOKS previews and thumbnails. The macOS player keeps its own.")),
      ("Vidéos", "Videos"))

d.opener("4", ("Formats et 3D", "Formats and 3D"),
         ("La liste intégrée et le cas des fichiers GLB.", "The built-in list and the special case of GLB files."),
         "formats.jpg", ("Formats", "Formats"), right=True)

d.add(title(("Formats", "Formats"), ("La page Formats", "The Formats page")) +
      shot("formats", ("Formats rangés par famille, avec les mentions Aperçu et Vignette.", "Formats grouped by family, with Preview and Thumbnail tags.")) +
      bullets([("Les boutons de version montrent la liste telle qu'elle était à chaque version.", "The version buttons show the list as it stood at each version."),
               ("La recherche accepte un nom ou une extension.", "Search accepts a name or an extension.")]),
      ("Formats", "Formats"))

d.add(title(("Cas particuliers", "Special cases"), ("Aperçus 3D", "3D previews")) +
      text("macOS passe son propre aperçu 3D avant celui de qLOOKS pour les fichiers .glb (et parfois .blend). Pour avoir celui de qLOOKS, lancez dans le Terminal :",
           "macOS puts its own 3D preview ahead of qLOOKS for .glb files (and sometimes .blend). To get the qLOOKS one, run this in Terminal:", tags=True) +
      text("<code>pluginkit -e ignore -i com.apple.SceneKitQLPreviewExtension</code>", "<code>pluginkit -e ignore -i com.apple.SceneKitQLPreviewExtension</code>") +
      note(("Cette commande coupe aussi l'aperçu d'Apple pour les autres formats 3D. Pour le rétablir, relancez-la avec <code>-e default</code> à la place de <code>-e ignore</code>.",
            "This also turns off Apple's preview for other 3D formats. To restore it, run the command again with <code>-e default</code> instead of <code>-e ignore</code>.")) +
      bullets([("Blender : formes, couleurs de base et modificateur miroir ; ni textures ni autres modificateurs.", "Blender: shapes, base colors and mirror modifier; no textures or other modifiers."),
               ("Cinema 4D : modèle 3D si Cinema 4D est installé, sinon l'image d'aperçu du fichier.", "Cinema 4D: 3D model if Cinema 4D is installed, otherwise the file's preview image."),
               ("3ds Max : image d'aperçu enregistrée dans le fichier.", "3ds Max: the preview image stored in the file."),
               ("TrackMania (GBX) : les textures DDS doivent être rangées à côté.", "TrackMania (GBX): the DDS textures must sit next to the file.")]),
      ("3D", "3D"))

d.opener("5", ("Mises à jour et dépannage", "Updates and troubleshooting"),
         ("Garder l'appli à jour et réparer un aperçu qui manque.", "Keep the app current and fix a missing preview."),
         "system.jpg", ("Entretien", "Upkeep"))

d.add(title(("Mises à jour", "Updates"), ("La page Mises à jour", "The Updates page")) +
      shot("updates", ("Une recherche par jour sur GitHub. L'installation automatique se décoche ici.", "One check a day on GitHub. Automatic installation can be turned off here."), width="86%") +
      text("Avant de remplacer l'appli, qLOOKS vérifie que la nouvelle version porte la même signature de développeur.",
           "Before replacing the app, qLOOKS checks that the new version carries the same developer signature."),
      ("Entretien", "Upkeep"))

d.add(title(("Dépannage", "Troubleshooting"), ("Quand un aperçu manque", "When a preview is missing")) +
      table((["Symptôme", "À faire"], ["Symptom", "What to do"]),
            [(["Icône générique dans le Finder", "Page Réglages : activer les vignettes, puis « Recalculer les vignettes »"], ["Generic icon in the Finder", "Settings page: enable thumbnails, then “Rebuild thumbnails”"]),
             (["La barre d'espace n'affiche rien de neuf", "vérifier que l'extension d'aperçu est activée"], ["The space bar shows nothing new", "check that the preview extension is enabled"]),
             (["Un .mov PNG ou MKV ne se lit pas", "activer les extensions de médias dans les Réglages Système"], ["A PNG .mov or an MKV will not play", "enable the media extensions in System Settings"]),
             (["Extension « Non enregistrée »", "quitter qLOOKS, la placer dans Applications, la rouvrir, puis cliquer sur « Activer »"], ["Extension reads “Not registered”", "quit qLOOKS, put it in Applications, reopen it and click “Enable”"])]) +
      note(("qLOOKS ne modifie aucun fichier. L'appli contacte GitHub pour les mises à jour ; la carte d'un GPX vient d'Apple Plans et un Markdown peut charger ses images en ligne.",
            "qLOOKS does not modify any file. The app contacts GitHub for updates; a GPX map comes from Apple Maps, and a Markdown file may load its online images.")),
      ("Entretien", "Upkeep"))

d.chapter("6", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("qLOOKS fait partie du DESKTOP MAC TOOLKIT.", "qLOOKS is part of the DESKTOP MAC TOOLKIT.") +
      text(["qLOOKS est publié sous <b>licence MIT</b>, en l'état et sans garantie. Code source : <b>github.com/starbudweiser/qLOOKS</b>.",
            "La version installée s'affiche en bas de la barre latérale et dans « À propos de qLOOKS », au menu de l'appli."],
           ["qLOOKS is released under the <b>MIT license</b>, as is and without warranty. Source code: <b>github.com/starbudweiser/qLOOKS</b>.",
            "The installed version is shown at the bottom of the sidebar and in “About qLOOKS” in the app menu."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> (facultatif) : github.com/sponsors/starbudweiser.", "<b>♥ Support the project</b> (optional): github.com/sponsors/starbudweiser.")),
      ("Licence", "License"))
