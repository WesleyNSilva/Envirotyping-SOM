
# ==============================================================================
# ENVIRONMENTAL COVARIATE COLLECTION AND PROCESSING
# ==============================================================================

# Load required R packages and environmental metadata
# Import experimental site coordinates and planting/harvest dates
# Retrieve daily agroclimatic data from NASA POWER
# Process soybean-specific agroclimatic variables using EnvRtype
# Retrieve soil properties from SoilGrids 2.0 (5-15 cm depth)
# Retrieve elevation and bioclimatic variables
# Define soybean developmental windows (vg, fp, sd, mt, all)
# Aggregate agroclimatic covariates across developmental windows
# Integrate climatic, edaphic, bioclimatic and elevation covariates
# Construct and export the environmental covariate matrix (W)

# ==============================================================================
# 1. LIBRARY LOADING & DEPENDENCY CHECK
# ==============================================================================
if (!require("readr")) install.packages("readr")
if (!require("dplyr")) install.packages("dplyr")
if (!require("EnvRtype")) devtools::install_github("gcostaneto/EnvRtype")

library(readr)
library(dplyr)
library(EnvRtype)
library(nasapower)
library(terra)
library(sf)
library(httr)
library(jsonlite)
library(curl)


data <- read.csv("covamb.csv", sep = ";")



# ==============================================================================
# 2. DATA LOADING & ENVIRONMENT AGGREGATION
# ==============================================================================
env_u <- data %>%
  mutate(
    PLANTING = as.Date(PLANTING),
    HARVEST  = as.Date(HARVEST)
  ) %>%
  filter(!is.na(PLANTING) & !is.na(HARVEST) & !is.na(LAT) & !is.na(LONG)) %>%
  filter(HARVEST > PLANTING) %>%
  group_by(ENV) %>%
  summarise(
    LAT      = first(LAT),
    LONG     = first(LONG),
    PLANTING = min(PLANTING),
    HARVEST  = max(HARVEST),
    .groups  = "drop"
  ) %>%
  mutate(
    lat = ifelse(abs(LAT) > 90 & abs(LONG) <= 90, LONG, LAT),
    lon = ifelse(abs(LAT) > 90 & abs(LONG) <= 90, LAT, LONG)
  ) %>%
  filter(lat >= -90 & lat <= 90 & lon >= -180 & lon <= 180)

# Verify processed environment table
print(head(env_u))

# ==============================================================================
# 3. ENVIRONMENTAL DATA DOWNLOAD & AGRO-CLIMATIC PROCESSING
# ==============================================================================
# Daily weather from NASA POWER and soybean agro-climatic processing
wth      <- get_weather(env.id = env_u$ENV, lat = env_u$lat, lon = env_u$lon, start.day = env_u$PLANTING, end.day = env_u$HARVEST)
wth_proc <- processWTH(env.data = wth, Tbase1 = 8, Tbase2 = 45, Topt1 = 30, Topt2 = 35)

# Soil properties, elevation, and bioclimatic layers
soil_vars <- c(
  "bdod",
  "clay",
  "silt",
  "sand",
  "cfvo",
  "nitrogen",
  "soc",
  "ocd",
  "phh2o"
)



soil <- get_soil(
  env.id = env_u$ENV,
  lat = env_u$lat,
  lon = env_u$lon,
  variables.names = c(
    "bdod", "clay", "silt", "sand", "cfvo",
    "nitrogen", "soc", "ocd", "phh2o"
  ),
  depths = "5-15cm"
)


elev <- get_elevation(env.id = env_u$ENV, lat = env_u$lat, lon = env_u$lon)
# ==============================================================================
# AUMENTAR TIMEOUT DE DOWNLOAD E OBTER BIOCLIMA
options(timeout = 3600)

# Tenta o download do bioclima novamente
bio <- get_bioclim(env.id = env_u$ENV, lat = env_u$lat, lon = env_u$lon, vars = 1:19)

# Pontos de corte em DAP e nomes dos estádios
dap_stages <- c(0, 42, 72, 108, 120)
soy_stages <- c("vg", "fp", "sd", "mt")

# 1. Matriz W por estádios fenológicos (vg: 0-42, fp: 42-72, sd: 72-108, mt: 108-120)
W_stages <- W_matrix(
  env.data     = wth_proc,
  by.interval  = TRUE,
  time.window  = dap_stages,
  names.window = soy_stages
)

# Remover intervalo adicional
W_stages <- W_stages[
  , !grepl("_Interval_120$", colnames(W_stages)),
  drop = FALSE
]

# Ciclo completo
W_all <- W_matrix(
  env.data    = wth_proc,
  by.interval = FALSE
)

colnames(W_all) <- paste0(colnames(W_all), "_all")

# Unificar as matrizes
W_clim <- cbind(
  W_stages,
  W_all[rownames(W_stages), , drop = FALSE]
)

# Verificar dimensões
dim(W_clim)
soil_df <- soil %>% tibble::column_to_rownames(var = if("env" %in% names(.)) "env" else "ENV")
elev_df <- elev %>% tibble::column_to_rownames(var = if("env" %in% names(.)) "env" else "ENV")
bio_df  <- bio  %>% tibble::column_to_rownames(var = if("env" %in% names(.)) "env" else "ENV")

# Garantir a mesma ordem de ambientes da matriz climática
envs <- rownames(W_clim)

# 5. Matriz W final unificada
W <- cbind(
  W_clim,
  soil_df[envs, , drop = FALSE],
  elev_df[envs, , drop = FALSE],
  bio_df[envs,  , drop = FALSE]
)

print(dim(W))
print(head(W[, 1:6]))


# Remover coordenadas geográficas
W <- W[, !toupper(colnames(W)) %in% c("LAT", "LON"),
       drop = FALSE]

# Conferir dimensões
dim(W)
