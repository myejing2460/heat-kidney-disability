library(dplyr)

library(forestploter)

library(grid)

library(sysfonts)

library(showtext)

showtext_auto()

df_total <- tribble(
  
  ~Disease, ~Disability, ~N, ~Status, ~Sex, ~OR, ~LCL, ~UCL,~pvalue,
  
  "Any kidney and urinary tract disease   ","Physical disability", "   44 748  ", "PWD", "Total", '1.200','1.122','1.283','       0.28',
  "                   ","                   ", "   44 748  ", "PWOD", "Total", '1.139','1.065','1.218','   ',
  
  "                   ","Brain lesion disorder", "   16 393  ", "PWD", "Total", '1.055','0.943','1.181','       0.35',
  "                   ","                       ", "   16 393  ", "PWOD", "Total", '1.139','1.019','1.273','  ',
  
  
  "                   ","Vision or hearing loss disabilities", "   23 309  ", "PWD", "Total", '1.166','1.060','1.282','       0.49',
  "                   ","                                ", "   23 309  ", "PWOD", "Total", '1.113','1.013','1.222','  ',
  
  
  "                   ","Intellectual disability", "   2894  ", "PWD", "Total", '1.201','0.922','1.565','       0.11',
  "                   ","                        ", "   2894  ", "PWOD", "Total", '0.886','0.677','1.159','  ',
  
  
  "                   ","Mental disability", "   2097  ", "PWD", "Total", '1.410','1.032','1.926','       0.35',
  "                   ","                 ", "   2097  ", "PWOD", "Total", '1.147','0.846','1.554','  ')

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
  xlim = c(0.5, 2.2),
  ticks_at = c(0.5, 1.0, 1.5,2.0))

p <- edit_plot(p, col = c(3, 8), part = "header", which = "text",
               gp = gpar(fontface = "bold.italic", fontfamily = "Helvetica Neue"))

showtext_opts(dpi = 300)  

wh <- get_wh(p, unit = "mm"); print(wh)
tiff("/Users/yejin/downloads/figure4.tiff", width = wh[1], height = wh[2] + 15,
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
  gp = gpar(fill = legend_colors, col = NA, fontsize = 10),nrow = 1,byrow = TRUE
)



grid.draw(editGrob(lg, vp = viewport(x = 0.5, y = unit(4, "mm"), height = unit(8, "mm"), just = "bottom")))


dev.off()
