# 🏦 Le Salaire et la Bancarisation en Côte d'Ivoire

> **Le salaire influence-t-il le fait d'être bancarisé ?**  
> Analyse économétrique à partir des données EHCVM 2021–2022

[![Langage](https://img.shields.io/badge/langage-R-276DC3?logo=r)](https://www.r-project.org/)
[![Données](https://img.shields.io/badge/données-EHCVM%202021--2022-green)](https://www.worldbank.org/en/programs/lsms/initiatives/lsms-ISA/EHCVM)
[![Niveau](https://img.shields.io/badge/niveau-Master%201%20Éco.%20Appliquée-blue)](https://u-paris.fr)
[![Université](https://img.shields.io/badge/université-Paris%20Cité-red)](https://u-paris.fr)

---

## 📋 Description

Ce projet de recherche examine l'**effet causal du salaire sur la probabilité d'être bancarisé** en Côte d'Ivoire, en utilisant un modèle Probit estimé sur un échantillon de **4 564 individus salariés** issus de l'Enquête Harmonisée sur les Conditions de Vie des Ménages (EHCVM) 2021–2022.

### Résultat principal

> Une hausse de **1 % du salaire annuel** est associée à une augmentation de **0,052 point de pourcentage** de la probabilité d'être bancarisé — un effet significatif mais modéré au regard d'autres déterminants comme la possession d'un téléphone portable (**+31,02 pp**) ou l'accès à Internet (**+11,20 pp**).

---

## 👥 Auteurs

| Nom | Formation |
|-----|-----------|
| **Ryan Tchokouaha** | Master 1 Économie Appliquée — Université Paris Cité |
| **Ivan Kodja** | Master 1 Économie Appliquée — Université Paris Cité |

*Année académique 2025–2026*

---

## 📊 Données

| Caractéristique | Détail |
|----------------|--------|
| **Source** | EHCVM 2021–2022 (UEMOA / Banque Mondiale) |
| **Pays** | Côte d'Ivoire |
| **Échantillon** | 4 564 individus salariés |
| **Taux de bancarisation** | 71,1 % (n = 3 244) bancarisés / 28,9 % (n = 1 320) non bancarisés |
| **Salaire moyen** | 1 431 218 FCFA (médiane : 863 839 FCFA) |

---

## 🔬 Méthodologie

### Variable dépendante
- **Bancarisation** (binaire) : détention d'au moins un compte auprès d'une institution financière formelle réglementée

### Variable explicative principale
- **Log du salaire annuel** (en millions de FCFA)

### Variables de contrôle

| Variable | Type | Description |
|----------|------|-------------|
| Âge | Continu | Effets du cycle de vie |
| Sexe | Binaire | 1 = homme, 0 = femme |
| Niveau d'éducation | Catégoriel (9 modalités) | Du sans instruction au supérieur |
| Téléphone portable | Binaire | 1 = oui, 0 = non |
| Accès à Internet | Binaire | 1 = oui, 0 = non |
| Heures travaillées | Continu | Intensité de l'activité professionnelle |
| Arrêt maladie | Binaire | Proxy de protection sociale |
| CSP | Catégoriel (6 modalités) | Du stagiaire au cadre supérieur |

### Modèle économétrique

Le modèle s'appuie sur un **cadre latent** :

$$B_i^* = X_i\beta + \varepsilon_i \quad \text{avec} \quad B_i = \mathbf{1}[B_i^* > 0]$$

Deux spécifications ont été comparées (Probit vs Logit) selon les critères AIC, BIC, pseudo-R² et courbe ROC. Le **modèle Probit** est retenu.

| Critère | Logit | Probit | Meilleur |
|---------|-------|--------|----------|
| AIC | 4069,41 | **4066,93** | Probit ✅ |
| BIC | 4197,92 | **4195,45** | Probit ✅ |
| Pseudo-R² | 0,2660 | **0,2665** | Probit ✅ |

---

## 📈 Principaux résultats (Effets marginaux moyens)

| Variable | Effet marginal (pp) | Interprétation |
|----------|--------------------:|----------------|
| **Log(salaire)** | **+0,052** | +1 % de salaire → +0,052 pp de probabilité |
| Téléphone portable | **+31,02** | Effet le plus important du modèle |
| Accès à Internet | **+11,20** | Intégration numérique déterminante |
| Niveau Bac+2 tech (sec. tech. 2) | +23,81 | Forte prime à la formation technique |
| Niveau postsecondaire | +16,03 | Capital humain comme levier |
| Âge (+1 an) | +0,36 | Effet positif du cycle de vie |
| Être une femme | −1,95 | Légères inégalités de genre |

---

## 🗂️ Structure du projet

```
├── data/
│   └── EHCVM_2021_2022_CI.csv     # Données brutes (non versionnées)
├── scripts/
│   ├── 01_nettoyage.R             # Préparation et nettoyage des données
│   ├── 02_stats_desc.R            # Statistiques descriptives et graphiques
│   ├── 03_tests.R                 # Tests de Student et du chi²
│   ├── 04_vif.R                   # Test de multicolinéarité (VIF)
│   └── 05_modeles.R               # Estimation Probit / Logit et effets marginaux
├── outputs/
│   ├── figures/                   # Graphiques exportés
│   └── tables/                    # Tableaux de résultats
├── rapport/
│   └── Salaire_et_bancarisation.pdf   # Rapport final
└── README.md
```

---

## ⚙️ Prérequis

### Logiciel

- **R** ≥ 4.2.0

### Packages R requis

```r
install.packages(c(
  "tidyverse",    # Manipulation des données
  "haven",        # Import fichiers EHCVM (.dta / .sav)
  "ggplot2",      # Visualisations
  "margins",      # Effets marginaux moyens
  "pROC",         # Courbes ROC
  "car",          # Test VIF
  "lmtest",       # Tests économétriques
  "stargazer"     # Tableaux de résultats
))
```



> ⚠️ Les données EHCVM sont soumises à des conditions d'accès. Elles ne sont **pas incluses** dans ce dépôt. Elles peuvent être téléchargées sur le portail de la [Banque Mondiale](https://microdata.worldbank.org/).

---

## 📚 Références clés

- Demirguc-Kunt & Klapper (2012). *Measuring financial inclusion: The Global Findex Database.* World Bank Policy Research Working Paper 6025.
- Allen et al. (2016). *The foundations of financial inclusion.* Journal of Financial Intermediation, 27, 1–30.
- Jack & Suri (2016). *The long-run poverty and gender impacts of mobile money.* Science, 354(6317), 1288–1292.
- Lusardi & Mitchell (2014). *The economic importance of financial literacy.* Journal of Economic Literature, 52(1), 5–44.
- Sahay et al. (2020). *The promise of fintech.* IMF Departmental Paper 20/09.

---

## 📄 Licence

Ce projet est réalisé dans un cadre académique. Toute réutilisation doit mentionner les auteurs et l'Université Paris Cité.
