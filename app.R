library(shiny)
source("R/display.R",local=TRUE)
source("R/models.R",local=TRUE)
source("R/chart.R",local=TRUE)
d <- read_survey()
s <- read.csv("results/summary.csv")
runs <- read.csv("results/runs.csv")
items <- read.csv("results/items.csv")
labels <- c(Logistic="Régression logistique",SVM="SVM radial",Forest="Forêt aléatoire",Majority="Repère · majorité",
            Single="Repère · une question",Sum="Repère · somme")
# All rows are used for the illustration only. The table comes from held-out predictions.
svm15 <- fit_svm(as.matrix(d[short]),d$Divorce)
topics <- c("Fin d’un conflit après des excuses","Remarques négatives","Propos offensants",
            "Humiliation","Perte de calme","Objectifs communs","Rêves partagés",
            "Vision du bonheur","Préférences du partenaire","Soins en cas de maladie",
            "Plat préféré","Vie intérieure","Inquiétudes","Sources de stress","Espoirs et souhaits")
ui <- layout_page("study","Apprentissage supervisé  /  Classification","DivorceGuessr",
  "Quinze réponses suffisent-elles à distinguer les deux groupes de l’enquête ? Compare les modèles sur les mêmes partitions.",
  tagList(eyebrow("Protocole"),
    radioButtons("size","Questionnaire",c("15 questions"=15,"54 questions"=54)),
    radioButtons("measure","Mesure",c("Exactitude"="accuracy","Exactitude équilibrée"="balanced_accuracy")),
    tags$hr(),h3("Validation croisée"),
    p("5 plis, répétés 10 fois. Les profils identiques pour les 15 questions communes restent ensemble pour chaque découpage."),
    h3("Deux classes"),p("86 personnes mariées et 84 personnes divorcées. La classe majoritaire sert de plancher."),
    h3("Points de comparaison"),p("La question unique et les seuils sont choisis sur les données d’entraînement de chaque pli.")),
  tagList(uiOutput("results"),
    sheet(h2("Chaque question, prise seule"),
      p(sprintf("%d questions sur 54 classent correctement au moins 90 %% des personnes à elles seules. Survole un point pour voir la question.",sum(items$accuracy>=.9))),
      HTML(item_chart(items))),
    note("Comment lire ces scores ?","Les trois modèles retrouvent bien le statut observé, avec 15 comme avec 54 questions. Les règles simples obtiennent aussi des scores élevés, car les deux groupes répondent très différemment dans cette enquête. Le choix des 15 questions a déjà mobilisé ces données. Seul un échantillon indépendant permettrait de vérifier la généralisation."),
    tags$details(tags$summary("Tester le SVM à 15 questions sur un profil fictif"),
      p("Modifie les valeurs codées de 0 à 4. Les intitulés résument les thèmes. Utilise uniquement des exemples inventés."),
      div(class="quiz",lapply(seq_along(short),function(i)
        selectInput(short[i],paste(short[i],"·",topics[i]),choices=0:4,selected=2,selectize=FALSE))),
      uiOutput("demo"))),
  "UCI Machine Learning Repository · Divorce Predictors · CC BY 4.0   /   Expérience pédagogique. Aucune estimation du risque individuel de divorce.")
server <- function(input,output,session) {
  output$results <- renderUI({
    size <- as.numeric(req(input$size))
    measure <- req(input$measure)
    z <- s[s$items==size,]
    reference <- z$model %in% c("Sum","Single","Majority")
    z <- z[order(reference,-z[[measure]]),]
    profiles <- nrow(unique(d[if(size==15) short else all_items]))
    title <- if (measure=="accuracy") "Exactitude" else "Exactitude équilibrée"
    explanation <- if (measure=="accuracy") "Part des observations correctement classées." else "Moyenne des taux de réussite des deux classes, avec le même poids pour chacune."
    tagList(summary_row(metric(nrow(d),"Observations"),metric(profiles,"Profils distincts"),
                        metric(pct(z[[measure]][1]),"Meilleur modèle")),
      sheet(h2(title),p(explanation," Chaque répétition couvre les 170 observations."),
        grid_table(c("Méthode","De 0 à 100 %","Min. – max.","Moyenne"),
          lapply(seq_len(nrow(z)),function(i) {
            v <- runs[runs$items==size & runs$model==z$model[i],measure]
            cell_row(unname(labels[z$model[i]]),
              div(class="bar",span(style=sprintf("width:%.3f%%",100*z[[measure]][i]))),
              paste(pct(min(v)),"–",pct(max(v))),pct(z[[measure]][i]))
          }))))
  })
  output$demo <- renderUI({
    values <- vapply(short,function(q) as.numeric(req(input[[q]])),numeric(1))
    row <- matrix(values,nrow=1,dimnames=list(NULL,short))
    label <- if (class_int(predict(svm15,row))==1) "divorcé" else "marié"
    note(paste0("Classe attribuée au profil fictif · « ",label," »"),
         "Cette démonstration utilise un modèle ajusté sur toutes les lignes. Le résultat décrit une classe de l’enquête et ne prédit aucune évolution future.")
  })
}
shinyApp(ui,server)
