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
dbListTables(con)
dbplyr_dist <- tbl(con, "district_scores")
print(dbplyr_dist)
#
#
#
dbplyr_dist |>
  count(year) |>
  collect() |>
  arrange(year)
#
#
#
dbplyr_dist |>
  summarise(mean_rla_score = mean(rla_score, na.rm = TRUE)) |>
  collect()
#
#
#
dbplyr_dist |>
  group_by(year) |>
  summarise(mean_rla_score = mean(rla_score, na.rm = TRUE)) |>
  arrange(year) |>
  show_query()
#
#
#
#
#
