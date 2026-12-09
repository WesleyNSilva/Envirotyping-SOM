
# ==============================================================================
# SELF-ORGANIZING MAP (SOM) TRAINING AND VALIDATION
# ==============================================================================

# Load the quality-controlled environmental covariate matrix
# Define SOM grid dimensions, topology and training parameters
# Configure reproducible random seeds
# Train alternative SOM architectures
# Perform repeated SOM training to assess model stability
# Calculate quantization error (QE)
# Calculate topographic error (TE)
# Evaluate neuron occupancy and environmental distribution
# Compare model performance across SOM architectures
# Select the final SOM architecture using multiple quality metrics
# Save the selected SOM model and validation results

# =============================================================
# SOM - AGRUPAMENTO DE AMBIENTES COM BASE NAS VARIAVEIS AMBIENTAIS
# =============================================================

library(kohonen)
library(aweSOM)
library(ggplot2)
library(dplyr)
library(readr)
library(tibble)



#puxando dados
cov_amb <- read.csv("Omega.txt", sep = "\t")

cov_amb <- read.csv("Omega.txt", sep = "\t") %>%
  filter(env != "MRC2-22")

# Conferir
dim(cov_amb)  # 105 ambientes × 146 colunas

# Separar as variáveis de cada estádio
covamb_vg <- cov_amb %>%
  select(env, ends_with("_mean_vg")) %>%
  column_to_rownames("env") %>%
  as.matrix()

covamb_fp <- cov_amb %>%
  select(env, ends_with("_mean_fp")) %>%
  column_to_rownames("env") %>%
  as.matrix()

covamb_sd <- cov_amb %>%
  select(env, ends_with("_mean_sd")) %>%
  column_to_rownames("env") %>%
  as.matrix()

covamb_mt <- cov_amb %>%
  select(env, ends_with("_mean_mt")) %>%
  column_to_rownames("env") %>%
  as.matrix()

covamb_all <- cov_amb %>%
  select(env, ends_with("mean_all")) %>%
  column_to_rownames("env") %>%
  as.matrix()

# Converter para matriz
matriz_vg <- as.matrix(covamb_vg)
matriz_fp <- as.matrix(covamb_fp)
matriz_sd <- as.matrix(covamb_sd)
matriz_mt <- as.matrix(covamb_mt)
matriz_all <- as.matrix(covamb_all)


## =============================================================
# Grid
grids <- list(
  "3x1" = c(3,1),
  "3x2" = c(3,2),
  "3x3" = c(3,3),
  "3x4" = c(3,4),
  "3x5" = c(3,5),
  "3x6" = c(3,6),
  "3x7" = c(3,7),
  "3x8" = c(3,8),
  "3x9" = c(3,9),
  "3x10" = c(3,10),
  
  "4x1" = c(4,1),
  "4x2" = c(4,2),
  "4x3" = c(4,3),
  "4x4" = c(4,4),
  "4x5" = c(4,5),
  "4x6" = c(4,6),
  "4x7" = c(4,7),
  "4x8" = c(4,8),
  "4x9" = c(4,9),
  "4x10" = c(4,10),
  
  "5x1" = c(5,1),
  "5x2" = c(5,2),
  "5x3" = c(5,3),
  "5x4" = c(5,4),
  "5x5" = c(5,5),
  "5x6" = c(5,6),
  "5x7" = c(5,7),
  "5x8" = c(5,8),
  "5x9" = c(5,9),
  "5x10" = c(5,10),
  
  "6x1" = c(6,1),
  "6x2" = c(6,2),
  "6x3" = c(6,3),
  "6x4" = c(6,4),
  "6x5" = c(6,5),
  "6x6" = c(6,6),
  "6x7" = c(6,7),
  "6x8" = c(6,8),
  "6x9" = c(6,9),
  "6x10" = c(6,10),
  
  "7x1" = c(7,1),
  "7x2" = c(7,2),
  "7x3" = c(7,3),
  "7x4" = c(7,4),
  "7x5" = c(7,5),
  "7x6" = c(7,6),
  "7x7" = c(7,7),
  "7x8" = c(7,8),
  "7x9" = c(7,9),
  "7x10" = c(7,10),
  
  "8x1" = c(8,1),
  "8x2" = c(8,2),
  "8x3" = c(8,3),
  "8x4" = c(8,4),
  "8x5" = c(8,5),
  "8x6" = c(8,6),
  "8x7" = c(8,7),
  "8x8" = c(8,8),
  "8x9" = c(8,9),
  "8x10" = c(8,10),
  
  "9x1" = c(9,1),
  "9x2" = c(9,2),
  "9x3" = c(9,3),
  "9x4" = c(9,4),
  "9x5" = c(9,5),
  "9x6" = c(9,6),
  "9x7" = c(9,7),
  "9x8" = c(9,8),
  "9x9" = c(9,9),
  "9x10" = c(9,10),
  
  "10x1" = c(10,1),
  "10x2" = c(10,2),
  "10x3" = c(10,3),
  "10x4" = c(10,4),
  "10x5" = c(10,5),
  "10x6" = c(10,6),
  "10x7" = c(10,7),
  "10x8" = c(10,8),
  "10x9" = c(10,9),
  "10x10" = c(10,10)
)


