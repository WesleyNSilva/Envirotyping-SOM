# ============================================================
# 1. SOM TRAINING VISUALIZATION
# ============================================================

# Training convergence curves
# Prototype changes across training epochs
# Comparison of alternative SOM architectures



# ============================================================
# CONVERGÊNCIA DO SOM - TODAS AS GRADES
# Estádios fenológicos: VG, FP, SD e MT

library(dplyr)#
library(ggplot2)
library(viridis)

# ------------------------------------------------------------
# 1. Organizar os modelos de cada estádio


fits_estadios <- list(
  VG = fits_covamb_vg,
  FP = fits_covamb_fp,
  SD = fits_covamb_sd,
  MT = fits_covamb_mt,
  ALL = fits_covamb_all
)


# ------------------------------------------------------------
# 2. Extrair o histórico de treinamento das grades


historico_lista <- lapply(
  names(fits_estadios),
  function(estadio) {
    
    fits <- fits_estadios[[estadio]]
    
    do.call(
      rbind,
      lapply(names(fits), function(nome_grade) {
        
        modelo <- fits[[nome_grade]]
        
        data.frame(
          Estadio = estadio,
          Iteracao = seq_along(modelo$changes),
          Mudanca = as.vector(modelo$changes),
          Grade = nome_grade
        )
      })
    )
  }
)

historico_completo <- do.call(rbind, historico_lista)


# ------------------------------------------------------------
# 3. Suavizar as curvas


janela_suavizacao <- 10 

historico_suave <- historico_completo %>%
  mutate(
    Bloco = ceiling(Iteracao / janela_suavizacao)
  ) %>%
  group_by(Estadio, Grade, Bloco) %>%
  summarise(
    Iteracao = mean(Iteracao),
    Mudanca = mean(Mudanca),
    .groups = "drop"
  )


# ------------------------------------------------------------
# 4. Definir ordem das grades


historico_suave$Grade <- factor(
  historico_suave$Grade,
  levels = names(fits_covamb_mt)
)


# ------------------------------------------------------------
# 5. Função auxiliar para visualizar cada estádio


plotar_convergencia <- function(estadio) {
  
  ggplot(
    historico_suave %>%
      filter(Estadio == estadio),
    
    aes(
      x = Iteracao,
      y = Mudanca,
      color = Grade
    )
  ) +
    geom_line(
      linewidth = 0.7,
      alpha = 0.7
    ) +
    scale_color_viridis_d(option = "turbo") +
    labs(
      title = paste("Training progress -", estadio),
      x = "Interation",
      y = "Mean prototype change",
      color = "Grid Size"
    ) +
    theme_minimal(base_size = 12) +
    theme(
      legend.position = "right",
      panel.grid.minor = element_blank(),
      axis.title = element_text(face = "bold"),
      panel.border = element_rect(
        color = "black",
        fill = NA,
        linewidth = 0.8
      )
    )
}


# ------------------------------------------------------------
# 6. Gráficos individuais por estádio


taxa_treinamento_covamb_vg <- plotar_convergencia("VG")

taxa_treinamento_covamb_fp <- plotar_convergencia("FP")

taxa_treinamento_covamb_sd <- plotar_convergencia("SD")

taxa_treinamento_covamb_mt <- plotar_convergencia("MT")

taxa_treinamento_covamb_all <- plotar_convergencia("ALL")



# ------------------------------------------------------------
# 7. Visualizar os gráficos


taxa_treinamento_covamb_vg

taxa_treinamento_covamb_fp

taxa_treinamento_covamb_sd

taxa_treinamento_covamb_mt

taxa_treinamento_covamb_all









# ============================================================
# 2. SOM MAP VISUALIZATION
# ============================================================

# Hitmaps
# U-Matrix
# Component planes
# Circular plots
# Radar plots
# Color maps
# Cloud plots
# Environmental cluster visualization
# Figure export

