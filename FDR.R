# ============================================================
# FDR sensitivity analysis for primary outcome (N00-N39)
# ============================================================

# ------------------------------------------------------------
# 1. PWD vs PWOD
# ------------------------------------------------------------

pwd_pwod <- data.frame(
  comparison = rep("PWD vs PWOD", 5),
  
  disability = c(
    "Physical disability",
    "Brain lesion disorder",
    "Vision or hearing disability",
    "Intellectual disability",
    "Mental disability"
  ),
  
  # Full-precision Wald p-values
  wald_p = c(
    0.2818783899,
    0.3459280326,
    0.4933,  # replace with full-precision value
    0.1136,  # replace with full-precision value
    0.3526   # replace with full-precision value
  )
)


# BH-FDR correction across the 5 disability types
pwd_pwod$fdr_p <- p.adjust(
  pwd_pwod$wald_p,
  method = "BH"
)


# ------------------------------------------------------------
# 2. Female vs Male among PWD
# ------------------------------------------------------------

sex_diff <- data.frame(
  comparison = rep("Female vs Male", 5),
  
  disability = c(
    "Physical disability",
    "Brain lesion disorder",
    "Vision or hearing disability",
    "Intellectual disability",
    "Mental disability"
  ),
  
  # Full-precision Wald p-values
  wald_p = c(
    0.611,  # replace with full-precision value
    0.687,
    0.360,
    0.167,
    0.240
  )
)


# BH-FDR correction across the 5 disability types
sex_diff$fdr_p <- p.adjust(
  sex_diff$wald_p,
  method = "BH"
)


# ------------------------------------------------------------
# 3. Combine
# ------------------------------------------------------------

supp_fdr <- rbind(
  pwd_pwod,
  sex_diff
)


# ------------------------------------------------------------
# 4. Table for publication
# ------------------------------------------------------------

supp_table <- data.frame(
  Comparison = supp_fdr$comparison,
  `Disability type` = supp_fdr$disability,
  `Wald p-value` = sprintf("%.3f", supp_fdr$wald_p),
  `FDR-adjusted p-value` = sprintf("%.3f", supp_fdr$fdr_p),
  check.names = FALSE
)

supp_table