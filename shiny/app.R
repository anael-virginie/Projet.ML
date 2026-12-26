library(shiny)

# Interface utilisateur
ui <- fluidPage(
  
  tags$head(tags$link(rel = "stylesheet", href = "style.css")),
  
  titlePanel("Covertype — Analyse des couverts forestiers"),
  
  navlistPanel( # Panel lateral
    id = "menu",
    widths = c(3, 9),
    
    tabPanel("Accueil", h2("Présentation du projet")),
    
    tabPanel("Écologie forestière", h2("Types de couverts forestiers")),
    
    tabPanel("Exploration des données", h2("Exploration des données")),
    
    tabPanel("ACP", h2("Analyse en composantes principales")),
    
    tabPanel("AFD", h2("Analyse factorielle discriminante")),
    
    tabPanel("Méthodologie", h2("Méthodologie")),
    
    tabPanel("Performances des modèles", h2("Comparaison des modèles")),
    
    tabPanel("Prédiction", h2("Prédiction du couvert forestier")),
    
    tabPanel("Sources", h2("Références"))
  )
)

# Serveur
server <- function(input, output, session) {
  
}

# Lancement de l'application
shinyApp(ui = ui, server = server)