pacman::p_load("data.table", "dplyr", "ggplot2", "Epi", "readxl", "tidyr", "sf", "writexl")

library(knitr)
library(kableExtra)
library(cowplot)
library(magick)

temp <- read.csv("/Users/yejin/Desktop/연구실 프로젝트/2026/장애인신장질환연구/00.Data/env_1524.csv")
region_matching <- read_excel("/Users/yejin/Desktop/연구실 프로젝트/2026/장애인신장질환연구/00.Data/region_matching_260909.xlsx")


temp_matched <- left_join(temp, region_matching, by=c("sgg_b" = "sgg_b","year"="year"))
temp <- temp_matched %>% filter(!sgg_h %in% c(39010, 39020, 38340))

temp_1524<- temp[temp$year %in% c(2015:2024),]
temp_1524_0609 <- temp_1524[temp_1524$month %in% c('6','7','8','9'),]
temp_1524_0609$sgg_h <- as.character(temp_1524_0609$sgg_h)

calc_stats <- function(x){
  tibble(
    t01   = as.numeric(quantile(x, probs = 0.01, na.rm = TRUE, type = 7)),
    temperature_celsius = mean(x, na.rm = TRUE),
    t75   = as.numeric(quantile(x, probs = 0.75, na.rm = TRUE, type = 7)),
    t90   = as.numeric(quantile(x, probs = 0.90, na.rm = TRUE, type = 7)),
    t99   = as.numeric(quantile(x, probs = 0.99, na.rm = TRUE, type = 7))
  )
}

temp_1517_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2015:2017),]
temp_1517_summer <- temp_1517_summer %>% select(c('temperature_celsius'))
calc_stats(temp_1517_summer$temperature_celsius)


temp_1618_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2016:2018),]
temp_1618_summer <- temp_1618_summer %>% select(c('temperature_celsius'))
calc_stats(temp_1618_summer$temperature_celsius)


temp_1719_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2017:2019),]
temp_1719_summer <- temp_1719_summer %>% select(c('temperature_celsius'))
calc_stats(temp_1719_summer$temperature_celsius)

temp_1820_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2018:2020),]
temp_1820_summer <- temp_1820_summer %>% select(c('temperature_celsius'))
calc_stats(temp_1820_summer$temperature_celsius)


temp_1921_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2019:2021),]
temp_1921_summer <- temp_1921_summer %>% select(c('temperature_celsius'))
calc_stats(temp_1921_summer$temperature_celsius)


temp_2022_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2020:2022),]
temp_2022_summer <- temp_2022_summer %>% select(c('temperature_celsius'))
calc_stats(temp_2022_summer$temperature_celsius)


temp_2123_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2021:2023),]
temp_2123_summer <- temp_2123_summer %>% select(c('temperature_celsius'))
calc_stats(temp_2123_summer$temperature_celsius)

temp_2224_summer <- temp_1524_0609[temp_1524_0609$year %in% c(2022:2024),]
temp_2224_summer <- temp_2224_summer %>% select(c('temperature_celsius'))
calc_stats(temp_2224_summer$temperature_celsius)


sd(c(30.0,
     31.2,
     31.3,
     31.2,
     30.0,
     29.9,
     30.1
     
),na.rm=TRUE
)

