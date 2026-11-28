---
layout: splash
title: Projects
permalink: /projects/
lang: en
alt: /fr/projects/
description: "Open-source projects and experiments by Shaheen Acheche, including GraKelX and Footix."
---

<div class="page-header">
  <h1 class="page__title">{{ page.title }}</h1>
  <p class="page__lead">
    A selection of things I build and maintain. Most of them live on GitHub.
  </p>
</div>

<div class="project-grid">
  {% for project in site.data.projects %}
    {% include project-card.html project=project heading="h2" %}
  {% endfor %}
</div>
