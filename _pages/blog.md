---
layout: splash
title: Blog
permalink: /blog/
lang: en
alt: /fr/blog/
description: "Notes on machine learning, physics, open source, and the things I get curious about."
---

{% assign lang = page.lang | default: 'en' %}
{% assign t = site.data.i18n[lang] %}
<div class="page-header content-narrow">
  <h1 class="page__title">{{ page.title }}</h1>
  <p class="page__lead">
    Notes on machine learning, physics, open source, and the things I get
    curious about.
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
