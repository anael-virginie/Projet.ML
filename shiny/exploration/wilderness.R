# UI
wilderness_ui <- function() {
  
  div(
    
    fluidRow(
      column(6, plotOutput("wilderness_plot_1")),
      column(6, plotOutput("wilderness_plot_2"))
    ),
    
    fluidRow(
      column(6, plotOutput("wilderness_plot_3")),
      column(6, plotOutput("wilderness_plot_4"))
    )
    
  )
}

# SERVER
wilderness_server <- function(input, output, covtype) {
  
  output$wilderness_plot_1 <- renderPlot({
    vcd::mosaic(
      ~ Cover_Type + Wilderness_Area_1,
      data = covtype
    )
  })
  
  output$wilderness_plot_2 <- renderPlot({
    vcd::mosaic(
      ~ Cover_Type + Wilderness_Area_2,
      data = covtype
    )
  })
  
  output$wilderness_plot_3 <- renderPlot({
    vcd::mosaic(
      ~ Cover_Type + Wilderness_Area_3,
      data = covtype
    )
  })
  
  output$wilderness_plot_4 <- renderPlot({
    vcd::mosaic(
      ~ Cover_Type + Wilderness_Area_4,
      data = covtype
    )
  })
}