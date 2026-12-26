# Variables topographiques
topographic_vars <- c(
  "Elevation",
  "Aspect",
  "Slope",
  "Horizontal_Distance_To_Hydrology",
  "Vertical_Distance_To_Hydrology",
  "Horizontal_Distance_To_Roadways",
  "Hillshade_9am",
  "Hillshade_Noon",
  "Hillshade_3pm",
  "Horizontal_Distance_To_Fire_Points"
)

# Variables binaires
wilderness_vars <- paste0("Wilderness_Area_", 1:4)
soil_vars <- paste0("Soil_Type_", 1:40)

# Variable cible
cover_type <- "Cover_Type"

# Importation du dataset
load_covtype <- function(path) {
  
  covtype <- data.table::fread(
    path,
    header = FALSE,
    showProgress = FALSE
  )
  
  colnames(covtype) <- c(
    topographic_vars,
    wilderness_vars,
    soil_vars,
    cover_type
  )
  
  covtype[, Cover_Type := factor(Cover_Type)]
  
  return(covtype)
}