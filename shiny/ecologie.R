# FILES NAMES AND VARIABLES ----
# Noms des couverts forestiers
cover_names <- c(
  "Épicéa / Sapin",
  "Pin tordu",
  "Pin ponderosa",
  "Peuplier / Saule",
  "Tremble",
  "Douglas",
  "Krummholz"
)

# Fichiers Wikimedia du rapport
cover_images <- c(
  "Subalpine_zone_on_the_Wilcox_Pass.jpg",
  "Lodgepole_pine_Yellowstone_1998_near_firehole.jpg",
  "Pinus_ponderosa_15932.JPG",
  "Peupleraie_%281%29.JPG",
  "Populus_grandidentata_kz01.jpg",
  "Pseudotsuga_menziesii_7971.JPG",
  "Silhouettes_of_wind_sculpted_Krumholz_trees.jpg"
)

# Descriptions des couverts forestiers
cover_descriptions <- c(
  "Peuplements subalpins associés aux hautes altitudes.",
  "Peuplements montagnards et subalpins, souvent pionniers après incendie.",
  "Forêts montagnardes relativement chaudes et sèches.",
  "Couverts associés aux milieux humides et aux cours d'eau.",
  "Peuplements pionniers à croissance rapide.",
  "Conifères préférant les sols profonds et bien drainés.",
  "Formation végétale adaptée aux conditions environnementales extrêmes."
)

# Interface de la galerie
ecologie_ui <- function() {
  
  div(
    
    h2("Types de couverts forestiers"),
    
    div(
      class = "cover-grid",
      
      lapply(1:7, function(i) {
        
        div(
          tags$button(
            type = "button",
            class = "cover-card",
            onclick = "this.classList.toggle('flipped')",
            
            tags$span(
              class = "cover-inner",
              
              # Recto
              tags$span(
                class = "cover-front",
                
                tags$img(
                  src = paste0(
                    "https://commons.wikimedia.org/wiki/Special:Redirect/file/",
                    cover_images[i]
                  ),
                  alt = cover_names[i]
                ),
                
                tags$span(cover_names[i])
              ),
              
              # Verso
              tags$span(
                class = "cover-back",
                
                tags$strong(cover_names[i]),
                
                tags$span(cover_descriptions[i])
              )
            )
          ),
          
          tags$a(
            "Crédits",
            href = paste0(
              "https://commons.wikimedia.org/wiki/File/",
              cover_images[i]
            ),
            target = "_blank"
          )
        )
      })
    )
  )
}

# APP ----
ecologie_server <- function(input, output) {
  
  selected_cover <- reactiveVal(NULL)
  
  # Sélection du couvert
  lapply(1:7, function(i) {
    
    observeEvent(input[[paste0("cover_", i)]], {
      
      selected_cover(i)
      
    })
  })
  
  # Affichage de la fiche sélectionnée
  output$cover_details <- renderUI({
    
    req(selected_cover())
    
    i <- selected_cover()
    
    tagList(
      
      h2(cover_names[i]),
      
      tags$a(
        "Source et crédits de la photographie",
        href = paste0(
          "https://commons.wikimedia.org/wiki/File:",
          cover_images[i]
        ),
        target = "_blank"
      )
      
    )
  })
}