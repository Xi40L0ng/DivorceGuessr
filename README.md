# DivorceGuessr

**Can 15 survey items distinguish the two recorded marital status groups nearly as well as all 54?** This R project, built from a supervised learning exercise, compares three classifiers with simple reference rules. The Shiny interface also lets readers try fictional profiles with the short model.

> **En français.** Cet exercice d’apprentissage supervisé compare trois modèles sur une enquête de 170 personnes, mariées ou divorcées. Avec 15 questions, ils retrouvent le statut observé dans environ 97 à 98 % des cas, presque aussi bien qu’avec les 54. Les scores décrivent cet échantillon et ne prédisent pas un divorce. L’application et la synthèse sont en français.

[French brief (PDF)](Synthese.pdf) · [Démarrage et corrections](DEMARRAGE.md) · [Results](results/summary.csv)

![Shiny comparison of three models and reference rules using the 15-item questionnaire](docs/preview.png)

## Main result

With 15 items, the three models average 97.1 to 97.6% accuracy. Using all 54 adds between 0.1 and 1.1 percentage points. The short list therefore keeps most of the information the models use in this sample. One point is fewer than two people out of 170, so small gaps should not be read as a ranking.

Two simple rules put these scores in context. Adding up the answers averages 98.47% on 15 items and 100% on 54. A single item chosen inside each training fold averages 97.47% and 96.29%. The two groups answer very differently in this survey, which makes them easy to separate. These results describe this data set. They say nothing general about the methods, and do not establish anyone's future risk of divorce.

| Method | Accuracy · 15 items | Accuracy · 54 items | Balanced accuracy · 15 | Balanced accuracy · 54 |
|---|---:|---:|---:|---:|
| Majority class | 50.59% | 50.59% | 50.00% | 50.00% |
| Best single item, chosen in training | 97.47% | 96.29% | 97.45% | 96.26% |
| Sum of answers, one cut-off | 98.47% | 100.00% | 98.45% | 100.00% |
| Ridge logistic regression | 97.65% | 98.12% | 97.62% | 98.10% |
| Random forest | 97.53% | 97.65% | 97.51% | 97.62% |
| Radial SVM | 97.12% | 98.24% | 97.10% | 98.21% |

## Run locally

Use R 4.4 or newer. From the extracted project root, run these commands in a terminal. The setup script only installs missing packages. The app reads the bundled evaluation and fits its illustration locally.

~~~sh
Rscript scripts/setup.R
Rscript tests/check.R
Rscript -e "shiny::runApp('.')"
~~~

To regenerate the four result tables, run the following from the same directory.

~~~sh
Rscript scripts/evaluate.R
Rscript tests/check.R
~~~

Tested with R 4.5.0, shiny 1.10.0, e1071 1.7-16 and randomForest 4.7-1.2. The simple rules were added and all results regenerated on R 4.3.3, with identical scores for the original models. Other package versions may change numerical results.

## What was measured

- The [survey](data/responses.csv) contains 170 observations with 54 integer answers from 0 to 4. The label is observed marital status, coded as 0 for married (86) and 1 for divorced (84). The file uses semicolons as field separators.
- There are 150 distinct full response patterns and 126 on the [short list](data/items.csv). Repetition of a response pattern alone does not establish duplicate people.
- Both feature sets use the same five folds, repeated with seeds 1 through 10. All rows sharing a short pattern stay in one fold. Group assignment balances class counts and keeps large groups together. Rows carry equal weight.
- Within each repeat, the [fold counts](results/folds.csv) are pooled into [one confusion matrix per model and feature set](results/runs.csv). Accuracy is the correct fraction of the 170 rows. Balanced accuracy averages sensitivity and specificity. The reported numbers are means across repeats. Their ranges in the app describe variation across splits.
- The [implementation](R/models.R) standardizes predictors on the training data for the logistic model and SVM. The logistic penalty is half the sum of squared slopes, with an unpenalized intercept. The random forest uses 301 trees. The radial SVM uses C = 10 and gamma = 1 / number of features.
- The simple rules learn everything on the training rows. The single-item rule picks the item and cut-off with the highest training accuracy. The sum rule only learns its cut-off. Higher answers go with the divorced group for all 54 items, so no recoding is needed.
- The [item table](results/items.csv) scores each item alone on the same folds. It covers all 54 items and is descriptive. Picking its top row afterwards would be optimistic, which is why the comparison above selects the item inside each fold.

## Interpretation and limitations

The original course project explored these same data before settling on the 15 items. Grouping identical profiles prevents them from straddling a split, but the original feature choice can still make short-form scores optimistic. A follow-up study should select items inside training folds or test the frozen list in a separate sample. A forecast would also require outcomes collected later.

The optional sandbox fits the 15-item SVM on the full sample, separately from evaluation. Enter fictional response codes only. The short topic labels are paraphrases, not a validated survey translation. No personal responses are written to disk by the application.

## Provenance

Portfolio reconstruction of the collective **DivorceGuessr** coursework by Alexandre Szelag and classmates. This edition rebuilds the analysis from the data and project notes. It replaces saved model objects and console history with runnable code.

[Divorce Predictors data set](https://doi.org/10.24432/C53W5P) [Dataset]. (2019). UCI Machine Learning Repository. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The 170 rows and all 55 numeric columns match the UCI CSV. The original course headers Q1–Q54 and Divorce are retained. The item summaries and new evaluation are adaptations. The data license applies to the dataset.
