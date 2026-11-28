# Thème sombre/clair + traduction française — plan d'implémentation

> **Pour les workers agentiques :** SOUS-COMPÉTENCE REQUISE : utiliser
> superpowers:subagent-driven-development (recommandé) ou
> superpowers:executing-plans pour implémenter ce plan tâche par tâche. Les
> étapes utilisent la syntaxe checkbox (`- [ ]`).

**Objectif :** bascule sombre/clair (départ = thème du système) + pages
françaises servies sous `/fr/…` (défaut : anglais), sans quitter la stack
GitHub Pages.

**Architecture :** le sombre étend les tokens CSS existants du site via un
mixin SCSS appliqué à `:root[data-theme="dark"]` et à
`@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) }` —
motif déjà utilisé par le visuel du hero. L'i18n = pages FR dupliquées +
`_data/i18n.yml` lues via `page.lang`. Le layout `default.html` et le
`masthead.html` du thème sont copiés localement (bouton, switcher, nav
traduite, `<html lang>`).

**Stack :** Jekyll, minimal-mistakes 4.28.0 (`remote_theme`), SCSS, Liquid,
mise + Bundler 2.6.3.

**Spec :** `docs/superpowers/specs/2026-11-28-dark-theme-et-traduction-fr-design.md`

## Contraintes globales

- Aucun nouveau plugin/gem (whitelist GitHub Pages ; `_config.yml` inchangé).
- Override de thème = fichier local de même chemin que dans le thème
  (`_layouts/default.html`, `_includes/masthead.html`) ; le local gagne.
- `compress_html` actif : tout JS inline sans commentaire `//`, avec
  points-virgules.
- Build de vérification : `mise exec -- bundle _2.6.3_ exec jekyll build`
  (le premier build télécharge le remote theme).
- Les pages EN restent identiques au pixel près : aucun texte anglais ne
  change (seuls des attributs front matter sont ajoutés).
- `site.locale` reste `"en-US"` ; la détection de langue est par page.

## Review Focus

Spécification implicite — chaque ligne est couverte par un test dans la tâche
qui possède le code :

1. **FOUC** : page qui flashe en clair au chargement avec préférence sombre
   stockée → script inline dans `<head>` (tâche 4, grep sur `_site/index.html`) ;
   sans JS, le thème suit le système via media queries (tâche 1, grep
   `prefers-color-scheme`).
2. **Bascule sans préférence stockée + système sombre** (`data-theme` absent) :
   le JS doit considérer `matchMedia`, et `localStorage` peut lever une
   exception (mode privé) → `try/catch` (tâche 4, grep `matchMedia`).
3. **`include_cached` piège** : le masthead dépend de la page ; s'il reste
   caché, la nav est identique partout → layout local avec `include` (tâche 4,
   assertions de comptage des hrefs par langue).
