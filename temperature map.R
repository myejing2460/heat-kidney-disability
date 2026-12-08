pacman::p_load("data.table", "dplyr", "ggplot2", "Epi", "readxl", "tidyr", "sf", "writexl")

library(knitr)
library(kableExtra)
library(cowplot)
library(magick)

sgg_sf <- read_sf("/Users/yejin/Desktop/연구실 프로젝트/2024/서울시환경보건센터/01_rawdata/bnd_sigungu_00_2021_2021_2Q.shp") %>% st_transform(4326) 
temp <- read.csv("/Users/yejin/Desktop/연구실 프로젝트/2026/장애인신장질환연구/00.Data/env_1524.csv")
region_matching <- read_excel("/Users/yejin/Desktop/연구실 프로젝트/2026/장애인신장질환연구/00.Data/region_matching_260909.xlsx")


temp_matched <- left_join(temp, region_matching, by=c("sgg_b" = "sgg_b","year"="year"))


sgg_sf <- sgg_sf %>% filter(!SIGUNGU_CD %in% c(39010, 39020, 38340))
temp <- temp_matched %>% filter(!sgg_h %in% c(39010, 39020, 38340))

  
temp_1524<- temp[temp$year %in% c(2015:2024),]
temp_1524_0609 <- temp_1524[temp_1524$month %in% c('6','7','8','9'),]
temp_1524_0609$sgg_h <- as.character(temp_1524_0609$sgg_h)

temp_1524_0609_year <- temp_1524_0609 %>% select(c('year','sgg_h','temperature_celsius'))
temp_1524_0609_year_mean <- temp_1524_0609_year %>% group_by(year,sgg_h) %>% summarise(tmean = mean(temperature_celsius))

temp_1524_0609_all <- temp_1524_0609 %>% select(c('sgg_h','temperature_celsius'))
temp_1524_0609_all_mean <- temp_1524_0609_all %>% group_by(sgg_h) %>% summarise(tmean = mean(temperature_celsius))

temp_1524_0609_year_mean <- left_join(sgg_sf, temp_1524_0609_year_mean, by=c("SIGUNGU_CD" = "sgg_h"))
temp_1524_0609_all_mean <- left_join(sgg_sf, temp_1524_0609_all_mean, by=c("SIGUNGU_CD" = "sgg_h"))

# graph
png("/Users/yejin/Desktop/연구실 프로젝트/2026/장애인신장질환연구/temperature_distribution.png", 1200,800, family="Helvetica")

temp_1524_0609_all_mean %>% ggplot() +
  ggtitle('Spatial distribution of warm-season mean daily temperature') +
  geom_sf(aes(fill=tmean)) +  
  scale_fill_distiller(name = "Warm-season mean daily temperature (°C) ",palette = "YlOrRd",
                       direction = 1,limits = c(19, 26),breaks = seq(19, 26, 1),oob = scales::squish)+
  geom_sf(data=temp_1524_0609_all_mean, colour="black", fill=alpha("white",0.1), lwd=0.1) +
   guides(fill = guide_colorbar(title.position = "top",title.hjust = 0.5,title.vjust = 6)) +
  coord_sf(xlim = c(125, 130),   ylim = c(33, 39),    expand = FALSE) +
  scale_y_continuous(breaks = seq(33, 39, by = 1),labels = function(x) paste0(x, "°N")) +
  scale_x_continuous(breaks = seq(124, 132, by = 2),labels = function(x) paste0(x, "°E")) +
  theme_bw() +
  theme(plot.title = element_text(hjust=0.5, face='bold', size=13, family="Helvetica"),
        legend.title = element_text(size=12, family="Helvetica"),
        legend.text = element_text(size=10, family="Helvetica"),
        legend.position = c(1.25,0.5),
        axis.text = element_blank(),
        axis.ticks = element_blank(),
        axis.title.x = element_blank(),
        axis.title.y = element_blank(),
        plot.background = element_rect(fill=NA, color=NA),
        panel.background = element_rect(fill=NA, color=NA),
        panel.border = element_rect(colour="black", fill=NA),
        legend.key.height = unit(2.5, "cm"),
        panel.grid.major = element_blank())


dev.off()
