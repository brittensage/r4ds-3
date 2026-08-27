#
#
#
#
#
#
#
#
#
#| message: false
library(tidyverse)
library(DBI)
library(duckdb)
library(dbplyr)
#
#
#
#| message: false
con <- dbConnect(duckdb(), "data/seda_2025.duckdb")
dbplyr_dist <- tbl(con, "district_scores")
#
#
#
#| cache: true
#| cache.extra: !expr file.mtime("data/seda_2025.duckdb")
score_change <- dbplyr_dist |>
  filter(year %in% c(2015, 2023)) |>
  group_by(district_id) |>
  summarise(
    score_2015 = max(if_else(year == 2015, rla_score, NA_real_)),
    score_2023 = max(if_else(year == 2023, rla_score, NA_real_)),
    .groups = "drop"
  ) |>
  filter(!is.na(score_2015), !is.na(score_2023)) |>
  mutate(score_change = score_2023 - score_2015) |>
  select(district_id, score_change) |>
  collect()

state_change <- tbl(con, "state_scores") |>
  filter(year %in% c(2015, 2023)) |>
  group_by(stateabb) |>
  summarise(
    score_2015 = max(if_else(year == 2015, rla_score, NA_real_)),
    score_2023 = max(if_else(year == 2023, rla_score, NA_real_)),
    .groups = "drop"
  ) |>
  filter(!is.na(score_2015), !is.na(score_2023)) |>
  mutate(state_change = score_2023 - score_2015) |>
  select(stateabb, state_change) |>
  collect()
#
#
#
district_scores_2023 <- dbplyr_dist |>
  filter(year == 2023, !is.na(rla_score)) |>
  collect()

ggplot(district_scores_2023, aes(x = rla_score)) +
  geom_histogram(bins = 30, color = "white") +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(
    title = "Distribution of Reading Scores in 2023",
    subtitle = paste(nrow(district_scores_2023), "districts with non-missing scores"),
    x = "Reading score",
    y = "Number of districts",
    caption = "Source: SEDA 2025 district_scores table"
  )
#
#
#
#
#
