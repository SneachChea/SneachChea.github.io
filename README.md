# Shaheen Acheche — personal website

Built with [Jekyll](https://jekyllrb.com/) and the
[Minimal Mistakes](https://mmistakes.github.io/minimal-mistakes/) theme, pinned
to version 4.28.0.

## Local preview

Ruby 3.3 is pinned with [mise](https://mise.jdx.dev/) in `.mise.toml`, and gems
are installed in `vendor/bundle` so they stay isolated from the system Ruby.

### First-time setup

Install mise if it is not already available:

```bash
curl https://mise.run | sh
```

Then, from the project root:

```bash
./bin/setup
```

This installs Ruby 3.3, Bundler 2.6.3, and the project gems.

### Start the server

```bash
./bin/serve
```

Then open <http://localhost:4000>. You can pass Jekyll options through the
script, for example:

```bash
./bin/serve --drafts
```

The first build downloads the remote theme, so it can take a moment.

### Manual commands

If you prefer to run the steps yourself:

```bash
mise install
mise exec -- gem install bundler -v 2.6.3 --no-document
mise exec -- bundle _2.6.3_ install
mise exec -- bundle _2.6.3_ exec jekyll serve --livereload
```

## Structure

- `_posts/` — articles, written in Markdown
- `_pages/` — About, Projects, and Blog pages (French mirrors under `/fr/…`)
- `_data/i18n.yml` — English/French UI strings used by the shared includes
- `_data/projects.yml` — project cards used on the home and Projects pages
- `_includes/` — card components and small theme overrides
- `assets/css/main.scss` — typography and layout overrides
- `bin/check.sh` — builds the site and asserts the dark theme and FR pages
