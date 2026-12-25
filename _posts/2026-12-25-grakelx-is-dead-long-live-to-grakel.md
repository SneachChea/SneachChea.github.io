---
layout: single
title: "GraKelX is dead. Long live GraKeL!"
date: 2026-12-25
permalink: /grakelx-is-dead-long-live-grakel/
description: "Why I archived my fork of GraKeL, what made it back upstream, and why six GitHub stars don't tell the whole story."
categories:
  - open-source
  - machine-learning
---

<a id="english"></a>
**English** · [Lire en français](#francais)

Back in July, I [wrote about why I’d forked GraKeL]({% post_url 2026-07-03-grakelx-and-some-thoughts-about-open-source %}). I needed it for work, the version on PyPI didn’t play nicely with NumPy 2, and things were pretty quiet on the maintenance front. Starting [GraKelX](https://github.com/SneachChea/GraKelX) seemed like a reasonable way to get things moving.

Six months later, I’ve archived the fork. I still need [GraKeL](https://github.com/ysig/GraKeL/). It’s the *X* I no longer need.

## Why keep two packages alive?

As far as I could tell, hardly anyone was using GraKelX. No stars, no forks. That doesn’t prove nobody installed it, but I could see where this was heading: I’d have a repo full of fixes for GraKeL, and the people who could actually use them would still be installing GraKeL.

What changed my mind was an issue I opened on the original project. I posted it to say, essentially, “Hey, I forked GraKeL. Here’s what I’ve been doing.” Ioannis Siglidis, one of GraKeL’s creators, came back with a better idea: why not send him pull requests so he could merge the changes into GraKeL itself?

One reason I’d gone with a fork was that I wanted to use coding agents without making that choice for anyone else. It turned out Ioannis was quite keen on them himself. He even offered to put some of his own tokens toward getting GraKeL back in shape. At that point, I couldn’t think of a good reason to keep the projects separate. I started bringing the fixes back upstream.

## What made it back?

Coding agents make it remarkably easy to take a copy of a package and go your own way. But there’s a practical question they don’t answer: where do you want the fixes to end up? I started GraKelX because *I* needed GraKeL. I never wanted to be the only person who benefited from the work.

GraKeL now runs on recent Python 3 releases. We’ve fixed bugs and trimmed down the CI. Not everything has made it across yet: I’m still sitting on a few improvements, including some speedups in the C code.

## Was it worth it?

I had a look at GraKeL’s GitHub star history. Most of the changes landed this summer. As I write this on December 25, I count maybe six more stars since then, and if anything, the pace has slowed. If I was hoping to spot the effect of those fixes on a graph, well, I couldn’t.

Would I do it again? Absolutely. GraKeL fills a niche: when I need to compare graph kernels in Python, I want to be able to try a different kernel the way I’d try a different estimator in scikit-learn. GraKeL is still one of the best packages I know for that. And now the next person who needs those fixes won’t have to stumble across my fork to get them.

The 1000000$ question isn’t how many stars GraKeL can pick up. It’s which of the graph kernels published in the last few years I’ll be able to try in GraKeL next.

---

<a id="francais"></a>
## GraKelX est mort. Vive GraKeL !

[Read in English](#english) · **Français**

En juillet, [j’expliquais pourquoi j’avais créé un fork de GraKeL]({% post_url 2026-07-03-grakelx-and-some-thoughts-about-open-source %}). J’en avais besoin pour mon travail, la version publiée sur PyPI faisait mauvais ménage avec NumPy 2 et, côté maintenance, c’était plutôt calme. Pour faire avancer les choses, lancer [GraKelX](https://github.com/SneachChea/GraKelX) me semblait être une bonne idée.

Six mois plus tard, j’ai archivé le fork. J’ai toujours besoin de [GraKeL](https://github.com/ysig/GraKeL/). C’est du *X* que je peux me passer.

### Pourquoi faire vivre deux projets ?

Je n’avais pas vraiment l’impression que GraKelX servait à grand monde. Pas une étoile, pas un fork. Ça ne veut pas dire que personne ne l’avait installé, mais je voyais assez bien où ça me menait : j’allais me retrouver avec un dépôt plein de correctifs pour GraKeL, pendant que les gens à qui ces correctifs auraient pu servir continueraient, eux, à installer GraKeL.

Le déclic est venu d’une *issue* que j’ai ouverte sur le dépôt d’origine. En gros, mon message disait : « J’ai fait un fork de GraKeL, voilà ce que j’en ai fait. » Ioannis Siglidis, l’un des créateurs de GraKeL, m’a proposé plus simple : pourquoi ne pas lui envoyer des *pull requests* pour qu’il puisse intégrer mes changements directement dans GraKeL ?

Si j’avais choisi de faire un fork, c’était notamment pour pouvoir travailler avec des agents de code sans imposer ce choix à qui que ce soit. Or, il se trouve que l’idée plaisait bien à Ioannis. Il m’a même proposé d’y consacrer une partie de ses propres tokens pour remettre GraKeL sur pied. À partir de là, je ne voyais plus trop l’intérêt de maintenir deux projets. J’ai commencé à rapatrier mes correctifs dans GraKeL.

### Et concrètement, qu’est-ce qui a changé ?

Avec les agents de code, il est devenu très facile de copier un logiciel et de partir de son côté. Reste une question très terre à terre : où est-ce qu’on veut que les correctifs arrivent ? J’avais créé GraKelX parce que *moi*, j’avais besoin de GraKeL. Mais je n’avais pas envie que ce travail ne serve qu’à moi.

Aujourd’hui, GraKeL fonctionne avec les versions récentes de Python 3. On a corrigé des bugs et allégé la CI. Je n’ai pas encore tout proposé : il me reste notamment quelques optimisations dans la partie C qui pourraient faire gagner du temps de calcul.

### Est-ce que ça valait le coup ?

Je suis allé voir l’historique des étoiles de GraKeL sur GitHub. Le gros des changements date de cet été. À l’heure où j’écris, le 25 décembre, je compte peut-être six étoiles de plus depuis, et le rythme aurait même plutôt ralenti. Si j’espérais voir l’effet des correctifs sur une courbe, c’est raté.

Est-ce que je le referais ? Oui, sans hésiter. GraKeL occupe une niche : quand je compare des noyaux de graphes en Python, j’ai envie de pouvoir changer de noyau aussi simplement que je change d’estimateur dans scikit-learn. Pour ça, GraKeL reste à mes yeux l’un des meilleurs outils disponibles. Et la prochaine personne qui aura besoin de ces correctifs n’aura pas à tomber par hasard sur mon fork pour en profiter.

La vraie question pour moi, ce n’est pas combien d’étoiles GraKeL va gagner. C’est plutôt : parmi les noyaux de graphes publiés ces dernières années, lesquels pourra-t-on bientôt essayer dans GraKeL ?
