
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
