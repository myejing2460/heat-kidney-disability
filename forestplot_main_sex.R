library(dplyr)

library(forestploter)

library(grid)
	
df_total <- tribble(
  
  ~Disease, ~Disability, ~Status, ~Sex, ~OR, ~LCL, ~UCL,~pvalue,~pvalue2,
  
  "                   ","Physical disability", "PWD", "Male", '1.226','1.111','1.353','       0.15','            0.61',
  "                   ","                   ", "PWOD", "    ",'1.106','1.003','1.221','   ','            0.56',
  "                   ","                   ", "PWD", "Female", '1.177','1.074','1.290','       0.90','   ',
  "                   ","                   ", "PWOD", "    ",'1.167','1.064','1.279','   ','   ',
  
  
  "                   ","Brain lesion disorder", "PWD", "Male", '1.080','0.921','1.268','       0.44','            0.69',
  "                   ","                   ", "PWOD", "    ",'1.180','1.007','1.383','   ','            0.53',
  "                   ","                       ", "PWD", "Female", '1.031','0.879','1.208','       0.57','   ',
  "                   ","                   ", "PWOD", "    ",'1.099','0.940','1.285','   ','   ',
  
  
  "                   ","Vision or hearing loss disabilities", "PWD", "Male", '1.226','1.069','1.406','       0.29','            0.36',
  "                   ","                   ", "PWOD", "    ",'1.105','0.965','1.265','   ','            0.90',
  "                   ","                                ", "PWD", "Female", '1.113','0.975','1.270','       0.94','   ',
  "                   ","                   ", "PWOD", "    ",'1.120','0.984','1.275','   ','   ',
  
  
  "                   ","Intellectual disability", "PWD", "Male", '1.451','0.997','2.111','       0.01','            0.17',
  "                   ","                   ", "PWOD", "    ",'0.734','0.501','1.073','   ','            0.17',
  "                   ","                        ", "PWD", "Female", '0.997','0.685','1.452','       0.79','   ',
  "                   ","                   ", "PWOD", "    ",'1.072','0.734','1.568','   ','   ',
  
  
  "                   ","Mental disability", "PWD", "Male", '1.807','1.081','3.021','       0.07','            0.24',
  "                   ","                   ", "PWOD", "    ", '0.926','0.556','1.543','   ','            0.32',
  "                   ","                 ", "PWD", "Female", '1.229','0.830','1.819','       0.87','   ',
  "                   ","                   ", "PWOD", "    ",'1.288','0.881','1.883','   ','   ')


df_total$OR <- as.numeric(df_total$OR)
df_total$LCL <- as.numeric(df_total$LCL)
df_total$UCL <- as.numeric(df_total$UCL)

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

df_total <- df_total %>% mutate(across(where(is.character),~ ifelse(is.na(.), "", .)))

df_total <- df_total %>% mutate(ci_color = case_when(Status == "PWD" ~ "#9B5DE0", Status == "PWOD" ~ "grey90", Status == "" ~ "white"))

df_total <- df_total %>%add_row(.before = 1)

df_total <- df_total %>%mutate(across(where(is.character),~ ifelse(is.na(.), "", .)))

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
  xlab_gp      = gpar(fontfamily = "Helvetica Neue", fontsize = 16, fontface = "bold"),
  colnames_gp  = gpar(fontfamily = "Helvetica Neue", fontsize = 16, fontface = "bold"),
  axis_gp      = gpar(fontfamily = "Helvetica Neue", fontsize = 14),        # 눈금
  label_gp     = gpar(fontfamily = "Helvetica Neue", fontsize = 14))        # 행 텍스트


tbl <- df_total[, c(1,2,3,5,6,7,8,9,10,14,15,16)]
colnames(tbl) <- c("Any kidney and urinary tract disease   ","","","","","","","   OR (95% CI)","","P_disability","","P_sex among PWD")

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
  xlim = c(0.5, 3.0),
  ticks_at = c(0.5, 1.0, 1.5, 2.0, 2.5, 3.0))

p <- edit_plot(p, col = c(10,12), part = "header", which = "text",
               gp = gpar(fontface = "bold.italic", fontfamily = "Helvetica Neue"))


wh <- get_wh(p, unit = "mm"); print(wh)
tiff("/Users/yejin/downloads/figure5.tiff", width = wh[1], height = wh[2] + 15,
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
