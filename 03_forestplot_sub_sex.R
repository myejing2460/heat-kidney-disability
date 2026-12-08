library(dplyr)

library(forestploter)

library(grid)


df_total <- tribble(
  
  ~Disease, ~Disability, ~Status, ~Sex, ~OR, ~LCL, ~UCL,~pvalue,~pvalue2,
	  
  "Acute kidney injury","Physical disability", "PWD", "Male", 1.617,1.228,2.128,'       0.82','            0.88',
  "                   ","                       ", "PWOD", "    ",1.548,1.187,2.019,'   ','            0.62',
  "                   ","                       ", "PWD", "Female",1.669,1.252,2.226,'       0.40','   ',
  "                   ","                       ", "PWOD", "    ",1.404,1.054,1.871,'   ','   ',
  
  
  "                   ","Brain lesion disorder", "PWD", "Male",  2.118,1.412,3.177,'       0.12','            0.04',
  "                   ","                                ", "PWOD", "    ",1.332,0.880,2.016,'   ','            0.89',
  "                   ","                                ", "PWD", "Female", 1.062,0.629,1.793,'       0.47','   ',
  "                   ","                                ", "PWOD", "    ",1.399,0.828,2.363,'   ','   ',
  
  
  "                   ","Vision or hearing loss disabilities", "PWD", "Male",  1.696,1.238,2.325,'       0.29','            0.14',
  "                   ","                                ", "PWOD", "    ",1.332,0.975,1.820,'   ','            0.46',
  "                   ","                                ", "PWD", "Female", 1.178,0.810,1.714,'       0.25','   ',
  "                   ","                                ", "PWOD", "    ",1.605,1.101,2.338,'   ','   ',
  
  
  "                   ","Intellectual disability", "PWD", "Male", 2.912,1.253,6.768,'       0.65','            0.08',
  "                   ","                        ", "PWOD", "    ",  2.185,0.882,5.414,'   ','            0.60',
  "                   ","                        ", "PWD", "Female", 0.752,0.213,2.646,'       0.56','   ',
  "                   ","                        ", "PWOD", "    ", 1.360,0.296,6.253,'   ','   ',
  
  
  "                   ","Mental disability", "PWD", "Male", 0.846,0.323,2.214,'       0.17','            0.13',
  "                   ","                 ", "PWOD", "    ", 2.126,0.849,5.323,'   ','            0.57',
  "                   ","                 ", "PWD", "Female", 2.710,0.866,8.480,'       0.42','   ',
  "                   ","                 ", "PWOD", "    ",  1.414,0.484,4.130,'   ','   ',
  
  
  "Urolithiasis","Physical disability", "PWD", "Male", 1.252,1.065,1.472,'       0.47','            0.94',
  "                   ","                   ", "PWOD", "    ", 1.152,0.979,1.354,'   ','            0.70',
  "                   ","                   ", "PWD", "Female", 1.237,0.942,1.623,	'       0.96','   ',
  "                   ","                   ", "PWOD", "    ",1.225,0.940,1.595,'   ','   ',
  
  "                   ","Brain lesion disorder", "PWD", "Male",0.716,0.451,1.137,	'       0.20','            0.43',
  "                   ","                       ", "PWOD", "    ", 1.100,0.696,1.736,'   ','            0.77',
  "                   ","                       ", "PWD", "Female",0.973,0.533,1.777,	'       0.59','   ',
  "                   ","                       ", "PWOD", "    ", 1.224,0.696,2.153,'   ','   ',
  
  "                   ","Vision or hearing loss disabilities", "PWD", "Male",1.222,0.931,1.603,	'       0.41','            0.65',
  "                   ","                                ", "PWOD", "    ", 1.042,0.795,1.365,'   ','            0.26',
  "                   ","                                ", "PWD", "Female", 1.086,0.703,1.676,	'       0.29','   ',
  "                   ","                                ", "PWOD", "    ", 0.780,0.510,1.193,'   ','   ',
  
  "                   ","Intellectual disability", "PWD", "Male", 0.601,0.282,1.280,	'       0.10','            0.82',
  "                   ","                        ", "PWOD", "    ", 1.454,0.707,2.988,'   ','            0.73',
  "                   ","                        ", "PWD", "Female", 0.708,0.218,2.298,	'       0.26','   ',
  "                   ","                        ", "PWOD", "    ",1.862,0.557,6.218,'   ','   ',
  
  "                   ","Mental disability", "PWD", "Male",4.197,0.986,17.858,	'       0.41','            0.42',
  "                   ","                 ", "PWOD", "    ", 1.739,0.377,8.015,'   ','            0.37',
  "                   ","                 ", "PWD", "Female", 1.733,0.363,8.282,	'       0.38','   ',
  "                   ","                 ", "PWOD", "    ", 0.614,0.112,3.363,'   ','   ',
  
	 
  "Urinary tract infection","Physical disability", "PWD", "Male", 1.146,0.958,1.372,'       0.61','            0.65',
  "                   ","                   ", "PWOD", "    ", 1.073,0.896,1.286,'   ','            0.76',
  "                   ","                   ", "PWD", "Female", 1.092,0.976,1.220,'       0.84','   ',
  "                   ","                   ", "PWOD", "    ",1.109,0.992,1.241,'   ','   ',
  
  "                   ","Brain lesion disorder", "PWD", "Male",0.921,0.740,1.147,'       0.46','            0.37',
  "                   ","                       ", "PWOD", "    ", 1.033,0.833,1.281,'   ','            0.69',
  "                   ","                       ", "PWD", "Female", 1.051,0.872,1.266,	'       0.76','   ',
  "                   ","                       ", "PWOD", "    ", 1.095,0.911,1.317,'   ','   ',
  
  "                   ","Vision or hearing loss disabilities", "PWD", "Male", 1.261,0.989,1.609,	'       0.57','            0.61',
  "                   ","                                ", "PWOD", "    ", 1.139,0.886,1.465,'   ','            0.27',
  "                   ","                                ", "PWD", "Female", 1.168,0.990,1.378,	'       0.10','   ',
  "                   ","                                ", "PWOD", "    ", 0.962,0.815,1.134, '   ','   ',
  
  "                   ","Intellectual disability", "PWD", "Male", 1.201, 0.640, 2.253,	'       0.99','            0.86',
  "                   ","                        ", "PWOD", "    ", 1.201, 0.666, 2.168,'   ','            0.69',
  "                   ","                        ", "PWD", "Female", 1.119, 0.706,1.773,	'       0.82','   ',
  "                   ","                        ", "PWOD", "    ",1.036, 0.658, 1.630,'   ','   ',
  
  "                   ","Mental disability", "PWD", "Male",2.532, 1.126, 5.693, '       0.14','            0.57',
  "                   ","                 ", "PWOD", "    ",1.073,0.486,2.368,'   ','            0.87',
  "                   ","                 ", "PWD", "Female",1.000,0.623,1.605,'       0.99','   ',
  "                   ","                 ", "PWOD", "    ", 0.995,0.630,1.571,'   ','   ')

