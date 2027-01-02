library(shiny)

ui_test <- fluidPage(
  h2("Test Shiny"),
  textOutput("texte"),
  plotOutput("graphique")
)

server_test <- function(input, output, session) {
  
  output$texte <- renderText({
    "Le serveur fonctionne"
  })
  
  output$graphique <- renderPlot({
    plot(1:10)
  })
}

runApp(
  shinyApp(ui_test, server_test),
  launch.browser = TRUE
)
