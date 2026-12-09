# Envirotyping-SOM

An R-based computational pipeline for environmental covariate collection, processing, quality control, and characterization of soybean growing environments using Self-Organizing Maps (SOM).

## Overview

Environmental heterogeneity is an important driver of genotype-by-environment interaction (G×E) in soybean (*Glycine max* (L.) Merr.), influencing genotype performance, adaptation, and stability across growing conditions.

This repository provides a reproducible workflow for integrating agroclimatic, edaphic, bioclimatic, and elevation covariates to characterize environmental variability across soybean field trials.

The pipeline applies Self-Organizing Maps (SOM), an unsupervised machine learning approach, to identify patterns of environmental similarity, characterize environmental groups, and support the investigation of potential mega-environments within the target population of environments (TPE).

## Objectives

The main objectives of this repository are:

1. Retrieve environmental covariates from publicly available international databases.
2. Process daily agroclimatic data across predefined soybean developmental windows.
3. Integrate climatic, soil, bioclimatic, and elevation variables into an environmental covariate matrix.
4. Identify and address missing data, redundant covariates, and differences in variable scales.
5. Train and evaluate alternative SOM architectures.
6. Identify environmentally similar groups and characterize their environmental profiles.
7. Support environmental stratification and subsequent genotype-by-environment interaction analyses.

## Repository Structure

```text
Envirotyping-SOM/
│
├── README.md
├── LICENSE
├── renv.lock
│
├── data/
│   ├── raw/
│   ├── processed/
│   └── metadata/
│
├── R_env/
│   ├── 01_environmental_covariates.R
│   ├── 02_spatial_imputation.R
│   ├── 03_quality_control.R
│  
│   
│
├── R_som/
│   ├── 01_som_training.R
│   ├── 02_som_plots.R
│   ├── 03_som_characterization.R
│
│
│
│
├── figures/
│
└── reports/
```

