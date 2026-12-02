# ==============================================================================
# Data-Import-Preparation.R
# ==============================================================================

# --- Chargement des packages ---
suppressPackageStartupMessages({
  # Modèles
  library(glmnet)
  library(ranger)
  library(rpart)
  library(yardstick)
  library(tidymodels)
  library(xgboost)
  
  # Parallélisation
  library(doParallel)
  
  # Manipulation / exploration
  library(data.table)
  library(psych)
  library(FactoMineR)
  library(factoextra)
  library(vcd)
  library(R.utils)
  library(scales)
  library(ggplot2)
  library(dplyr)   # chargé en dernier pour que select(), filter()... pointent vers dplyr
})

# TRUE : réutiliser les fichiers .rds existants sans contrôle de hash,
# de paramètres ou de nombre de cœurs, même après un changement de PC.
# FALSE : conserver toutes les vérifications originales.
ignore.rds.check.force <- TRUE

# Fonction utilitaire générique (cache disque) - conservée pour d'autres modèles.
# Pour le LASSO / Ridge / RF, on utilise fit_*_cached() (plus bas), qui vérifie
# que les données n'ont pas changé avant de recharger un .rds.
compute_or_load <- function(object_name,
                            path = NULL,
                            compute,
                            envir = .GlobalEnv,
                            notify_label = NULL,
                            force = FALSE) {
  is_keras_path <- !is.null(path) && grepl("\\.keras$", path, ignore.case = TRUE)
  
  notify <- function(msg) {
    if (!is.null(notify_label) && exists("notify_telegram", mode = "function")) {
      try(notify_telegram(msg), silent = TRUE)
    }
    invisible(NULL)
  }
  
  if (!force && exists(object_name, envir = envir, inherits = FALSE)) {
    return(get(object_name, envir = envir, inherits = FALSE))
  }
  
  if (!force && !is.null(path) && file.exists(path)) {
    result <- if (is_keras_path) keras3::load_model(path) else readRDS(path)
    assign(object_name, result, envir = envir)
    return(result)
  }
  
  notify(paste0("Started: ", notify_label))
  
  t0 <- Sys.time()
  result <- compute()
  elapsed <- difftime(Sys.time(), t0, units = "secs")
  attr(result, "elapsed") <- elapsed
  
  if (!is.null(path)) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    if (is_keras_path) keras3::save_model(result, path) else saveRDS(result, file = path)
  }
  
  assign(object_name, result, envir = envir)
  notify(paste0("Completed: ", notify_label))
  
  result
}

# --- Configuration graphique globale ---
couleurs_cover <- c("1" = "#1B5E20", "2" = "#66A61E", "3" = "#D99A32",
                    "4" = "#56B4E9", "5" = "#E6C229", "6" = "#A65628", "7" = "#8073AC")
couleurs_modeles <- c("LASSO" = "#0072B2", "Ridge" = "#E69F00",
                      "Random Forest" = "#009E73", "XGBoost" = "#CC79A7")
couleurs_metriques <- c("Rappel" = "#0072B2", "Précision" = "#D55E00", "F1-score" = "#009E73")
couleur_neutre <- "#64748B"
couleur_matrice <- "#08519C"
couleur_hasard <- "#B22222"
couleurs_contribution <- c("#00AFBB", "#E7B800", "#FC4E07")
taille_base <- 14
taille_titre <- 18
taille_sous_titre <- 14
taille_titre_axes <- 15
taille_axes <- 13
taille_legende <- 13
taille_facettes <- 15
taille_caption <- 11
taille_annotations <- 4.5
taille_cellules <- 3.2
taille_axes_denses <- 10
theme_rapport <- theme_minimal(base_size = taille_base) +
  theme(plot.title = element_text(size = taille_titre, face = "bold"),
        plot.subtitle = element_text(size = taille_sous_titre),
        axis.title = element_text(size = taille_titre_axes),
        axis.text = element_text(size = taille_axes, colour = "black"),
        legend.title = element_text(size = taille_legende, face = "bold"),
        legend.text = element_text(size = taille_legende),
        strip.text = element_text(size = taille_facettes, face = "bold"),
        plot.caption = element_text(size = taille_caption),
        legend.position = "bottom", panel.grid.minor = element_blank())
theme_set(theme_rapport)

# --- Documentation du jeu de données ---
info_lines <- readLines("data/covtype.info", warn = FALSE)

# --- Importation et nomenclature des variables ---
covtype <- fread("data/covtype.data.gz", header = FALSE, showProgress = FALSE)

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

wilderness_vars <- paste0("Wilderness_Area_", 1:4)

soil_vars <- paste0("Soil_Type_", 1:40)

cover_type <- "Cover_Type"

colnames(covtype) <- c(
  topographic_vars,
  wilderness_vars,
  soil_vars,
  cover_type
)

# Variable cible = variable qualitative à 7 classes
covtype[, Cover_Type := factor(Cover_Type)]

# ---------- Dictionnaires de libellés pour les graphiques ----------
# Les valeurs et les noms internes restent inchangés pour la modélisation.
# Les étiquettes ne servent qu'à l'affichage.
cover_names <- c(
  "1" = "Épicéa/Sapin",
  "2" = "Pin tordu",
  "3" = "Pin ponderosa",
  "4" = "Peuplier/Saule",
  "5" = "Tremble",
  "6" = "Douglas",
  "7" = "Arbres rabougris (Krummholz)"
)
cover_labels <- setNames(
  paste0(names(cover_names), "-", cover_names), names(cover_names)
)
# Version compacte destinée aux facettes petites (p. ex. sept ROC par modèle).
cover_labels_courts <- c(
  "1" = "1-Épicéa/Sapin", "2" = "2-Pin tordu",
  "3" = "3-Pin ponderosa", "4" = "4-Peuplier/Saule",
  "5" = "5-Tremble", "6" = "6-Douglas",
  "7" = "7-Rabougris"
)

variable_labels <- c(
  Elevation = "Élévation", Aspect = "Orientation", Slope = "Pente",
  Horizontal_Distance_To_Hydrology = "Dist. hydro. horiz.",
  Vertical_Distance_To_Hydrology = "Dist. hydro. vert.",
  Horizontal_Distance_To_Roadways = "Dist. routes",
  Hillshade_9am = "Ombrage 9 h", Hillshade_Noon = "Ombrage midi",
  Hillshade_3pm = "Ombrage 15 h",
  Horizontal_Distance_To_Fire_Points = "Dist. points de feu"
)
variable_labels <- c(
  variable_labels,
  setNames(paste0("Zone ", 1:4), paste0("Wilderness_Area_", 1:4)),
  setNames(paste0("Sol ", 1:40), paste0("Soil_Type_", 1:40))
)
# Les vecteurs nommés sont utilisables dans ggplot2 avec labels = ...
# et pour les facettes avec labeller = ggplot2::as_labeller(...).