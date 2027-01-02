# LIBELLÉS DES VARIABLES ----

variable_labels <- c(
  Elevation = "Élévation",
  Aspect = "Orientation",
  Slope = "Pente",
  Horizontal_Distance_To_Hydrology = "Dist. hydro. horiz.",
  Vertical_Distance_To_Hydrology = "Dist. hydro. vert.",
  Horizontal_Distance_To_Roadways = "Dist. routes",
  Hillshade_9am = "Ombrage 9 h",
  Hillshade_Noon = "Ombrage midi",
  Hillshade_3pm = "Ombrage 15 h",
  Horizontal_Distance_To_Fire_Points = "Dist. points de feu"
)

# PALETTE DES COUVERTS FORESTIERS ----

couleurs_cover <- c(
  "1" = "#1B5E20",
  "2" = "#66A61E",
  "3" = "#D99A32",
  "4" = "#56B4E9",
  "5" = "#E6C229",
  "6" = "#A65628",
  "7" = "#8073AC"
)

# INTERFACE ----

topography_ui <- function() {
  
  div(
    
    h2("Exploration des données"),
    
    fluidRow(
      
      # COLONNE 1 : PARAMÈTRES ----
      column(
        width = 3,
        
        selectInput(
          "explore_variable",
          "Choisir la variable topographique",
          choices = setNames(
            topographic_vars,
            variable_labels[topographic_vars]
          )
        ),
        
        selectInput(
          "explore_plot_type",
          "Type de graphique",
          choices = c(
            "Histogramme" = "histogram",
            "Densité" = "density",
            "Boîte à moustaches" = "boxplot",
            "Violon" = "violin"
          )
        ),
        
        conditionalPanel(
          condition = "input.explore_plot_type == 'histogram'",
          
          sliderInput(
            "explore_bins",
            "Nombre d'intervalles",
            min = 5,
            max = 100,
            value = 30
          )
        ),
        
        selectInput(
          "explore_forest",
          "Couvertures forestières",
          choices = setNames(
            as.character(1:7),
            cover_names
          ),
          selected = c("1", "2"),
          multiple = TRUE
        )
      ),
      
      # COLONNE 2 : GRAPHIQUE ----
      column(
        width = 9,
        
        plotOutput(
          "explore_plot",
          height = "500px"
        )
      )
      
    )
  )
}
# SERVER ----

topography_server <- function(input, output, covtype) {
  
  filtered_data <- reactive({
    req(input$explore_forest)
    covtype[Cover_Type %in% input$explore_forest]
  })
  
  output$explore_plot <- renderPlot({
    
    data <- filtered_data()
    
    p <- switch(
      input$explore_plot_type,
      
      # HISTOGRAMME ----
      "histogram" = ggplot(
        data,
        aes(
          x = .data[[input$explore_variable]],
          fill = factor(Cover_Type)
        )
      ) +
        geom_histogram(
          bins = input$explore_bins,
          position = "identity",
          alpha = 0.5
        ),
      
      # DENSITÉ ----
      "density" = ggplot(
        data,
        aes(
          x = .data[[input$explore_variable]],
          fill = factor(Cover_Type)
        )
      ) +
        geom_density(alpha = 0.5),
      
      # BOXPLOT ----
      "boxplot" = ggplot(
        data,
        aes(
          x = factor(Cover_Type),
          y = .data[[input$explore_variable]],
          fill = factor(Cover_Type)
        )
      ) +
        geom_boxplot(),
      
      # VIOLON ----
      "violin" = ggplot(
        data,
        aes(
          x = factor(Cover_Type),
          y = .data[[input$explore_variable]],
          fill = factor(Cover_Type)
        )
      ) +
        geom_violin()
    )
    
    p +
      scale_fill_manual(
        values = couleurs_cover,
        labels = setNames(cover_names, as.character(1:7)),
        name = "Couvert forestier"
      ) +
      theme_minimal()
    
  })
}