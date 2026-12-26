# Ouvrir le projet

1. Décompresse l’archive dans un dossier accessible en écriture.
2. Ouvre **DivorceGuessr.Rproj** dans RStudio avec R 4.4 ou plus récent.
3. Dans la console R, lance les lignes suivantes. La première installe uniquement les bibliothèques manquantes depuis le CRAN. Une connexion peut donc être nécessaire au premier lancement.

~~~r
source("scripts/setup.R")
source("tests/check.R")
shiny::runApp(".")
~~~

Une fois les bibliothèques installées, l’application fonctionne en local avec les données incluses. Dans RStudio, le bouton **Stop** arrête le serveur. Le fichier [README.md](README.md) présente la méthode, les résultats et les commandes de reproduction en anglais.

## Ce qui a changé

- La comparaison inclut deux règles simples : la meilleure question unique, choisie dans chaque pli, et la somme des réponses avec un seuil. La somme atteint **98,47 %** sur 15 questions et **100 %** sur 54. Ces repères aident à lire les scores des modèles : les deux groupes se distinguent facilement dans cette enquête.
- L’application affiche l’exactitude de chacune des 54 questions prise seule. Elles sont 38 à atteindre au moins 90 %.
- Les 170 lignes et les 55 valeurs de chaque ligne ont été rapprochées du fichier UCI. Les noms des colonnes reprennent ceux de l’exercice.
- La liste de 15 questions reprend la sélection finale retrouvée dans l’historique, après plusieurs variantes. Elle reste identique dans l’évaluation et la démonstration.
- La nouvelle comparaison repose sur les mêmes découpages pour les deux questionnaires. On garde ensemble les réponses identiques sur les quinze questions communes.
- L’exactitude moyenne du SVM court est de **97,12 %**. La régression logistique courte atteint **97,65 %**. La différence ne suffit pas à départager définitivement les modèles.
- Les réponses sont associées à un statut déjà observé. La démonstration ne donne ni pourcentage de risque, ni conseil conjugal, ni interprétation causale des questions.
- Les anciens objets de modèles, l’historique de session et les fichiers temporaires ont laissé place à des scripts lisibles et à des résultats CSV. Cette version ne reproduit pas l’essai de réseau neuronal évoqué dans le journal initial.

## Vérification rapide

Choisis **54 questions**, puis **Exactitude équilibrée**. La somme des réponses obtient 100 % et le SVM environ 98,2 %. Ouvre ensuite le volet du profil fictif. Cette partie utilise toujours le SVM à 15 questions, indépendamment du tableau comparatif.

Pour refaire entièrement l’évaluation, lance dans la console R depuis la racine du dossier, après avoir arrêté l’application, les commandes suivantes.

~~~r
source("scripts/evaluate.R")
source("tests/check.R")
~~~
