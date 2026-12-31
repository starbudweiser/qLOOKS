#!/bin/zsh
# Compile AppIcon.icon (format Apple) en compile/Assets.car : le fond garde sa couleur quand macOS affiche les icônes en sombre.
# AppIcon.icon se refait avec _TOOLS/icone_catalogue.py si l'icône change.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p compile
xcrun actool "$PWD/AppIcon.icon" --compile "$PWD/compile" --platform macosx --minimum-deployment-target 14.0 --app-icon AppIcon \
  --output-partial-info-plist "$(mktemp)" >/dev/null
[ -f compile/Assets.car ]
