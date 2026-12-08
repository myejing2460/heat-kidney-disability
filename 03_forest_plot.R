# Purpose: forest plot of cumulative ORs by disability type (PwD vs comparators)
# Input  : results_<label>.csv, wald_<label>.csv
# Output : forest_<outcome>_<sex>.tiff

library(dplyr)
library(forestploter)
library(grid)

output_dir <- "path/to/output"
run_label  <- "lag02_p99vs75"
OUTCOME    <- "N39"   # N39, AKI, UTI, URO
SEX        <- "all"   # all, M, F

results <- read.csv(file.path(output_dir, sprintf("results_%s.csv", run_label)))
wald    <- read.csv(file.path(output_dir, sprintf("wald_%s.csv",    run_label)))

labels <- c(physical     = "Physical disability",
            brain        = "Brain lesion disorder",
            vision_hear  = "Vision or hearing loss disabilities",
            intellectual = "Intellectual disability",
            mental       = "Mental disability")

p_tab <- wald %>%
  filter(outcome == OUTCOME, comparison == "PwD_vs_PwoD", stratum == SEX) %>%
  select(group, p)

df <- results %>%
  filter(outcome == OUTCOME, sex == SEX, group %in% names(labels)) %>%
  left_join(p_tab, by = "group") %>%
  mutate(group  = factor(group, levels = names(labels)),
         status = factor(status, levels = c("PwD", "PwoD"))) %>%
  arrange(group, status) %>%
  mutate(Disability    = ifelse(status == "PwD", labels[as.character(group)], ""),
         Group         = ifelse(status == "PwD", "PwD", "Comparators"),
         `OR (95% CI)` = sprintf("%.2f (%.2f-%.2f)", OR, LCI, UCI),
         P             = ifelse(status == "PwD", sprintf("%.2f", p), ""),
         ` `           = strrep(" ", 30))

p <- forest(df[, c("Disability", "Group", " ", "OR (95% CI)", "P")],
            est = df$OR, lower = df$LCI, upper = df$UCI,
            ci_column = 3, ref_line = 1,
            xlim = c(0.5, 2.0), ticks_at = c(0.5, 1, 1.5, 2),
            theme = forest_theme(base_size = 12, ci_pch = 15, ci_lwd = 2,
                                 refline_lty = 2, refline_col = "grey60"))

tiff(file.path(output_dir, sprintf("forest_%s_%s.tiff", OUTCOME, SEX)),
     width = 3600, height = 1600, res = 300, compression = "lzw")
plot(p)
dev.off()
