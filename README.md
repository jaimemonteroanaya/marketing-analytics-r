# Marketing Analytics in R

Five business cases from the *Marketing in the Digital Age* course, solved in **R**: what makes customers buy or install, and how to split a market into segments worth targeting.

| | Case | Question | Methods |
|---|---|---|---|
| 1 | Seatscom | Which customers respond to an online sofa promotion? | Logistic regression, odds ratios |
| 2 | Outdooring vs. PowerYS | What drives app installations on Google Play? | Logistic regression, standardized coefficients |
| 3 | Lynx Supermarkets | How do supermarket customers differ, and which segments exist? | t-tests, ANOVA, chi-square, hierarchical clustering (Ward) |
| 4 | Canyonero Motor Company | Which car buyers should a new SUV brand target in Europe? | Hierarchical clustering (Ward), segment profiling |

---

## 1. Buyer behavior: what makes customers buy or install

### Seatscom: response to an online promotion
[`01_seatscom_promotion.R`](src/01_seatscom_promotion.R) · 19,342 customers, 0.58% bought

- **Household size** and **age** reduce the chance of buying: each extra household member cuts the odds by 41%, and each extra year of age by 16%.
- **Income** increases it: +32% odds per €1,000 of monthly household income.
- The number of previous ads and gender have **no significant effect**, so sending more emails did not help.
- A higher offered **price** goes with *more* purchases (odds ×2.7 per unit). Because each customer was offered a different sofa model based on past purchases, this most likely reflects that higher-value models went to more interested customers. It is not a causal price effect.

### Outdooring vs. PowerYS: drivers of app installations
[`02_app_installation_drivers.R`](src/02_app_installation_drivers.R) · the same model applied to two app companies

| Driver (odds ratio) | Outdooring: outdoor apps | PowerYS: productivity apps |
|---|---|---|
| Installation rate | 1.44% (64,755 views, 27,391 users) | 7.99% (37,018 views, 24,758 users) |
| Apps of the brand already used | **×4.09 per app** | not significant |
| Urban lifestyle (1–7) | **×0.59 per point** (less urban users install more) | **×1.66 per point** |
| Age | not significant | **×0.82 per year** (younger users) |
| App rating | not significant | **×2.16 per point** |
| Number of reviews | not significant | **×1.27** |
| Dynamic ad (vs. static) | **×1.37** | not significant |

![Relative importance of each driver](images/app_installation_drivers.svg)

**Takeaways**
- **Outdooring** grows through its existing users. The strongest driver by far is how many of its apps a user already has, so it should cross-sell inside its own user base, target less urban profiles and keep using dynamic ads.
- **PowerYS** depends on the app itself. Rating and reviews matter and ad format does not, so it should invest in app quality and ratings and target young, urban users.
- The same model gives opposite results in two markets, which is why the analysis has to be run company by company.

---

## 2. Customer segmentation

### Lynx Supermarkets
[`03_lynx_supermarkets.R`](src/03_lynx_supermarkets.R) · survey of 909 customers

**Group differences**
- Spending and purchase frequency do **not** differ by gender or habitat, but they differ strongly by **age** (ANOVA, p < 0.001): average spend per visit rises from €26 for 18–35-year-olds to €106 for customers aged 66 or more.
- The importance of price, assortment and quality also depends mainly on age. Assortment matters more to rural customers.
- **Urban** customers are more willing to buy online (46.9% vs. 37.5%, chi-square p = 0.005), so the online logistics network should start in cities.
- Customers willing to buy online have more Instagram followers (381 vs. 286, p < 0.001), so they are the right profile to spread the word about the online service.

**Segments** (Ward clustering on spending, frequency, the importance of price, assortment and quality, and willingness to buy online). The dendrogram's first split separates a premium group. Cutting at three clusters also splits the rest into two clearly different groups:

| Segment | Size | Spend per visit | Visits per month | Most valued | Buys online | Urban | Profile |
|---|---|---|---|---|---|---|---|
| Mainstream shoppers | 530 (58%) | €42 | 7.8 | Price, assortment | 21% | 42% | Mostly 36–65 |
| Young budget shoppers | 108 (12%) | €20 | 9.5 | Price | 24% | 79% | 63% aged 18–35 |
| Premium online shoppers | 271 (30%) | €119 | 2.6 | Quality, assortment | 92% | 72% | 85% aged 46+ |

![Dendrogram of Lynx customers](images/lynx_dendrogram.svg)

**Recommendation:** for the online channel, target the **premium online shoppers**. They spend almost three times as much per visit, 92% are willing to buy online and most live in cities. The mainstream segment remains the core of the physical discount stores.

### Canyonero Motor Company
[`04_canyonero_motors.R`](src/04_canyonero_motors.R) · 1,203 newsletter subscribers

| Segment | Size | Willingness to pay | Values most | Income | Household | Age | Urban | Male |
|---|---|---|---|---|---|---|---|---|
| Affluent family SUV buyers | 218 | €51,200 | SUV features, driving comfort, safety | €79,900 | 3.5 | 50 | 80% | 11% |
| Young low-budget drivers | 286 | €17,900 | Nothing in particular | €23,200 | 0.6 | 21 | 79% | 50% |
| Safety-focused mid-market | 699 | €28,500 | Safety | €38,900 | 1.9 | 48 | 51% | 66% |

**Recommendation:** an American SUV brand should target the **affluent family SUV buyers**. They have the highest willingness to pay, they value exactly what an SUV offers, and they are mainly urban women around 50 with families.

---

## Note on the model

In the app-installation data, the column `app` is the identifier of each app, not a measurement, so it is not used as a numeric predictor. The model uses `already` instead: the number of the company's apps the user already has.

## Project structure

```
├── data/
│   ├── U2 ex1.Rdata
│   ├── U2 ex2.Rdata
│   ├── U2 ex3.Rdata
│   └── exercises_data.Rdata
├── src/
│   ├── 01_seatscom_promotion.R
│   ├── 02_app_installation_drivers.R
│   ├── 03_lynx_supermarkets.R
│   └── 04_canyonero_motors.R
└── images/                         charts shown above
```

## Run it

The scripts use base R and the `stats` package only. Open the repository folder as the working directory and run each script, for example:

```r
source("src/03_lynx_supermarkets.R")
```

## Data

The datasets were provided in the *Marketing in the Digital Age* course as `.Rdata` files:

- `data/U2 ex1.Rdata`: object `promo_data`, used by `src/01_seatscom_promotion.R`.
- `data/U2 ex2.Rdata`: object `customer_data_augmented` (Outdooring), used by `src/02_app_installation_drivers.R`.
- `data/U2 ex3.Rdata`: object `customer_data_augmented` (PowerYS), used by `src/02_app_installation_drivers.R`.
- `data/exercises_data.Rdata`: objects `lynx` and `canyonero`, used by `src/03_lynx_supermarkets.R` and `src/04_canyonero_motors.R`.

---

Built by **Jaime Montero Anaya** as part of the *Marketing in the Digital Age* course in the Bachelor in Business Analytics at Universidad Autónoma de Madrid. Code and comments are in Spanish.

[LinkedIn](https://www.linkedin.com/in/jaime-montero-anaya-5b64b12a3) · [More projects](https://github.com/jaimemonteroanaya)
