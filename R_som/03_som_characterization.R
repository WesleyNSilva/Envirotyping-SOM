
# ==============================================================================
# SOM-BASED ENVIRONMENTAL CLUSTERING AND CHARACTERIZATION
# ==============================================================================

# Load the selected SOM model and environmental covariates
# Extract SOM codebook vectors and neuron assignments
# Identify environmental clusters from the trained SOM
# Evaluate alternative numbers of clusters
# Assign soybean trial environments to SOM-derived clusters
# Calculate environmental covariate summaries by cluster
# Identify covariates associated with environmental differentiation
# Characterize climatic, edaphic and bioclimatic patterns
# Assess spatial and temporal distribution of environmental clusters
# Interpret environmental similarities and differences
# Investigate potential environmental stratification patterns
# Export cluster assignments, characterization tables and summaries


# ============================================================
# CARACTERIZAÇÃO AGROCLIMÁTICA DOS GRUPOS DO SOM
# 105 ambientes | 29 covariáveis | 30 neurônios
# ============================================================

library(dplyr)
library(tidyr)
library(kohonen)





# pesos do primeiro neurônio
codes_all[1, ]

# covariável entre os 30 neurônios
codes_all[, "VPD_mean_all"]

plot(
  som_plot,
  type = "codes",
  codeRendering = "segments",
  shape = "straight",
  bgcol = cores_k2[k2]
)

######## k=2
data.frame(
  Neuronio = 1:30,
  Grupo_k2 = k2,
  VPD = codes_all[, "VPD_mean_all"]
) |>
  dplyr::arrange(Grupo_k2, VPD)


# k=4
data.frame(
  Neuronio = 1:30,
  Grupo_k4 = k4,
  VPD = codes_all[, "VPD_mean_all"]
) |>
  dplyr::arrange(Grupo_k2, VPD)


# Configuração de impressão
options(na.print = "NA")


# ============================================================
# 1. RECUPERAR O SOM SELECIONADO
# ============================================================

som_final_all <- fits_covamb_all[["6x5"]]

# Extrair os vetores protótipos dos neurônios
codes_all <- as.matrix(som_final_all$codes[[1]])

# Nomes originais das 29 covariáveis
variaveis <- colnames(codes_all)

# Conferir dimensões
stopifnot(
  nrow(codes_all) == 30,
  ncol(codes_all) == 29,
  !is.null(variaveis),
  !anyDuplicated(variaveis)
)

cat("\nDimensões dos protótipos:\n")
print(dim(codes_all))


# ============================================================
# 2. AGRUPAMENTO HIERÁRQUICO DOS NEURÔNIOS
# ============================================================

hc_all <- hclust(
  dist(codes_all),
  method = "ward.D2"
)

# Dois grupos principais
k2 <- cutree(hc_all, k = 2)

# Quatro subgrupos
k4 <- cutree(hc_all, k = 4)


# ============================================================
# 3. RECUPERAR E CLASSIFICAR OS 105 AMBIENTES
# ============================================================

# Dados utilizados no treinamento do SOM
dados_som <- as.data.frame(
  som_final_all$data[[1]]
)

# Verificar correspondência das covariáveis
stopifnot(
  all(variaveis %in% colnames(dados_som))
)

# Manter apenas as 29 covariáveis na ordem original
dados_som <- dados_som[
  , variaveis, drop = FALSE
]

# Conferir se as covariáveis são numéricas
stopifnot(
  all(vapply(dados_som, is.numeric, logical(1)))
)

# Identificar o neurônio vencedor de cada ambiente
bmu <- som_final_all$unit.classif

# Conferir correspondência entre ambientes e neurônios
stopifnot(
  nrow(dados_som) == 105,
  length(bmu) == 105,
  all(!is.na(bmu)),
  all(bmu >= 1),
  all(bmu <= nrow(codes_all))
)

# Associar os ambientes aos grupos
dados_som$Grupo_k2 <- factor(
  k2[bmu],
  levels = 1:2
)