4. **hreflang sur les posts** (pas de version sœur) : ne doit être émis que si
   `page.alt` existe (tâche 4, assertion d'absence sur un post).
5. **Dates EN altérées** : le format `"Jul 3, 2026"` doit rester sur les pages
   EN ; seules les pages FR affichent les mois français (tâche 3, assertions).

---

### Task 1: Tokens sombres dans `main.scss`

**Files:**
- Modify: `assets/css/main.scss` (blocs tokens lignes 46–57, + tout le fichier
  pour les couleurs codées en dur)

**Interfaces:**
- Produces (consommé partout, tâche 4 inclus) : tokens
  `--bg --card --chip --chip-text --border-strong --accent-strong --lang-bg
  --lang-border` (s'ajoutent aux existants `--border --surface --text
  --text-muted --accent --radius`), et le mixin `@mixin dark-theme` appliqué
  aux deux sélecteurs sombres.

- [ ] **Step 1: Build de référence**

Run: `mise exec -- bundle _2.6.3_ exec jekyll build`
Expected: build vert sans warning nouveau.

- [ ] **Step 2: Étendre les tokens et créer le bloc sombre**

Dans le bloc `:root` existant (lignes 50–57), ajouter les valeurs claires :

```scss
  --bg: #fff;
  --card: #fff;
  --chip: #f4f5f6;      /* consolide #f1f3f4 et #f4f5f6, imperceptible */
  --chip-text: #4a565e;
  --border-strong: #d2d8db;
  --accent-strong: #1b4a58;
  --lang-bg: #eef3f5;
  --lang-border: #d6e3e8;
```

Après le bloc hero (lignes ~180–188), même motif que `home-hero-dark-tokens` :

```scss
@mixin dark-theme {
  --bg: #1b1f26;
  --surface: #22262e;
  --card: #232830;
  --text: #dfe3e6;
  --text-muted: #9aa4ad;
  --border: #343b44;
  --border-strong: #46505a;
  --accent: #7ebecd;
  --accent-strong: #94cadb;
  --chip: #2a3039;
  --chip-text: #b5bec6;
  --lang-bg: rgba(126, 190, 205, 0.12);
  --lang-border: rgba(126, 190, 205, 0.28);

  background-color: var(--bg);

  body { color: var(--text); }
  a { color: var(--accent); }
  a:visited { color: var(--accent); }
  .masthead { border-bottom-color: var(--border); }
  .greedy-nav { background: var(--bg); }
  .page__footer { background-color: var(--surface); color: var(--text-muted); }
  code { background-color: var(--chip); }
  .btn--inverse { background-color: var(--card); color: var(--text); border-color: var(--border-strong); }
  blockquote { border-inline-start-color: var(--text-muted); }
  hr { border-top-color: var(--border); }
  td { border-bottom-color: var(--border); }
}

:root[data-theme="dark"] {
  @include dark-theme;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    @include dark-theme;
  }
}
```

`.highlight` reste tel quel (fond déjà sombre dans le thème).

- [ ] **Step 3: Remplacer les couleurs claires codées en dur par des tokens**

Substitutions exactes (sélecteur → propriété → nouveau) :

| Sélecteur | Ancien | Nouveau |
|---|---|---|
| `.project-card` | `background: #fff` | `var(--card)` |
| `.project-card:hover` | `border-color: #d2d8db` | `var(--border-strong)` |
| `.project-card__tag` | `color: #4a565e` / `background: #f1f3f4` | `var(--chip-text)` / `var(--chip)` |
| `.post-card__lang` | `background: #eef3f5` / `border: 1px solid #d6e3e8` | `var(--lang-bg)` / `var(--lang-border)` |
| `.post-card__categories li` | `background: #f4f5f6` | `var(--chip)` |
| `.page__taxonomy-item` | `background: #f4f5f6` | `var(--chip)` |
| `.about-links a` | `color: #3d4144` | `var(--text)` |
| `.about-links a:hover` | `border-color: #c9d1d5` | `var(--border-strong)` |
| `.footer-bottom` | `color: #666` | `var(--text-muted)` |
| `.error-page__code` | `color: #8a949a` | `var(--text-muted)` |
| `.home-hero__avatar` | `border: 4px solid #fff` | `var(--card)` |
| `.pagination--pager.disabled` | `color: #6f777d` / `background-color: #f7f8f8` | `var(--text-muted)` / `var(--surface)` |
| `.page__content .btn--primary:hover` | `background-color: #1b4a58` | `var(--accent-strong)` |

Restent volontairement en dur : `.video-embed` (#000), les ombres
`box-shadow`, le focus outline, `.blog-subscribe .fa-rss` (#fa9b39).
Méthode pour traquer les oublis : après build,
`grep -o '#f[0-9a-f]\{5\}\|#e[0-9a-f]\{5\}' _site/assets/css/main.css` —
toute valeur restante doit être dans la liste des « restent en dur ».

- [ ] **Step 4: Build + assertions**

Run: `mise exec -- bundle _2.6.3_ exec jekyll build && grep -c 'data-theme="dark"' _site/assets/css/main.css && grep -c 'prefers-color-scheme: dark' _site/assets/css/main.css`
Expected: build vert, chaque grep ≥ 1.

- [ ] **Step 5: Commit**

```bash
git add assets/css/main.scss
git commit -m "feat: dark theme tokens, var-ify hardcoded colors, system dark support"
```

---

### Task 2: Données i18n (`i18n.yml`, `navigation.yml`, `projects.yml`)

**Files:**
- Create: `_data/i18n.yml`
- Modify: `_data/navigation.yml`, `_data/projects.yml`

**Interfaces:**
- Produces (consommé tâches 3 et 4) :
  `site.data.i18n.en|fr` avec clés exactes :
  `subtitle, theme_toggle, read_time_suffix, categories_label,
  technologies_label, selected_projects, all_projects, latest_writing,
  all_articles, read_the_blog, more_about_me, subscribe_rss` ; plus
  `fr.months` (clés entières 1–12).
  Navigation : `title_fr`, `url_fr` par entrée. Projets : `description_fr`,
  `label_fr`.

- [ ] **Step 1: Créer `_data/i18n.yml` (copie exacte)**

```yaml
en:
  subtitle: "Machine learning, physics & open source"
  theme_toggle: "Toggle dark mode"
  read_time_suffix: "min read"
  categories_label: "Categories"
  technologies_label: "Technologies used"
  selected_projects: "Selected projects"
  all_projects: "All projects"
  latest_writing: "Latest writing"
  all_articles: "All articles"
  read_the_blog: "Read the blog"
  more_about_me: "More about me"
  subscribe_rss: "Subscribe via RSS"
fr:
  subtitle: "Machine learning, physique & open source"
  theme_toggle: "Basculer le thème sombre"
  read_time_suffix: "min de lecture"
  categories_label: "Catégories"
  technologies_label: "Technologies utilisées"
  selected_projects: "Projets sélectionnés"
  all_projects: "Tous les projets"
  latest_writing: "Derniers articles"
  all_articles: "Tous les articles"
  read_the_blog: "Lire le blog"
  more_about_me: "En savoir plus"
  subscribe_rss: "S'abonner via RSS"
  months:  # clés entières : lookup Liquid via `plus: 0`
    1: "janvier"
    2: "février"
    3: "mars"
    4: "avril"
    5: "mai"
    6: "juin"
    7: "juillet"
    8: "août"
    9: "septembre"
    10: "octobre"
    11: "novembre"
    12: "décembre"
```

- [ ] **Step 2: Ajouter `title_fr`/`url_fr` dans `_data/navigation.yml`**

```yaml
main:
  - title: "About"
    title_fr: "À propos"
    url: /about/
    url_fr: /fr/about/
  - title: "Projects"
    title_fr: "Projets"
    url: /projects/
    url_fr: /fr/projects/
  - title: "Blog"
    url: /blog/
    url_fr: /fr/blog/
```

- [ ] **Step 3: Ajouter les champs FR dans `_data/projects.yml`**

GraKelX : `description_fr: "Un fork maintenu de GraKeL, la bibliothèque de graph kernels compatible scikit-learn, avec un support Python moderne et de nouvelles intégrations."`
Footix : `description_fr: "Un compagnon intelligent pour l'analyse et la prédiction du football."`
Lien « The story » de GraKelX : ajouter `label_fr: "L'histoire"`.

- [ ] **Step 4: Build (valide le YAML) + commit**

Run: `mise exec -- bundle _2.6.3_ exec jekyll build`
Expected: build vert (Jekyll échoue sur YAML invalide).

```bash
git add _data/i18n.yml _data/navigation.yml _data/projects.yml
git commit -m "feat: French strings, nav and project translations"
```

---

### Task 3: Pages FR + includes i18n

**Files:**
- Create: `_includes/localized-date.html`, `_pages/home-fr.html`,
  `_pages/about-fr.md`, `_pages/projects-fr.md`, `_pages/blog-fr.md`
- Modify: `index.html`, `_pages/about.md`, `_pages/blog.md`,
  `_pages/projects.md`, `_includes/post-card.html`,
  `_includes/project-card.html`, `404.html`

**Interfaces:**
- Consumes: `site.data.i18n` (clés tâche 2), `page.lang`.
- Produces: include `localized-date.html` avec params
  `date` (Date) et `lang` (string) ; pages avec front matter
  `lang: en|fr` et `alt: <URL version sœur>` (consommé tâche 4).

- [ ] **Step 1: Créer `_includes/localized-date.html` (copie exacte)**

```liquid
{% if include.lang == 'fr' %}
  {% assign m = include.date | date: '%m' | plus: 0 %}
  {{ include.date | date: '%-d' }} {{ site.data.i18n.fr.months[m] }} {{ include.date | date: '%Y' }}
{% else %}
  {{ include.date | date: '%b %-d, %Y' }}
{% endif %}
```

- [ ] **Step 2: Internationaliser les includes existants**

`_includes/post-card.html` — en tête :
`{% assign t = site.data.i18n[page.lang | default: 'en'] %}` ;
remplacer `{{ post.date | date: "%b %-d, %Y" }}` par
`{% include localized-date.html date=post.date lang=page.lang %}` ;
`{{ minutes }} min read` → `{{ minutes }} {{ t.read_time_suffix }}` ;
`aria-label="Categories"` → `aria-label="{{ t.categories_label }}"`.

`_includes/project-card.html` — en tête :
`{% assign t = site.data.i18n[page.lang | default: 'en'] %}` ;
`{{ project.description }}` →
`{{ project.description_fr | default: project.description }}` si
`page.lang == 'fr'`, sinon inchangé (Liquid `assign` de secours) ;
`aria-label="Technologies used"` → `aria-label="{{ t.technologies_label }}"` ;
`{{ link.label }}` → `{{ link.label_fr | default: link.label }}` si
`page.lang == 'fr'`, sinon inchangé.

- [ ] **Step 3: Front matter des pages EN + index EN tokenisé**

`index.html` : ajouter `lang: en` / `alt: /fr/` ; en tête
`{% assign t = site.data.i18n[page.lang | default: 'en'] %}` ; remplacer
les libellés par `{{ t.selected_projects }}`, `{{ t.all_projects }}`,
`{{ t.latest_writing }}`, `{{ t.all_articles }}`, `{{ t.more_about_me }}`,
`{{ t.read_the_blog }}` ; la date de `writing-list` devient
`{% include localized-date.html date=post.date lang=page.lang %}`.
`_pages/about.md`, `_pages/projects.md`, `_pages/blog.md` : ajouter
`lang: en` et `alt` correspondant (`/fr/about/`, `/fr/projects/`, `/fr/blog/`).
`_pages/blog.md` : `Subscribe via RSS` → `{{ t.subscribe_rss }}` (avec
`assign t` en tête du corps).

- [ ] **Step 4: Créer les 4 pages FR (front matter et copy exacts ci-dessous, prose traduite fidèlement)**

`_pages/home-fr.html` :

```yaml
---
layout: splash
permalink: /fr/
lang: fr
alt: /
description: "Shaheen Acheche est ingénieur et physicien et dirige l'équipe Quantum Graph Machine Learning chez Pasqal. Notes sur l'IA, la physique, l'open source et des projets personnels."
---
```

Miroir de `index.html` (mêmes includes, dates via `localized-date`) avec :
eyebrow « Ingénieur · Physicien · Responsable d'équipe », h1
« Salut, moi c'est Shaheen. », lead « Je dirige l'équipe Quantum Graph
Machine Learning chez Pasqal, où mon travail se situe à l'intersection de
la théorie des graphes, du machine learning et du calcul quantique. »,
note « J'écris sur ce que j'apprends, construis et désapprends parfois —
de l'open source à la physique, avec un jeu de cartes en guise d'intermède. »,
boutons `t.more_about_me` / `t.read_the_blog`.

`_pages/about-fr.md` :
`title: "À propos de moi"`, `permalink: /fr/about/`, `lang: fr`,
`alt: /about/`, description « Shaheen Acheche est ingénieur et physicien,
et dirige l'équipe Quantum Graph Machine Learning chez Pasqal. »
Corps : traduction fidèle de `about.md` (structure HTML identique), H2
« Ce sur quoi je travaille », « Parcours », « Ailleurs » ; intro
« Salut 👋, je suis Shaheen Acheche — ingénieur et physicien avec plus de
sept ans d'expérience en IA et machine learning. »

`_pages/projects-fr.md` :
`title: "Projets"`, `permalink: /fr/projects/`, `lang: fr`, `alt: /projects/`,
description « Projets open source et expériences de Shaheen Acheche, dont
GraKelX et Footix. », lead « Une sélection de ce que je construis et
maintiens. La plupart vit sur GitHub. »

`_pages/blog-fr.md` :
`title: "Blog"`, `permalink: /fr/blog/`, `lang: fr`, `alt: /blog/`,
description « Notes sur le machine learning, la physique, l'open source, et
tout ce qui éveille ma curiosité. », lead identique à la description,
lien RSS `{{ t.subscribe_rss }}`, liste `{% for post in site.posts %}`
avec `post-card.html` comme la version EN.

- [ ] **Step 5: `404.html` bilingue**

Remplacer le bloc texte par :

```html
  <h1>Page not found · Page introuvable</h1>
  <p>
    The page you were looking for doesn't exist — or it may have moved.
    <br>
    La page que vous cherchez n'existe pas — ou elle a été déplacée.
  </p>
  <div class="error-page__actions">
    <a class="btn btn--primary" href="{{ '/' | relative_url }}">Back home</a>
    <a class="btn btn--primary" href="{{ '/fr/' | relative_url }}">Retour à l'accueil</a>
    <a class="btn btn--inverse" href="{{ '/blog/' | relative_url }}">Browse the blog</a>
    <a class="btn btn--inverse" href="{{ '/fr/blog/' | relative_url }}">Parcourir le blog</a>
  </div>
```

- [ ] **Step 6: Build + assertions**

Run: `mise exec -- bundle _2.6.3_ exec jekyll build`
Puis vérifier (chaque grep doit réussir) :

```bash
test -f _site/fr/index.html -a -f _site/fr/about/index.html -a -f _site/fr/projects/index.html -a -f _site/fr/blog/index.html
grep -q "Salut, moi c'est Shaheen" _site/fr/index.html
grep -q "min de lecture" _site/fr/blog/index.html
grep -q "3 juillet 2026" _site/fr/index.html
grep -q "Jul 3, 2026" _site/index.html
grep -q "L'histoire" _site/fr/index.html
grep -q "Un fork maintenu de GraKeL" _site/fr/index.html
grep -q "Projets sélectionnés" _site/fr/index.html
grep -q "Selected projects" _site/index.html
```

Corriger tout ce qui rate (attendu : les deux derniers greps de page EN
prouvent que l'anglais n'a pas bougé).

- [ ] **Step 7: Commit**

```bash
git add _includes/localized-date.html _includes/post-card.html _includes/project-card.html \
  _pages/home-fr.html _pages/about-fr.md _pages/projects-fr.md _pages/blog-fr.md \
  index.html _pages/about.md _pages/blog.md _pages/projects.md 404.html
git commit -m "feat: French pages under /fr, i18n-aware cards and dates"
```

---

### Task 4: Masthead (bascule, switcher, nav FR), `<html lang>`, hreflang

**Files:**
- Create: `_layouts/default.html`, `_includes/masthead.html`
- Modify: `_includes/head/custom.html`, `assets/css/main.scss`

**Interfaces:**
- Consumes: `site.data.i18n` (tâche 2), `page.lang`, `page.alt`,
  `site.data.navigation.main` (`title_fr`, `url_fr`), tokens tâche 1.
- Produces: bouton `.theme-toggle` (aria-pressed, localStorage `theme`),
  switcher `.lang-switch`, `<html lang>` par page, hreflang sur pages
  traduites uniquement.

- [ ] **Step 1: Copier `_layouts/default.html` depuis le thème 4.28.0**

Source :
`https://raw.githubusercontent.com/mmistakes/minimal-mistakes/4.28.0/_layouts/default.html`
(si inaccessible, diff avec la copie vendée 4.27.3
`vendor/bundle/ruby/3.3.0/gems/minimal-mistakes-jekyll-4.27.3/_layouts/default.html`
et partir de la 4.27.3 si identique sur ce fichier). Deux changements
seulement :

1. Balise `<html>` :
   `<html lang="{{ page.lang | default: page.locale | default: site.locale | replace: '_', '-' | default: 'en' }}" class="no-js">`
2. `{% include_cached masthead.html %}` → `{% include masthead.html %}`
   avec le commentaire une ligne : le masthead dépend de la page.

- [ ] **Step 2: Copier `_includes/masthead.html` (4.28.0) et y insérer les extras**

En tête : `{% assign lang = page.lang | default: 'en' %}` puis
`{% assign t = site.data.i18n[lang] %}`.
Sous-titre : `{{ t.subtitle | default: site.subtitle | escape_once | strip }}`.
Boucle nav : pour chaque `link`, si `lang == 'fr'` utiliser
`link.url_fr | default: link.url` et `link.title_fr | default: link.title`
(Liquid `assign`, pas de ternaire).
Après `</ul>` des `visible-links`, avant le bouton `greedy-nav__toggle` :

```html
{% if page.alt %}
<ul class="lang-switch">
  {% if page.lang == 'fr' %}
    <li><a href="{{ page.alt | relative_url }}" aria-label="English">EN</a></li>
    <li aria-current="true">FR</li>
  {% else %}
    <li aria-current="true">EN</li>
    <li><a href="{{ page.alt | relative_url }}" aria-label="Français">FR</a></li>
  {% endif %}
</ul>
{% endif %}
<button class="theme-toggle" type="button" aria-pressed="false"
        aria-label="{{ t.theme_toggle | default: 'Toggle dark mode' }}">
  <i class="fas fa-moon" aria-hidden="true"></i>
  <i class="fas fa-sun" aria-hidden="true"></i>
</button>
<script>
(function(){
  var b=document.querySelector('.theme-toggle');
  if(!b){return;}
  function dark(){
    var h=document.documentElement;
    return h.dataset.theme==='dark'||(!h.dataset.theme&&window.matchMedia('(prefers-color-scheme: dark)').matches);
  }
  function sync(){b.setAttribute('aria-pressed',dark()?'true':'false');}
  b.addEventListener('click',function(){
    var t=dark()?'light':'dark';
    document.documentElement.dataset.theme=t;
    try{localStorage.setItem('theme',t);}catch(e){}
    sync();
  });
  sync();
})();
</script>
```

- [ ] **Step 3: `_includes/head/custom.html` — anti-FOUC + hreflang**

Garder le favicon ; ajouter :

```html
<script>
(function(){try{var t=localStorage.getItem('theme');if(t==='dark'||t==='light'){document.documentElement.dataset.theme=t;}}catch(e){}})();
</script>
{% if page.alt and page.lang %}
  {% assign alt_lang = 'fr' %}
  {% if page.lang == 'fr' %}{% assign alt_lang = 'en' %}{% endif %}
  <link rel="alternate" hreflang="{{ page.lang }}" href="{{ page.url | absolute_url }}">
  <link rel="alternate" hreflang="{{ alt_lang }}" href="{{ page.alt | absolute_url }}">
  {% if page.lang == 'fr' %}
  <link rel="alternate" hreflang="x-default" href="{{ page.alt | absolute_url }}">
  {% else %}
  <link rel="alternate" hreflang="x-default" href="{{ page.url | absolute_url }}">
  {% endif %}
{% endif %}
```

- [ ] **Step 4: Styles du bouton/switcher dans `main.scss`**

Ajouter (section dédiée « Masthead extras ») :

```scss
.greedy-nav .theme-toggle {
  display: inline-flex;
  align-items: center;
  padding: 0.25rem 0.5rem;
  color: inherit;
  background: transparent;
  border: 0;
  border-radius: 6px;
  cursor: pointer;
}

.greedy-nav .theme-toggle:hover {
  background: var(--surface);
}

.greedy-nav .lang-switch {
  display: flex;
  gap: 0.35rem;
  margin: 0 0.75rem 0 0.5rem;
  padding: 0;
  list-style: none;
  font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, Monaco,
    "Roboto Mono", "Courier New", monospace;
  font-size: 0.75rem;
}

.greedy-nav .lang-switch li[aria-current="true"] {
  color: var(--text-muted);
}

.theme-toggle .fa-sun { display: none; }
:root[data-theme="dark"] .theme-toggle .fa-sun { display: inline-block; }
:root[data-theme="dark"] .theme-toggle .fa-moon { display: none; }
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) .theme-toggle .fa-sun { display: inline-block; }
  :root:not([data-theme="light"]) .theme-toggle .fa-moon { display: none; }
```

(fermer l'accolade du media query).

- [ ] **Step 5: Build + assertions**

Run: `mise exec -- bundle _2.6.3_ exec jekyll build`
Puis :

```bash
grep -q 'class="theme-toggle"' _site/index.html
grep -q "localStorage.getItem('theme')" _site/index.html
grep -q 'matchMedia' _site/index.html
grep -q 'hreflang="fr"' _site/index.html
grep -q '<html lang="en-US"' _site/index.html
grep -q 'href="/fr/"' _site/index.html
grep -q '<html lang="fr"' _site/fr/index.html
grep -q 'href="/fr/about/"' _site/fr/index.html
grep -q 'hreflang="en"' _site/fr/index.html
grep -q 'Basculer le thème sombre' _site/fr/index.html
test "$(grep -o 'href="/fr/about/"' _site/about/index.html | wc -l)" = 1   # switcher seulement, pas la nav
grep -q '<html lang="fr"' _site/studies/soutenance-de-these/index.html
! grep -q 'hreflang' _site/grakelx-and-some-thoughts-about-open-source/index.html
! grep -q 'class="lang-switch"' _site/grakelx-and-some-thoughts-about-open-source/index.html
grep -q 'Page introuvable' _site/404.html
```

Expected : tous verts. Le comptage `= 1` prouve que le masthead n'est pas
caché entre pages (Review Focus 3) ; les deux négations prouvent hreflang
absent des posts (Review Focus 4).

- [ ] **Step 6: Commit**

```bash
git add _layouts/default.html _includes/masthead.html _includes/head/custom.html assets/css/main.scss
git commit -m "feat: theme toggle, EN/FR switcher, per-page html lang, hreflang"
```

---

### Task 5: Script de vérification + README

**Files:**
- Create: `bin/check.sh`
- Modify: `README.md` (section Structure)

**Interfaces:**
- Consumes: tout ce qui précède ; réutilise les assertions clés des tâches
  3 et 4 pour un cycle unique `build + assert`.

- [ ] **Step 1: Créer `bin/check.sh` (copie exacte, puis `chmod +x`)**

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

mise exec -- bundle _2.6.3_ exec jekyll build --quiet
site=_site
fail() { echo "FAIL: $1" >&2; exit 1; }

grep -q 'data-theme="dark"' "$site/assets/css/main.css" || fail "tokens sombres absents"
grep -q 'prefers-color-scheme: dark' "$site/assets/css/main.css" || fail "thème système absent"
for p in fr fr/about fr/projects fr/blog; do
  test -f "$site/$p/index.html" || fail "page FR manquante: /$p/"
done
grep -q "Salut, moi c'est Shaheen" "$site/fr/index.html" || fail "accueil FR"
grep -q 'min de lecture' "$site/fr/blog/index.html" || fail "temps de lecture FR"
grep -q '3 juillet 2026' "$site/fr/index.html" || fail "date FR"
grep -q 'Jul 3, 2026' "$site/index.html" || fail "date EN altérée"
grep -q 'Selected projects' "$site/index.html" || fail "texte EN altéré"
grep -q 'class="theme-toggle"' "$site/index.html" || fail "bascule absente"
grep -q "localStorage.getItem('theme')" "$site/index.html" || fail "anti-FOUC absent"
grep -q 'hreflang="fr"' "$site/index.html" || fail "hreflang absent"
grep -q '<html lang="fr"' "$site/fr/about/index.html" || fail "lang fr absent"
grep -q '<html lang="fr"' "$site/studies/soutenance-de-these/index.html" || fail "post FR lang"
! grep -q 'hreflang' "$site/grakelx-and-some-thoughts-about-open-source/index.html" || fail "hreflang sur un post"
grep -q 'Page introuvable' "$site/404.html" || fail "404 bilingue"

echo "OK: thème sombre + i18n FR vérifiés."
```

- [ ] **Step 2: Documenter dans `README.md` (section Structure)**

Ajouter deux lignes :

```markdown
- `_data/i18n.yml` — English/French UI strings; French pages live under `/fr/…`
- `bin/check.sh` — builds the site and asserts the theme and FR pages
```

- [ ] **Step 3: Exécuter `./bin/check.sh`**

Run: `./bin/check.sh`
Expected: `OK: thème sombre + i18n FR vérifiés.` — tout échec se corrige
avant commit.

- [ ] **Step 4: Commit**

```bash
git add bin/check.sh README.md
git commit -m "chore: build check script for theme and FR pages"
```

---

## Revue humaine après implémentation

- Rendu visuel du mode sombre (palette ajustable dans
  `assets/css/main.scss`, mixin `dark-theme`) — relecture par Shaheen.
- Wording français de toutes les pages FR — relecture par Shaheen (c'est sa
  voix).
