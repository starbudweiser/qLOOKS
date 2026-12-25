"""qLOOKS, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-presentation.jpg")
d.cover(("Des aperçus et des vignettes Quick Look pour les fichiers que macOS n'affiche pas, ou affiche mal.",
         "Quick Look previews and thumbnails for the files macOS does not show, or shows poorly."))
d.toc()

d.opener("1", ("Pourquoi qLOOKS", "Why qLOOKS"),
         ("macOS ne décode plus les vidéos QuickTime en PNG ou en Animation, et laisse beaucoup d'autres fichiers sous une icône vide.",
          "macOS no longer decodes PNG or Animation QuickTime videos, and it leaves many other files with a blank icon."),
         "video.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Une appli, deux extensions", "One app, two extensions")) +
      cards([("Barre d'espace", "L'extension d'aperçu montre le contenu du fichier : modèle 3D à tourner, liste d'une archive, police dessinée, livre, carte d'un parcours.",
              "Space bar", "The preview extension shows what is inside the file: a 3D model you can rotate, an archive listing, a drawn font, a book, the map of a track."),
             ("Vignettes du Finder", "L'extension de vignettes remplace l'icône générique par une image du fichier. Pour une vidéo, elle prend l'image la plus remplie et la pose sur un damier.",
              "Finder thumbnails", "The thumbnail extension replaces the generic icon with a picture of the file. For a video it picks the most filled frame and puts it on a checkerboard."),
             ("Décodeur vidéo", "Un décodeur ajouté au système rend les .mov PNG et Animation lisibles par le lecteur de macOS.",
              "Video decoder", "A decoder added to the system lets the macOS player read PNG and Animation .mov files."),
             ("Une fenêtre pour tout régler", "Fond derrière les vidéos, lecture en boucle, état des extensions, liste des formats et essai d'une vidéo.",
              "One window for settings", "Background behind videos, looping, extension status, format list and a video test.")]),
      ("Présentation", "Overview"))

d.add(title(("Vignettes", "Thumbnails"), ("Ce que le Finder peut montrer", "What the Finder can show")) +
      full_fig('<div class="shot">' + img("../img/thumbs-fr.png") + '</div>',
               ("Rendus du moteur de vignettes de qLOOKS sur des fichiers fictifs.", "Rendered by the qLOOKS thumbnail engine from made-up files.")) +
      shot("tree", ("Aperçu d'une archive fictive : les fichiers se lisent sans rien décompresser sur le disque.",
                    "Preview of a made-up archive: files are listed without unpacking anything to disk."), width="100%"),
      ("Présentation", "Overview"))

d.opener("2", ("Vidéos à transparence", "Videos with transparency"),
         ("Voir le détourage d'une animation sans ouvrir un logiciel de montage.",
          "Check the matte of an animation without opening an editing app."),
         "start.jpg", ("Vidéo", "Video"), right=True)

d.add(title(("Vidéo", "Video"), ("Le lecteur sur damier", "The checkerboard player")) +
      shot("trial", ("La page Essai lit une vidéo ProRes 4444 à couche alpha. La barre donne le codec, la taille et la cadence.",
                     "The Try it page plays a ProRes 4444 video with alpha. The bar shows codec, size and frame rate.")) +
      bullets([("Fond au choix : damier, sombre ou clair.", "Pick the background: checkerboard, dark or light."),
               ("Lecture en boucle et curseur pour parcourir les images.", "Looping playback and a slider to scrub through frames.")]),
      ("Vidéo", "Video"))

d.opener("3", ("En bref", "At a glance"),
         ("Les formats, la configuration requise et les limites.", "Formats, requirements and limits."),
         "formats.jpg", ("En bref", "At a glance"))

d.add(title(("Formats", "Formats"), ("41 formats en 1.7.0", "41 formats in version 1.7.0")) +
      table((["Famille", "Formats"], ["Family", "Formats"]),
            [(["Vidéo", "MOV, MKV, WebM, AVI, WMV/ASF, FLV, OGV, RealMedia, MXF, DivX"], ["Video", "MOV, MKV, WebM, AVI, WMV/ASF, FLV, OGV, RealMedia, MXF, DivX"]),
             (["Images", "SVG, EPS, AI, DDS"], ["Images", "SVG, EPS, AI, DDS"]),
             (["3D", "STL, OBJ, PLY, USD, Alembic, Collada, SceneKit, 3MF, 3DS, LightWave, Cinema 4D, 3ds Max, GBX, GLB, Blender"],
              ["3D", "STL, OBJ, PLY, USD, Alembic, Collada, SceneKit, 3MF, 3DS, LightWave, Cinema 4D, 3ds Max, GBX, GLB, Blender"]),
             (["Archives", "ZIP, TAR/TGZ/GZ, RAR, 7-Zip, DMG, dossiers"], ["Archives", "ZIP, TAR/TGZ/GZ, RAR, 7-Zip, DMG, folders"]),
             (["Documents", "Markdown, ePUB, polices TrueType et OpenType"], ["Documents", "Markdown, ePUB, TrueType and OpenType fonts"]),
             (["Développement", "code source, fiche des applications et modules"], ["Development", "source code, information sheet for apps and bundles"]),
             (["Cartes", "GPX"], ["Maps", "GPX"])]) +
      note(("La page Formats de l'appli dit pour chacun s'il a un aperçu, une vignette ou les deux.",
            "The Formats page in the app says for each one whether it has a preview, a thumbnail or both.")),
      ("En bref", "At a glance"))

d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Système", "macOS 15 ou plus, Apple Silicon"], ["System", "macOS 15 or later, Apple Silicon"]),
             (["Langues", "français, anglais, espagnol, italien"], ["Languages", "French, English, Spanish, Italian"]),
             (["Distribution", "zip signé et notarisé sur GitHub, mises à jour par l'appli"], ["Distribution", "signed and notarized zip on GitHub, updated by the app"]),
             (["Licence", "MIT, fourni en l'état et sans garantie"], ["License", "MIT, provided as is, without warranty"])]) +
      h3(("Les limites", "Limits")) +
      bullets([("Les vidéos décodées par FFmpeg (WebM, AVI, WMV, etc.) n'ont pas de son.", "Videos decoded by FFmpeg (WebM, AVI, WMV and so on) have no sound."),
               ("L'aperçu des SVG et la vignette des DDS restent ceux de macOS.", "The SVG preview and the DDS thumbnail are still the macOS ones."),
               ("Les fichiers GLB n'ont pas de vignette, et leur aperçu demande de couper l'aperçu 3D d'Apple.", "GLB files have no thumbnail, and their preview requires turning off Apple's 3D preview.")]),
      ("En bref", "At a glance"))

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("qLOOKS fait partie du DESKTOP MAC TOOLKIT.", "qLOOKS is part of the DESKTOP MAC TOOLKIT.") +
      text(["qLOOKS est publié sous <b>licence MIT</b>. Le code source est sur <b>github.com/starbudweiser/qLOOKS</b>.",
            "L'appli embarque une version réduite de FFmpeg 8.0 (LGPL v2.1 ou ultérieure) et la décompression de zstd 1.5.7 (BSD). Elle n'a aucun lien avec Apple ni Video Copilot."],
           ["qLOOKS is released under the <b>MIT license</b>. Source code is at <b>github.com/starbudweiser/qLOOKS</b>.",
            "The app includes a reduced build of FFmpeg 8.0 (LGPL v2.1 or later) and the decompression part of zstd 1.5.7 (BSD). It is not affiliated with Apple or Video Copilot."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> (facultatif, sans contrepartie) : github.com/sponsors/starbudweiser.",
            "<b>♥ Support the project</b> (optional, no reward expected): github.com/sponsors/starbudweiser.")),
      ("Licence", "License"))