## =============================================================
# SOM - Estádio vegetativo (VG)

set.seed(123)

fits_covamb_vg <- lapply(names(grids), function(name) {
  
  g <- grids[[name]]
  
  kohonen::som(
    X = matriz_vg,
    grid = kohonen::somgrid(
      xdim = g[1],
      ydim = g[2],
      topo = "hexagonal"
    ),
    rlen = 10000,
    alpha = c(0.05, 0.01),
    maxNA.fraction = 0.999,
    keep.data = TRUE
  )
})

names(fits_covamb_vg) <- names(grids)


# =============================================================
# SOM - Florescimento (FP)


set.seed(123)

fits_covamb_fp <- lapply(names(grids), function(name) {
  
  g <- grids[[name]]
  
  kohonen::som(
    X = matriz_fp,
    grid = kohonen::somgrid(
      xdim = g[1],
      ydim = g[2],
      topo = "hexagonal"
    ),
    rlen = 10000,
    alpha = c(0.05, 0.01),
    maxNA.fraction = 0.999,
    keep.data = TRUE
  )
})

names(fits_covamb_fp) <- names(grids)


# =============================================================
# SOM - SD


set.seed(123)

fits_covamb_sd <- lapply(names(grids), function(name) {
  
  g <- grids[[name]]
  
  kohonen::som(
    X = matriz_sd,
    grid = kohonen::somgrid(
      xdim = g[1],
      ydim = g[2],
      topo = "hexagonal"
    ),
    rlen = 10000,
    alpha = c(0.05, 0.01),
    maxNA.fraction = 0.999,
    keep.data = TRUE
  )
})

names(fits_covamb_sd) <- names(grids)


# =============================================================
# SOM - Maturação (MT)


set.seed(123)

fits_covamb_mt <- lapply(names(grids), function(name) {
  
  g <- grids[[name]]
  
  kohonen::som(
    X = matriz_mt,
    grid = kohonen::somgrid(
      xdim = g[1],
      ydim = g[2],
      topo = "hexagonal"
    ),
    rlen = 10000,
    alpha = c(0.05, 0.01),
    maxNA.fraction = 0.999,
    keep.data = TRUE
  )
})

names(fits_covamb_mt) <- names(grids)


# =============================================================
# SOM - Ciclo completo (ALL)


set.seed(123)

fits_covamb_all <- lapply(names(grids), function(name) {
  
  g <- grids[[name]]
  
  kohonen::som(
    X = matriz_all,
    grid = kohonen::somgrid(
      xdim = g[1],
      ydim = g[2],
      topo = "hexagonal"
    ),
    rlen = 10000,
    alpha = c(0.05, 0.01),
    maxNA.fraction = 0.999,
    keep.data = TRUE
  )
})

names(fits_covamb_all) <- names(grids)


# ------------------------------------------------------------
# Avaliação das grades SOM
# ------------------------------------------------------------

avaliar_grades <- function(fits, matriz) {
  
  resultados <- lapply(names(fits), function(name) {
    
    fit <- fits[[name]]
    
    qualidade <- somQuality(fit, matriz)
    
    d <- fit$distances
    d <- d[is.finite(d)]
    
    data.frame(
      grid = name,
      
      neurons = nrow(fit$codes[[1]]),
      
      occupied = length(unique(
        na.omit(fit$unit.classif)
      )),
      
      Quantization_error = qualidade$err.quant,
      
      Explained_variance = qualidade$err.varratio,
      
      Topographic_error = qualidade$err.topo,
      
      KaskiLagus_error = qualidade$err.kaski,
      
      mean_d = mean(d),
      
      q95 = unname(quantile(d, 0.95)),
      
      q99 = unname(quantile(d, 0.99)),
      
      max = max(d)
    )
  })
  
  do.call(rbind, resultados)
}


# ------------------------------------------------------------
# Avaliação individual de cada estádio
# ------------------------------------------------------------

som_covamb_vg_table <- avaliar_grades(
  fits_covamb_vg, matriz_vg
)

som_covamb_fp_table <- avaliar_grades(
  fits_covamb_fp, matriz_fp
)

som_covamb_sd_table <- avaliar_grades(
  fits_covamb_sd, matriz_sd
)

som_covamb_mt_table <- avaliar_grades(
  fits_covamb_mt, matriz_mt
)

som_covamb_all_table <- avaliar_grades(
  fits_covamb_all, matriz_all
)


# Visualizar os resultados
View(som_covamb_vg_table)
View(som_covamb_fp_table)
View(som_covamb_sd_table)
View(som_covamb_mt_table)
View(som_covamb_all_table)


# ------------------------------------------------------------
# Escolha das melhores grades
# ------------------------------------------------------------

som_final_vg <- fits_covamb_vg[["6x6"]]

som_final_fp <- fits_covamb_fp[["6x6"]]

som_final_sd <- fits_covamb_sd[["6x6"]]

som_final_mt <- fits_covamb_mt[["6x6"]]

som_final_all <- fits_covamb_all[["6x5"]]