dados_som$Grupo_k4 <- factor(
  k4[bmu],
  levels = 1:4
)


# ============================================================
# 4. DISTRIBUIÇÃO DOS NEURÔNIOS E AMBIENTES
# ============================================================

# Número de neurônios por grupo
neuronios_k2 <- table(
  factor(k2, levels = 1:2)
)

neuronios_k4 <- table(
  factor(k4, levels = 1:4)
)

# Número de ambientes por grupo
ambientes_k2 <- table(dados_som$Grupo_k2)
ambientes_k4 <- table(dados_som$Grupo_k4)

# Porcentagem de ambientes
percentuais_k2 <- round(
  prop.table(ambientes_k2) * 100,
  1
)

percentuais_k4 <- round(
  prop.table(ambientes_k4) * 100,
  1
)

# Tabela de distribuição para k = 2
distribuicao_k2 <- data.frame(
  Grupo = paste0("G", 1:2),
  Neuronios = as.integer(neuronios_k2),
  Ambientes = as.integer(ambientes_k2),
  Porcentagem = as.numeric(percentuais_k2)
)

# Tabela de distribuição para k = 4
distribuicao_k4 <- data.frame(
  Grupo = paste0("G", 1:4),
  Neuronios = as.integer(neuronios_k4),
  Ambientes = as.integer(ambientes_k4),
  Porcentagem = as.numeric(percentuais_k4)
)

# Relação hierárquica entre k = 2 e k = 4
relacao_k2_k4 <- table(
  dados_som$Grupo_k2,
  dados_som$Grupo_k4
)


# ============================================================
# 5. PERFIL AGROCLIMÁTICO - k = 2
# Médias padronizadas das 29 covariáveis
# ============================================================

perfil_k2 <- dados_som %>%
  group_by(Grupo_k2) %>%
  summarise(
    n_ambientes = n(),
    across(
      all_of(variaveis),
      ~ mean(.x, na.rm = TRUE)
    ),
    .groups = "drop"
  )


# ============================================================
# 6. PERFIL AGROCLIMÁTICO - k = 4
# Médias padronizadas das 29 covariáveis
# ============================================================

perfil_k4 <- dados_som %>%
  group_by(Grupo_k4) %>%
  summarise(
    n_ambientes = n(),
    across(
      all_of(variaveis),
      ~ mean(.x, na.rm = TRUE)
    ),
    .groups = "drop"
  )


# ============================================================
# 7. RANKING ABSOLUTO - k = 2
# Diferença absoluta entre Grupo 1 e Grupo 2
# ============================================================

ranking_k2 <- perfil_k2 %>%
  pivot_longer(
    cols = all_of(variaveis),
    names_to = "Covariavel",
    values_to = "Media"
  ) %>%
  select(
    Grupo_k2,
    Covariavel,
    Media
  ) %>%
  pivot_wider(
    names_from = Grupo_k2,
    values_from = Media,
    names_prefix = "Grupo_"
  ) %>%
  mutate(
    Diferenca = Grupo_1 - Grupo_2,
    Diferenca_absoluta = abs(Diferenca)
  ) %>%
  arrange(desc(Diferenca_absoluta)) %>%
  mutate(
    Posicao = row_number()
  ) %>%
  relocate(Posicao)


# ============================================================
# 8. RANKING ABSOLUTO - k = 4
# Diferença entre maior e menor média dos quatro grupos
# ============================================================

ranking_k4 <- perfil_k4 %>%
  pivot_longer(
    cols = all_of(variaveis),
    names_to = "Covariavel",
    values_to = "Media"
  ) %>%
  select(
    Grupo_k4,
    Covariavel,
    Media
  ) %>%
  pivot_wider(
    names_from = Grupo_k4,
    values_from = Media,
    names_prefix = "Grupo_"
  ) %>%
  mutate(
    Media_maxima = pmax(
      Grupo_1,
      Grupo_2,
      Grupo_3,
      Grupo_4
    ),
    Media_minima = pmin(
      Grupo_1,
      Grupo_2,
      Grupo_3,
      Grupo_4
    ),
    Diferenca_absoluta = Media_maxima - Media_minima
  )

