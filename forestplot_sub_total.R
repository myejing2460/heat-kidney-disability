library(dplyr)

library(forestploter)

library(grid)

library(sysfonts)

library(showtext)

showtext_auto()

df_total <- tribble(
  
  ~Disease, ~Disability, ~N, ~Status, ~Sex, ~OR, ~LCL, ~UCL,~pvalue,

  "Acute kidney injury","Physical disability", "   5154  ", "PWD", "Total", '1.65','1.35','2.01','      0.49',
  "                   ","                   ", "   5154  ", "PWOD", "Total", '1.49','1.23','1.81','   ',

  "                   ","Brain lesion disorder", "   1904  ", "PWD", "Total", '1.64','1.19','2.25','      0.50',
  "                   ","                       ", "   1904  ", "PWOD", "Total", '1.40','1.01','1.94','  ',

  
  "                   ","Vision or hearing loss disabilities", "   3552  ", "PWD", "Total", '1.46','1.15','1.86','      0.95',
  "                   ","                                ", "   3552  ", "PWOD", "Total", '1.45','1.14','1.84','  ',
  
  
  "                   ","Intellectual disability", "   325  ", "PWD", "Total", '1.89','0.95','3.78','      0.97',
  "                   ","                        ", "   325  ", "PWOD", "Total", '1.93','0.89','4.18','  ',

  
  "                   ","Mental disability", "   345  ", "PWD", "Total", '1.41','0.68','2.92','      0.60',
  "                   ","                 ", "   345  ", "PWOD", "Total", '1.84','0.91','3.70','  ',
  
  
  "Urolithiasis", "Physical disability", "   10 194  ", "PWD", "Total", '1.25','1.09','1.44','      0.52',
  "                   ","                   ", "   10 194  ", "PWOD", "Total",'1.17','1.02','1.34','   ',
  
  "                   ","Brain lesion disorder", "   1549  ", "PWD", "Total", '0.80','0.56','1.16','      0.18',
  "                   ","                       ", "   1549  ", "PWOD", "Total",'1.14','0.80','1.63','   ',
  
  "                   ","Vision or hearing loss disabilities", "   3822  ", "PWD", "Total", '1.18','0.94','1.49','      0.21',
  "                   ","                                ", "   3822  ", "PWOD", "Total",'0.96','0.77','1.21','   ', 
  
  
  "                   ","Intellectual disability", "   523  ", "PWD", "Total", '0.65','0.35','1.22','      0.05',
  "                   ","                        ", "   523  ", "PWOD", "Total", '1.58','0.85','2.93','   ',
  
  "                   ","Mental disability", "   166  ", "PWD", "Total", '2.65','0.94','7.42','      0.27',
  "                   ","                 ", "   166  ", "PWOD", "Total", '1.12','0.36','3.52','   ',
  

  "Urinary tract infection","Physical disability", "   22 475  ", "PWD", "Total", '1.11','1.01','1.22','      0.91',
  "                   ","                   ", "   22 475  ", "PWOD", "Total", '1.10','1.00','1.21','   ',
  
  "                   ","Brain lesion disorder", "   10 445  ", "PWD", "Total", '1.00','0.86','1.15','      0.48',
  "                   ","                       ", "   10 445  ", "PWOD", "Total", '1.07','0.93','1.23','  ',
  
  
  "                   ","Vision or hearing loss disabilities", "   11 297  ", "PWD", "Total", '1.20','1.04','1.37','      0.09',
  "                   ","                                ", "   11 297  ", "PWOD", "Total", '1.01','0.88','1.16','  ',
  
  
  "                   ","Intellectual disability", "   1537  ", "PWD", "Total", '1.13','0.78','1.64','      0.86',
  "                   ","                        ", "   1537  ", "PWOD", "Total", '1.08','0.76','1.55','  ',
  
  
  "                   ","Mental disability", "   1270  ", "PWD", "Total", '1.26','0.84','1.89','      0.46', 
  "                   ","                 ", "   1270  ", "PWOD", "Total", '1.01','0.68','1.50','  ')
  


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
  select(Disease,Disability, `    `, Status, `     `, N, `  `, ` `,"Odds Ratio", `       `,OR, LCL, UCL,pvalue,`   `)


df_total <- df_total %>%add_row(.before = 3)
df_total <- df_total %>%add_row(.before = 3)

df_total <- df_total %>%add_row(.before = 7)
df_total <- df_total %>%add_row(.before = 7)

df_total <- df_total %>%add_row(.before = 11)
df_total <- df_total %>%add_row(.before = 11)

df_total <- df_total %>%add_row(.before = 15)
df_total <- df_total %>%add_row(.before = 15)

df_total <- df_total %>%add_row(.before = 19)
df_total <- df_total %>%add_row(.before = 19)
df_total <- df_total %>%add_row(.before = 19)
df_total <- df_total %>%add_row(.before = 19)

df_total <- df_total %>%add_row(.before = 25)
df_total <- df_total %>%add_row(.before = 25)

df_total <- df_total %>%add_row(.before = 29)
df_total <- df_total %>%add_row(.before = 29)

df_total <- df_total %>%add_row(.before = 33)
df_total <- df_total %>%add_row(.before = 33)

df_total <- df_total %>%add_row(.before = 37)
df_total <- df_total %>%add_row(.before = 37)

df_total <- df_total %>%add_row(.before = 41)
df_total <- df_total %>%add_row(.before = 41)
df_total <- df_total %>%add_row(.before = 41)
df_total <- df_total %>%add_row(.before = 41)

df_total <- df_total %>%add_row(.before = 47)
df_total <- df_total %>%add_row(.before = 47)

df_total <- df_total %>%add_row(.before = 51)
df_total <- df_total %>%add_row(.before = 51)

df_total <- df_total %>%add_row(.before = 55)
df_total <- df_total %>%add_row(.before = 55)

df_total <- df_total %>%add_row(.before = 59)
df_total <- df_total %>%add_row(.before = 59)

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

df_total <- df_total %>% rename('P_difference' = 'pvalue')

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


tbl <- df_total[, c(1,2,6,7,8,9,10,14)]
colnames(tbl) <- c("Disease","","       n      ","","","   OR (95% CI)","","P_difference")

p <- forest(
  tbl,     # 텍스트 열
  est = list(df_total$OR),
  lower = list(df_total$LCL),
  upper = list(df_total$UCL),
  sizes = 0.8,
  ci_column = 4,
  ref_line = 1,
  theme = tm,
  ci_col = "white",
  ci_fill = "white",
  xlim = c(0.5, 3.0),
  ticks_at = c(0.5, 1.0, 2.0,3.0))

p <- edit_plot(p, col = c(3, 8), part = "header", which = "text",
               gp = gpar(fontface = "bold.italic", fontfamily = "Helvetica Neue"))


wh <- get_wh(p, unit = "mm"); print(wh)
tiff("/Users/yejin/downloads/figure3.tiff", width = wh[1], height = wh[2] + 15,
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
