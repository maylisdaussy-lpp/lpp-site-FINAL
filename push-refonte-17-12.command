#!/bin/bash
# Script de push automatique — Refonte 17 décembre 2026
# Double-cliquez dessus. Si Mac ouvre TextEdit, ouvrez Terminal et tapez :
#   bash ~/Documents/GitHub/lpp-site-FINAL/push-refonte-17-12.command

set -e
cd "$(dirname "$0")" || { echo "Impossible de trouver le dossier"; exit 1; }

echo "==> Dossier : $(pwd)"
echo "==> Vérification Git..."
git status --short | head -10 || { echo "Pas un dépôt Git"; exit 1; }

echo
echo "==> Récupération des mises à jour distantes..."
git fetch origin

echo
echo "==> Application du bundle de refonte..."
if [ ! -f "lpp-refonte-17-12.bundle" ]; then
  echo "ERREUR : bundle introuvable. Il doit être dans le même dossier."
  exit 1
fi

# Si on a des modifs locales non commitées, les stasher
if ! git diff --quiet HEAD -- || ! git diff --quiet --cached; then
  echo "    (modifs locales détectées, stashage temporaire)"
  git stash push -u -m "auto-stash avant refonte" || true
fi

# Se mettre sur main et sync à origin
git checkout main
git reset --hard origin/main

# Fetch + merge du bundle
git fetch "./lpp-refonte-17-12.bundle" HEAD:refonte-17-12-tmp
git merge refonte-17-12-tmp --no-edit

echo
echo "==> Push vers GitHub..."
git push origin main

echo
echo "==> Nettoyage..."
git branch -d refonte-17-12-tmp
rm -f lpp-refonte-17-12.bundle push-refonte-17-12.command

echo
echo "✅ Tout est poussé. GitHub Pages va redéployer dans 1-2 minutes."
echo
echo "Fermer cette fenêtre : Cmd+W"
read -p "Appuyez sur Entrée pour fermer..."
