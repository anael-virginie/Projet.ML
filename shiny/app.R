library(shiny)
library(data.table)
library(ggplot2)
library(plotly)

# SET UP ----
# Scripts import
source("functions.R", local = TRUE)
source("ecologie.R", local = TRUE)
source("exploration.R", local = TRUE)
# Importation des données
covtype <- load_covtype("../data/covtype.data.gz")
# Documentation du dataset
info_lines <- readLines("../data/covtype.info",warn = FALSE)

# APP ----
# Interface utilisateur
ui <- fluidPage(
  
  tags$head(tags$link(rel = "stylesheet", href = "style.css")),
  
  titlePanel("Covertype — Analyse des couverts forestiers"),
  
  navlistPanel( # Panel lateral
    id = "menu",
    widths = c(3, 9),
    
    tabPanel(
      "Accueil",
      
      h2("Présentation du projet"),
      
      p("Anaël Lenquette et Paul Laporte — Master BEE MODE"),
      
      h3("Introduction"),
      
      p(
        "Cartographier la végétation sur de vastes espaces
    forestiers a longtemps exigé des campagnes de terrain
    complexes ou des images satellites coûteuses. Trouver
    des alternatives reposant sur des informations
    cartographiques déjà disponibles constituait donc
    un véritable enjeu."
      ),
      
      p(
        "Dans ce projet, nous exploitons un dataset créé
    en 1998 (Blackard, 1998) qui réunit des données
    topographiques et géologiques afin de prédire
    le type de couvert forestier (Cover_Type), autrement
    dit les espèces d'arbres dominantes."
      ),
      
      h3("Objectifs"),
      
      p(
        "L'objectif de ce travail est de concevoir des
    modèles d'apprentissage automatique capables
    d'estimer le Cover_Type à partir de ces seules
    données cartographiques, dans un contexte de
    classification multiclasse à sept catégories."
      ),
      
      p(
        "Nous comparons quatre algorithmes : LASSO,
    Ridge, Random Forest et XGBoost."
      )
    ),
    
    tabPanel("Écologie forestière", 
             ecologie_ui()),
    
    tabPanel(
      "Exploration des données",
      exploration_ui()
    ),
    
    tabPanel("Méthodologie", h2("Méthodologie")),
    
    tabPanel("Performances des modèles", h2("Comparaison des modèles")),
    
    tabPanel("Prédiction", h2("Prédiction du couvert forestier")),
    
    tabPanel("Sources", h2("Références"))
  )
)

# Serveur
server <- function(input, output, session) {
  
  topography_server(input, output, covtype)
  soil_server(input, output, covtype)
  wilderness_server(input, output, covtype)
  
}

# Lancement de l'application
shinyApp(ui = ui, server = server)