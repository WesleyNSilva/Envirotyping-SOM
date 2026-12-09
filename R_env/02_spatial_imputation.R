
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
