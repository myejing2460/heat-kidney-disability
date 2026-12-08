# Purpose: district-specific temperature percentiles, lagged exposures and Table S2
# Input  : env_1524.csv (daily district-level temperature and PM2.5)
# Output : exposure.rds, TableS2_temperature_distribution.csv

library(dplyr)

data_dir   <- "path/to/data"
output_dir <- "path/to/output"

MAX_LAG <- 3

# (1) daily district-level data, June-September 2015-2024
env <- read.csv(file.path(data_dir, "env_1524.csv")) %>%
  group_by(SGG_B, YEAR, MONTH, DAY, date_num) %>%
  summarise(temperature_celsius = mean(temperature_celsius, na.rm = TRUE),
            PM2_5               = mean(PM2_5, na.rm = TRUE),
            .groups = "drop") %>%
  mutate(date_num = as.Date(date_num)) %>%
  filter(YEAR %in% 2015:2024, MONTH %in% 6:9)

# (2) district-specific temperature percentiles
env <- env %>%
  group_by(SGG_B) %>%
  mutate(tmean_perc = ecdf(temperature_celsius)(temperature_celsius) * 100) %>%
  ungroup()

# (3) lags within district and year
add_lags <- function(df, value_col, prefix, n_lag = MAX_LAG) {
  df <- df %>% arrange(SGG_B, date_num) %>% group_by(SGG_B, YEAR)
  for (k in 0:n_lag) {
    df <- df %>% mutate(!!paste0(prefix, "_lag", k) := dplyr::lag(.data[[value_col]], k))
  }
  ungroup(df)
}

temp <- env %>%
  select(SGG_B, date_num, YEAR, MONTH, DAY, temperature_celsius, tmean_perc) %>%
  add_lags("tmean_perc", "tmean_perc")

pm25 <- env %>%
  select(SGG_B, date_num, YEAR, PM2_5) %>%
  add_lags("PM2_5", "pm25") %>%
  select(-YEAR)

saveRDS(list(temp = temp, pm25 = pm25), file.path(output_dir, "exposure.rds"))

# (4) Table S2: temperature distribution by 3-year period
periods <- lapply(2015:2022, function(y) y:(y + 2))

table_s2 <- bind_rows(lapply(periods, function(p) {
  t <- env$temperature_celsius[env$YEAR %in% p]
  data.frame(period = paste(min(p), max(p), sep = "-"),
             p01    = quantile(t, 0.01, na.rm = TRUE),
             mean   = mean(t, na.rm = TRUE),
             p75    = quantile(t, 0.75, na.rm = TRUE),
             p90    = quantile(t, 0.90, na.rm = TRUE),
             p99    = quantile(t, 0.99, na.rm = TRUE))
}))

table_s2 <- bind_rows(table_s2,
                      data.frame(period = "SD", t(sapply(table_s2[, -1], sd))))
table_s2[, -1] <- round(table_s2[, -1], 2)
rownames(table_s2) <- NULL

write.csv(table_s2, file.path(output_dir, "TableS2_temperature_distribution.csv"),
          row.names = FALSE)
