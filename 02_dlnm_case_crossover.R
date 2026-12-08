# Purpose: DLNM with conditional logistic regression, Wald tests and FDR adjustment
# Input  : CCO_<group>_<outcome>.csv, exposure.rds
# Output : results_<label>.csv, wald_<label>.csv, fits_<label>.rds

library(dplyr)
library(dlnm)
library(survival)

data_dir   <- "path/to/data"
output_dir <- "path/to/output"

# main: LAG_MAX = 2, REF_PCT = 75; sensitivity: LAG_MAX = 1 or 3, REF_PCT = 50 or 90
LAG_MAX     <- 2
REF_PCT     <- 75
COMPARE_PCT <- 99

run_label    <- sprintf("lag0%d_p%dvs%d", LAG_MAX, COMPARE_PCT, REF_PCT)
outcome_list <- c("N39", "AKI", "UTI", "URO")
group_list   <- c("main", "physical", "brain", "vision_hear", "intellectual", "mental")
sex_list     <- list(all = NULL, M = "1", F = "2")

exposure <- readRDS(file.path(output_dir, "exposure.rds"))

# (1) load case-crossover data and link exposure on the matched date
load_cco <- function(outcome, group) {
  path <- file.path(data_dir, sprintf("CCO_%s_%s.csv", group, outcome))
  if (!file.exists(path)) return(NULL)

  df <- read.csv(path) %>%
    filter(!is.na(RVSN_ADDR_CD)) %>%
    mutate(MATCHED_DATE = as.Date(as.character(MATCHED_DATE), format = "%Y%m%d"),
           SEX_TYPE     = as.character(SEX_TYPE)) %>%
    left_join(exposure$temp, by = c("MATCHED_DATE" = "date_num", "RVSN_ADDR_CD" = "SGG_B")) %>%
    left_join(exposure$pm25, by = c("MATCHED_DATE" = "date_num", "RVSN_ADDR_CD" = "SGG_B"))

  df$pm25_ma02 <- rowMeans(df[, c("pm25_lag0", "pm25_lag1", "pm25_lag2")])
  df
}

# (2) DLNM: cumulative OR at COMPARE_PCT vs REF_PCT
fit_dlnm <- function(data, lag_max = LAG_MAX, ref = REF_PCT, compare = COMPARE_PCT) {
  x  <- as.matrix(data[, paste0("tmean_perc_lag", 0:lag_max)])
  cb <- crossbasis(x, lag = c(0, lag_max),
                   argvar = list(fun = "ns", df = 4),
                   arglag = list(fun = "strata"))

  model   <- clogit(CASE_YN ~ cb + pm25_ma02 + strata(ID), data = data)
  reduced <- crossreduce(cb, model, cen = ref)
  bvar    <- onebasis(data$tmean_perc_lag0, fun = "ns", df = 4)
  pred    <- crosspred(bvar, coef = coef(reduced), vcov = vcov(reduced),
                       model.link = "log", cen = ref, at = 0:100)

  k <- as.character(compare)
  list(pred = pred,
       or   = unname(pred$allRRfit[k]),
       lci  = unname(pred$allRRlow[k]),
       uci  = unname(pred$allRRhigh[k]),
       beta = unname(pred$allfit[k]),
       se   = unname(pred$allse[k]),
       n_id = length(unique(data$ID)))
}

# (3) outcome x group x status (PwD / comparators) x sex
fits    <- list()
results <- list()

for (outcome in outcome_list) {
  for (group in group_list) {
    dat <- load_cco(outcome, group)
    if (is.null(dat)) next

    for (status in c("PwD", "PwoD")) {
      dat_status <- if (status == "PwD") dat[!is.na(dat$MAIN_DSB_TYPE), ] else dat[is.na(dat$MAIN_DSB_TYPE), ]

      for (sx in names(sex_list)) {
        dat_sub <- if (is.null(sex_list[[sx]])) dat_status else dat_status[dat_status$SEX_TYPE == sex_list[[sx]], ]
        if (nrow(dat_sub) == 0) next

        key <- paste(outcome, group, status, sx, sep = "_")
        res <- tryCatch(fit_dlnm(dat_sub),
                        error = function(e) { message(key, ": ", conditionMessage(e)); NULL })
        if (is.null(res)) next

        fits[[key]]    <- res
        results[[key]] <- data.frame(outcome = outcome, group = group, status = status,
                                     sex = sx, n_id = res$n_id,
                                     OR = res$or, LCI = res$lci, UCI = res$uci)
      }
    }
  }
}

results <- bind_rows(results) %>%
  mutate(OR_CI = sprintf("%.2f (%.2f-%.2f)", OR, LCI, UCI))

# (4) Wald tests
wald_p <- function(f1, f2) {
  if (is.null(f1) || is.null(f2)) return(NA_real_)
  stat <- (f1$beta - f2$beta)^2 / (f1$se^2 + f2$se^2)
  pchisq(stat, df = 1, lower.tail = FALSE)
}

wald <- list()
for (outcome in outcome_list) {
  for (group in group_list) {
    for (sx in names(sex_list)) {
      wald[[length(wald) + 1]] <- data.frame(
        outcome = outcome, group = group, comparison = "PwD_vs_PwoD", stratum = sx,
        p = wald_p(fits[[paste(outcome, group, "PwD", sx, sep = "_")]],
                   fits[[paste(outcome, group, "PwoD", sx, sep = "_")]]))
    }
    for (status in c("PwD", "PwoD")) {
      wald[[length(wald) + 1]] <- data.frame(
        outcome = outcome, group = group, comparison = "Male_vs_Female", stratum = status,
        p = wald_p(fits[[paste(outcome, group, status, "M", sep = "_")]],
                   fits[[paste(outcome, group, status, "F", sep = "_")]]))
    }
  }
}
wald <- bind_rows(wald)

# (5) FDR (Benjamini-Hochberg), N39, five disability types
five_types <- c("physical", "brain", "vision_hear", "intellectual", "mental")
wald$p_fdr <- NA_real_

idx_dis <- with(wald, outcome == "N39" & group %in% five_types &
                      comparison == "PwD_vs_PwoD" & stratum == "all")
idx_sex <- with(wald, outcome == "N39" & group %in% five_types &
                      comparison == "Male_vs_Female" & stratum == "PwD")
wald$p_fdr[idx_dis] <- p.adjust(wald$p[idx_dis], method = "BH")
wald$p_fdr[idx_sex] <- p.adjust(wald$p[idx_sex], method = "BH")

# (6) save
write.csv(results, file.path(output_dir, sprintf("results_%s.csv", run_label)), row.names = FALSE)
write.csv(wald,    file.path(output_dir, sprintf("wald_%s.csv",    run_label)), row.names = FALSE)
saveRDS(fits,      file.path(output_dir, sprintf("fits_%s.rds",    run_label)))
