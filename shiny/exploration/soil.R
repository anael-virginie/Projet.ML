# INTERFACE ----

soil_ui <- function() {
  
  plotOutput(
    "soil_plot",
    height = "950px"
  )
  
}

# SERVER ----

soil_server <- function(input, output, covtype) {
  
  output$soil_plot <- renderPlot({
    
    covtype_simple <- copy(covtype)
    
    soil_cols <- grep(
      "^Soil_Type",
      names(covtype_simple),
      value = TRUE
    )
    
    covtype_simple[, Soil_Type := factor(
      max.col(.SD, ties.method = "first"),
      levels = seq_along(soil_cols),
      labels = paste("Sol", seq_along(soil_cols))
    ), .SDcols = soil_cols]
    
    ggplot(
      covtype_simple,
      aes(x = Soil_Type, fill = factor(Cover_Type))
    ) +
      geom_bar(position = "fill") +
      coord_flip() +
      scale_fill_manual(
        values = couleurs_cover,
        labels = setNames(cover_names, as.character(1:7))
      ) +
      labs(
        y = "Proportion",
        x = "Type de sol",
        fill = "Couvert forestier"
      ) +
      scale_y_continuous(
        labels = scales::label_percent()
      ) +
      theme_minimal() +
      theme(legend.position = "bottom")
    
  })
}