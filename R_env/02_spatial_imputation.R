
# ==============================================================================
# SPATIAL IMPUTATION OF MISSING SOIL COVARIATES
# ==============================================================================

# Load the environmental covariate matrix (W)
# Identify environments with missing soil properties
# Identify unique geographic locations with missing data
# Query nearby valid SoilGrids pixels
# Evaluate spatial distances between original and candidate locations
# Retrieve soil properties from the nearest suitable pixels
# Assess the consistency and plausibility of recovered soil values
# Impute missing edaphic covariates
# Preserve original environmental coordinates and observed values
# Document imputed values and their geographic sources
# Export the updated environmental covariate matrix

# ==============================================================================
# 02. SPATIAL IMPUTATION OF MISSING SOIL COVARIATES
# ==============================================================================

library(dplyr)
library(httr)
library(jsonlite)

# Load environmental covariate matrix
W <- readRDS("results/W_original.rds")

# Identify soil covariates
soil_vars <- c(
  "bdod", "clay", "silt", "sand", "cfvo",
  "nitrogen", "soc", "ocd", "phh2o"
)

soil_cols <- paste0(soil_vars, "|5_15cm")

# Identify environments with missing soil data
ambientes_NA <- rownames(W)[
  rowSums(is.na(W[, soil_cols, drop = FALSE])) > 0
]

print(ambientes_NA)
