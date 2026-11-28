#!/usr/bin/env bash
# Builds the site and asserts the dark theme + French pages are in place.
# Usage: ./bin/check.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

mise exec -- bundle _2.6.3_ exec jekyll build --quiet 2>/dev/null
site=_site
fail() { echo "FAIL: $1" >&2; exit 1; }

grep -q '#1b1f26' "$site/assets/css/main.css" || fail "tokens sombres absents"
grep -q 'prefers-color-scheme: dark' "$site/assets/css/main.css" || fail "theme systeme absent"
for p in fr fr/about fr/projects fr/blog; do
  test -f "$site/$p/index.html" || fail "page FR manquante: /$p/"
done
grep -q "Salut, moi c'est Shaheen" "$site/fr/index.html" || fail "accueil FR"
grep -q 'min de lecture' "$site/fr/blog/index.html" || fail "temps de lecture FR"
grep -q '3 juillet 2026' "$site/fr/index.html" || fail "date FR"
grep -q 'Jul 3, 2026' "$site/index.html" || fail "date EN altérée"
grep -q 'Selected projects' "$site/index.html" || fail "texte EN altéré"
grep -q 'min read' "$site/blog/index.html" || fail "texte EN altéré (min read)"
grep -q 'class="theme-toggle"' "$site/index.html" || fail "bascule absente"
grep -q "localStorage.getItem('theme')" "$site/index.html" || fail "anti-FOUC absent"
grep -q 'matchMedia' "$site/index.html" || fail "matchMedia absent"
grep -q 'hreflang="fr"' "$site/index.html" || fail "hreflang absent"
grep -q '<html lang="fr"' "$site/fr/about/index.html" || fail "lang fr absent"
grep -q '<html lang="fr"' "$site/studies/soutenance-de-these/index.html" || fail "post FR lang"
! grep -q 'hreflang' "$site/grakelx-and-some-thoughts-about-open-source/index.html" || fail "hreflang sur un post"
grep -q 'Page introuvable' "$site/404.html" || fail "404 bilingue"
grep -q 'Aller au contenu' "$site/fr/index.html" || fail "skip-links FR"
grep -q 'Skip to content' "$site/index.html" || fail "skip-links EN"

echo "OK: theme sombre + i18n FR vérifiés."