df_total <- df_total %>%
  
  mutate(
    "Odds Ratio" = sprintf("%.2f (%.2f–%.2f)", OR, LCL, UCL),
    ` ` = paste(rep("  ", 3), collapse = " "),
    `  ` = paste(rep("  ", 18), collapse = " "),
    `   ` = paste(rep("  ", 3), collapse = " "),
    `    ` = paste(rep("  ", 3), collapse = " "),
    `     ` = paste(rep("  ", 3), collapse = " "),
    `       ` = paste(rep("  ", 3), collapse = " ")) %>%
  select(Disease,Disability, `    `, Status, Sex, `     `,`  `, ` `,"Odds Ratio", `       `,OR, LCL, UCL,pvalue,`   `,pvalue2)


df_total <- df_total %>%add_row(.before = 3)

df_total <- df_total %>%add_row(.before = 6)
df_total <- df_total %>%add_row(.before = 6)

df_total <- df_total %>%add_row(.before = 10)

df_total <- df_total %>%add_row(.before = 13)
df_total <- df_total %>%add_row(.before = 13)

df_total <- df_total %>%add_row(.before = 17)

df_total <- df_total %>%add_row(.before = 20)
df_total <- df_total %>%add_row(.before = 20)

df_total <- df_total %>%add_row(.before = 24)

df_total <- df_total %>%add_row(.before = 27)
df_total <- df_total %>%add_row(.before = 27)

df_total <- df_total %>%add_row(.before = 31)

df_total <- df_total %>%add_row(.before = 34)
df_total <- df_total %>%add_row(.before = 34)
df_total <- df_total %>%add_row(.before = 34)
df_total <- df_total %>%add_row(.before = 34)

df_total <- df_total %>%add_row(.before = 40)

df_total <- df_total %>%add_row(.before = 43)
df_total <- df_total %>%add_row(.before = 43)

df_total <- df_total %>%add_row(.before = 47)

df_total <- df_total %>%add_row(.before = 50)
df_total <- df_total %>%add_row(.before = 50)

df_total <- df_total %>%add_row(.before = 54)

df_total <- df_total %>%add_row(.before = 57)
df_total <- df_total %>%add_row(.before = 57)

df_total <- df_total %>%add_row(.before = 61)

