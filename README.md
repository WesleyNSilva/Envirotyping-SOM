# Envirotyping-SOM
An R-based computational pipeline for environmental covariate collection, processing, quality control, and characterization of soybean growing environments using Self-Organizing Maps (SOM).

## Overview

Environmental heterogeneity is an important driver of genotype-by-environment interaction (G×E) in soybean (Glycine max (L.) Merr.), influencing genotype performance, adaptation, and stability across growing conditions.

This repository provides a reproducible workflow for integrating agroclimatic, edaphic, bioclimatic, and elevation covariates to characterize environmental variability across soybean field trials.

The pipeline applies Self-Organizing Maps (SOM), an unsupervised machine learning approach, to identify patterns of environmental similarity, characterize environmental groups, and support the investigation of potential mega-environments within the target population of environments (TPE).

## Objectives

The main objectives of this repository are:

Retrieve environmental covariates from publicly available international databases.

Process daily agroclimatic data across predefined soybean developmental windows.

Integrate climatic, soil, bioclimatic, and elevation variables into an environmental covariate matrix.

Identify and address missing data, redundant covariates, and differences in variable scales.

Train and evaluate alternative SOM architectures.

Identify environmentally similar groups and characterize their environmental profiles.

Support environmental stratification and subsequent genotype-by-environment interaction analyses.

Environmental Data Sources

Environmental data

Source

R function

Daily agroclimatic variables

NASA POWER

EnvRtype::get_weather()

Soil properties

ISRIC SoilGrids 2.0

EnvRtype::get_soil()

Bioclimatic variables

WorldClim

EnvRtype::get_bioclim()

Elevation

Elevation dataset accessed through EnvRtype

EnvRtype::get_elevation()
