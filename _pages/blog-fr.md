---
layout: splash
title: Blog
permalink: /fr/blog/
lang: fr
alt: /blog/
description: "Notes sur le machine learning, la physique, l'open source, et tout ce qui éveille ma curiosité."
---

{% assign t = site.data.i18n[page.lang] %}
<div class="page-header content-narrow">
  <h1 class="page__title">{{ page.title }}</h1>
  <p class="page__lead">
    Notes sur le machine learning, la physique, l'open source, et tout ce qui
    éveille ma curiosité.
  </p>
  <p class="blog-subscribe">
    <a href="{{ '/feed.xml' | relative_url }}">
      <i class="fas fa-rss" aria-hidden="true"></i> {{ t.subscribe_rss }}
    </a>
  </p>
</div>

<div class="post-list content-narrow">
  {% for post in site.posts %}
    {% include post-card.html post=post %}
  {% endfor %}
</div>
