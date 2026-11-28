# Thème sombre/clair + traduction française — design

Approuvé le 2026-11-28.

## Intention

Deux fonctionnalités pour le site personnel (Jekyll + minimal-mistakes 4.28.0,
GitHub Pages) :

1. **Thème sombre et clair** avec bascule ; par défaut, suivre le thème du
   système ; choix mémorisé.
2. **Site disponible en français** avec un switcher EN/FR ; par défaut,
   l'anglais. Les pages statiques sont traduites, pas les posts.

## Non-inclus (décision du propriétaire)

- Traduction des posts existants (chacun garde sa langue d'écriture ; badge
  FR/EN déjà en place sur les cartes).
- Pas de 3ᵉ état « auto » sur la bascule : 2 états, départ = système.

## Approches envisagées

### Thème

1. **Bascule runtime `data-theme` + overrides CSS** — choisie. Les
   fondations existent déjà dans `assets/css/main.scss` (tokens +
   `[data-theme="dark"]` pour le visuel du hero). Compatible GitHub Pages.
2. Skin « dark » statique de minimal-mistakes — rejeté : figé au build, pas
   de bascule, pas de suivi du système.
3. Bascule 3 états (auto/clair/sombre) — rejeté : non demandé, plus lourd.

### Internationalisation

1. **Pages FR dupliquées + fichier de chaînes** — choisie. Seul mécanisme
   fiable sur GitHub Pages (les plugins i18n ne sont pas whitelistés).
2. Plugin jekyll-multiple-languages-plugin — rejeté : non supporté GitHub Pages.
3. Traduction JS côté client — rejetée : SEO nul, fragile.

## Design retenu

### Thème

- Les tokens de `main.scss` (`--text`, `--border`, `--surface`, `--accent`,
  …) gagnent des valeurs sombres, palette inspirée du skin « dark » de
  minimal-mistakes (`#252a34` …), accordée à l'accent teal du site.
- Les couleurs codées en dur du CSS personnalisé (cartes blanches, chips,
  badges) deviennent des tokens.
- Motif identique au hero actuel : bloc `:root[data-theme="dark"]` +
  `@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) }`.
- Overrides sombres pour ce que le thème cuit en clair : fond de page,
  masthead, sidebar auteur, blocs de code, tables, pagination.
- Bouton lune/soleil dans le masthead (override `_includes/masthead.html`),
  2 états, départ = système, mémorisé en `localStorage`, script inline
  anti-FOUC dans `_includes/head/custom.html`.

### Français

- Pages sœurs servies sous `/fr/` : accueil (`/fr/`), `/fr/about/`,
  `/fr/projects/`, `/fr/blog/`. Front matter : `lang` + `alt` (URL de la
  version sœur). La 404 est unique et bilingue.
- `_data/i18n.yml` : chaînes partagées EN/FR (« min read » → « min de
  lecture », « Subscribe via RSS », titres de sections, noms de mois
  français pour les dates) lues via `page.lang` dans les includes.
- `_data/navigation.yml` : `title_fr` + `url_fr` sur chaque entrée ; le
  masthead les utilise quand `page.lang == "fr"`.
- Switcher EN | FR dans le masthead, alimenté par `page.alt` ; masqué sur
  les posts (pas de version sœur).
- Copie du layout `_layouts/default.html` : `<html lang="{{ page.lang |
  default: page.locale | default: site.locale }}">` — corrige aussi le post
  français existant (`locale: fr`). Le masthead y passe de `include_cached`
  à `include` car il dépend de la page.
- Balises `hreflang` EN↔FR émises depuis `head/custom.html`.
- `_data/projects.yml` : `description_fr` + `label_fr` sur les liens
  (« The story » → « L'histoire »).

## Reste à la discrétion du bâtisseur

- Valeurs exactes de la palette sombre (à accorder pendant l'implémentation,
  en vérifiant le rendu des pages construites).
- Rédaction des textes français : traductions proposées par l'agent, relecture
  du wording par Shaheen (c'est sa voix).