df_total <- df_total %>%add_row(.before = 64)
df_total <- df_total %>%add_row(.before = 64)

df_total <- df_total %>%add_row(.before = 68)

df_total <- df_total %>%add_row(.before = 71)
df_total <- df_total %>%add_row(.before = 71)
df_total <- df_total %>%add_row(.before = 71)
df_total <- df_total %>%add_row(.before = 71)

df_total <- df_total %>%add_row(.before = 77)

df_total <- df_total %>%add_row(.before = 80)
df_total <- df_total %>%add_row(.before = 80)

df_total <- df_total %>%add_row(.before = 84)

df_total <- df_total %>%add_row(.before = 87)
df_total <- df_total %>%add_row(.before = 87)

df_total <- df_total %>%add_row(.before = 91)

df_total <- df_total %>%add_row(.before = 94)
df_total <- df_total %>%add_row(.before = 94)

df_total <- df_total %>%add_row(.before = 98)

df_total <- df_total %>%add_row(.before = 101)
df_total <- df_total %>%add_row(.before = 101)

df_total <- df_total %>%add_row(.before = 105)

df_total <- df_total %>%
  mutate(across(where(is.character),
                ~ ifelse(is.na(.), "", .)))

df_total <- df_total %>%
  mutate(ci_color = case_when(Status == "PWD" ~ "#9B5DE0",
                              Status == "PWOD" ~ "grey90",
                              Status == "" ~ "white"))

df_total <- df_total %>%add_row(.before = 1)
df_total <- df_total %>%
  mutate(across(where(is.character),
                ~ ifelse(is.na(.), "", .)))

df_total <- df_total %>% rename('P_disability' = 'pvalue')
df_total <- df_total %>% rename('P_sex among PWD' = 'pvalue2')

tm <- forest_theme(
  base_size = 11,
  core = list(bg_params = list(fill = c("white"))),
  ci_pch = 22,          # 사각형 마커
  ci_alpha = 1,
  ci_lty = 1,
  ci_lwd = 0.8,
  refline_lty = 2,
  refline_col = "grey60",
  xlab_gp      = gpar(fontfamily = "Pretendard", fontsize = 16, fontface = "bold"),
  colnames_gp  = gpar(fontfamily = "Pretendard", fontsize = 16, fontface = "bold"),
  axis_gp      = gpar(fontfamily = "Pretendard", fontsize = 14),        # 눈금
  label_gp     = gpar(fontfamily = "Pretendard", fontsize = 14))        # 행 텍스트


tbl <- df_total[, c(1,2,3,5,6,7,8,9,10,14,15,16)]
colnames(tbl) <- c("Disease   ","","","","","","","   OR (95% CI)","","P_disability","","P_sex among PWD")

p <- forest(
  tbl,     # 텍스트 열
  est = list(df_total$OR),
  lower = list(df_total$LCL),
  upper = list(df_total$UCL),
  sizes = 0.8,
  ci_column = 6,
  ref_line = 1,
  theme = tm,
  ci_col = "white",
  ci_fill = "white",
  xlim = c(0.0, 5.0),
  ticks_at = c(0.0, 1.0, 2.0, 3.0, 4.0, 5.0))

p <- edit_plot(p, col = c(10,12), part = "header", which = "text",
               gp = gpar(fontface = "bold.italic", fontfamily = "Helvetica Neue"))

wh <- get_wh(p, unit = "mm"); print(wh)
tiff("/Users/yejin/downloads/supp.tiff", width = wh[1], height = wh[2] + 15,
     units = "mm", res = 300, compression = "lzw")

grid.newpage()
pushViewport(viewport(y = 1, just = "top", height = unit(wh[2], "mm")))
grid.draw(p)
upViewport()

grid.force() 

ci_names <- grep("^ci-", grid.ls(print = FALSE)$name, value = TRUE)



# CI 존재하는 row만 추출
ci_colors <- df_total$ci_color[!is.na(df_total$OR)]

for (i in seq_along(ci_names)) {
  grid.edit(
    gPath(ci_names[i]),
    gp = gpar(col = NA, fill = ci_colors[i], lwd = 0)
  )
}


legend_labels <- c("People with disabilities", "People without any registered disabilities")

legend_colors <- c("#9B5DE0", "grey90")



lg <- legendGrob(
  labels = legend_labels,
  pch = 22,
  gp = gpar(fill = legend_colors, col = NA, fontsize = 10),
  nrow = 1,
  byrow = TRUE
)

grid.draw(editGrob(lg, vp = viewport(x = 0.5, y = unit(4, "mm"), height = unit(8, "mm"), just = "bottom")))


dev.off()
