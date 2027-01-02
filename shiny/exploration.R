# IMPORTATION DES SOUS-MODULES ----

source("exploration/topography.R", local = TRUE)
source("exploration/soil.R", local = TRUE)
source("exploration/wilderness.R", local = TRUE)

# INTERFACE ----
exploration_intro_ui <- function() {
  
  div(
    
    p(
      "L'exploration des données permet de mieux comprendre
      la structure du jeu de données Covertype et les relations
      entre les variables environnementales et les différents
      types de couverts forestiers."
    ),
    
    fluidRow(
      
      column(
        width = 4,
        
        wellPanel(
          icon("chart-bar"),
          
          h3("Analyse descriptive"),
          
          p(
            "Étudier la distribution des variables
            topographiques, les types de sols et les
            zones sauvages selon les couverts forestiers."
          )
        )
      ),
      
      column(
        width = 4,
        
        wellPanel(
          icon("chart-area"),
          
          h3("ACP"),
          
          p(
            "Explorer les relations entre les variables,
            identifier les principaux axes de variation
            et réduire la dimension du jeu de données."
          )
        )
      ),
      
      column(
        width = 4,
        
        wellPanel(
          icon("chart-pie"),
          
          h3("AFD"),
          
          p(
            "Étudier la séparation des sept types de
            couverts forestiers à partir des variables
            environnementales."
          )
        )
      )
    )
  )
}

exploration_ui <- function() {
  
  div(
    
    h2("Exploration des données"),
    
    tabsetPanel(
      id = "explore_section",
      type = "tabs",
      
      tabPanel(
        "Présentation",
        exploration_intro_ui()
      ),
      
      tabPanel(
        "Analyse descriptive",
        
        tabsetPanel(
          id = "explore_category",
          type = "tabs",
          
          tabPanel("Topographie", topography_ui()),
          tabPanel("Types de sols", soil_ui()),
          tabPanel("Zones sauvages", wilderness_ui())
        )
      ),
      
      tabPanel(
        "ACP",
        h3("Analyse en composantes principales")
      ),
      
      tabPanel(
        "AFD",
        h3("Analyse factorielle discriminante")
      )
    )
  )
}
# SERVER ----

exploration_server <- function(input, output, covtype) {
  
  topography_server(input, output, covtype)
  soil_server(input, output, covtype)
  wilderness_server(input, output, covtype)
  
}