---
layout: splash
title: Projets
permalink: /fr/projects/
lang: fr
alt: /projects/
description: "Projets open source et expériences de Shaheen Acheche, dont GraKelX et Footix."
---

<div class="page-header">
  <h1 class="page__title">{{ page.title }}</h1>
  <p class="page__lead">
    Une sélection de ce que je construis et maintiens. La plupart vit sur
    GitHub.
  </p>
</div>

<div class="project-grid">
  {% for project in site.data.projects %}
    {% include project-card.html project=project heading="h2" %}
  {% endfor %}
</div>