# Identificar qual grupo possui a maior e a menor média
matriz_medias_k4 <- as.matrix(
  ranking_k4[, paste0("Grupo_", 1:4)]
)

ranking_k4$Grupo_maximo <- colnames(
  matriz_medias_k4
)[
  max.col(
    matriz_medias_k4,
    ties.method = "first"
  )
]

ranking_k4$Grupo_minimo <- colnames(
  matriz_medias_k4
)[
  max.col(
    -matriz_medias_k4,
    ties.method = "first"
  )
]

# Organizar as colunas e ordenar o ranking
ranking_k4 <- ranking_k4 %>%
  select(
    Covariavel,
    Grupo_1,
    Grupo_2,
    Grupo_3,
    Grupo_4,
    Grupo_maximo,
    Grupo_minimo,
    Diferenca_absoluta
  ) %>%
  arrange(desc(Diferenca_absoluta)) %>%
  mutate(
    Posicao = row_number()
  ) %>%
  relocate(Posicao)


# ============================================================
# 9. SELECIONAR AS 10 MAIORES DIFERENÇAS
# ============================================================

top10_k2 <- ranking_k2 %>%
  slice_head(n = 10)

top10_k4 <- ranking_k4 %>%
  slice_head(n = 10)


# ============================================================
# 10. VISUALIZAÇÃO DOS RESULTADOS
# ============================================================

cat("\n============================================\n")
cat("DISTRIBUIÇÃO DOS GRUPOS - k = 2\n")
cat("============================================\n")

print(
  distribuicao_k2,
  row.names = FALSE
)

cat("\n============================================\n")
cat("DISTRIBUIÇÃO DOS GRUPOS - k = 4\n")
cat("============================================\n")

print(
  distribuicao_k4,
  row.names = FALSE
)

cat("\n============================================\n")
cat("RELAÇÃO HIERÁRQUICA ENTRE k = 2 E k = 4\n")
cat("============================================\n")

print(relacao_k2_k4)


cat("\n============================================\n")
cat("PERFIL AGROCLIMÁTICO - k = 2\n")
cat("============================================\n")

print(
  as.data.frame(perfil_k2),
  row.names = FALSE,
  na.print = "NA"
)


cat("\n============================================\n")
cat("PERFIL AGROCLIMÁTICO - k = 4\n")
cat("============================================\n")

print(
  as.data.frame(perfil_k4),
  row.names = FALSE,
  na.print = "NA"
)


cat("\n============================================\n")
cat("RANKING ABSOLUTO - k = 2\n")
cat("============================================\n")

print(
  as.data.frame(ranking_k2),
  row.names = FALSE,
  na.print = "NA"
)


cat("\n============================================\n")
cat("RANKING ABSOLUTO - k = 4\n")
cat("============================================\n")

print(
  as.data.frame(ranking_k4),
  row.names = FALSE,
  na.print = "NA"
)


cat("\n============================================\n")
cat("TOP 10 COVARIÁVEIS - k = 2\n")
cat("============================================\n")

print(
  as.data.frame(top10_k2),
  row.names = FALSE,
  na.print = "NA"
)


cat("\n============================================\n")
cat("TOP 10 COVARIÁVEIS - k = 4\n")
cat("============================================\n")

print(
  as.data.frame(top10_k4),
  row.names = FALSE,
  na.print = "NA"
)


# ============================================================
# 11. CONFERÊNCIA FINAL
# ============================================================

stopifnot(
  nrow(perfil_k2) == 2,
  nrow(perfil_k4) == 4,
  nrow(ranking_k2) == 29,
  nrow(ranking_k4) == 29,
  sum(distribuicao_k2$Ambientes) == 105,
  sum(distribuicao_k4$Ambientes) == 105,
  sum(distribuicao_k2$Neuronios) == 30,
  sum(distribuicao_k4$Neuronios) == 30
)

cat("\nAnálise concluída: todas as verificações foram atendidas.\n")
