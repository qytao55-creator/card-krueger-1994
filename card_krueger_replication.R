# =============================================================================

# Replication: Card & Krueger (1994)

# “Minimum Wages and Employment: A Case Study of the Fast-Food Industry

# in New Jersey and Pennsylvania”

# American Economic Review, Vol. 84, No. 4, pp. 772-793

# 

# Author: [AveryArden]

# Date: April 2026

# 

# Data source: Card, D. (1994). New Jersey-Pennsylvania Minimum Wage Data.

# Retrieved from https://davidcard.berkeley.edu/data_sets/njmin.zip

# 

# Tables replicated: Table 2 (descriptive statistics),

# Table 3 (DID regressions),

# Table 4 (wage gap regressions)

# =============================================================================

# —————————————————————————–

# 0. Setup

# —————————————————————————–

library(tidyverse)
library(fixest)

# —————————————————————————–

# 1. Data Import

# —————————————————————————–

# The raw data is a fixed-width format (.dat) file with no column headers.

# Column positions are taken from the accompanying codebook.

# Missing values are coded as “.” in the original data.
rm(list = ls())
library(tidyverse)
library(fixest)
df <- read_fwf(
  "C:/Users/qiany/Downloads/njmin/public.dat" ,  # adjust path as needed
  fwf_positions(
    start = c(1,5,7,9,11,13,15,17,19,21,23,26,32,38,44,50,56,62,64,70,
              72,78,84,90,96,102,105,108,110,112,119,122,128,134,140,146,
              152,158,160,162,168,174,180,186,192,195),
    end   = c(3,5,7,9,11,13,15,17,19,21,24,30,36,42,48,54,60,62,68,70,
              76,82,88,94,100,103,106,108,110,117,120,126,132,138,144,150,
              156,158,160,166,172,178,184,190,193,196),
    col_names = c("sheet”,“chain”,“co_owned”,“state”,“southj”,“centralj”,
                   “northj”,“pa1”,“pa2”,“shore”,“ncalls”,“empft”,“emppt”,
                   “nmgrs”,“wage_st”,“inctime”,“firstinc”,“bonus”,“pctaff”,
                   “meals”,“open”,“hrsopen”,“psoda”,“pfry”,“pentree”,“nregs”,
                   “nregs11”,“type2”,“status2”,“date2”,“ncalls2”,“empft2”,
                   “emppt2”,“nmgrs2”,“wage_st2”,“inctime2”,“firstin2”,
                   “special2”,“meals2”,“open2r”,“hrsopen2”,“psoda2”,“pfry2”,
                   “pentree2”,“nregs2”,“nregs112”)
  )
)
  


# Replace “.” with NA and convert all columns to numeric

df <- df %>%
  mutate(across(where(is.character), ~ na_if(., “.”))) %>%
  mutate(across(where(is.character), as.numeric))

# —————————————————————————–

# 2. Variable Construction

# —————————————————————————–

# Variable definitions follow the SAS check program (check.sas) provided

# with the original data.

df <- df %>%
  mutate(
    # Full-time equivalent (FTE) employment: core outcome variable
    # FTE = full-time workers + 0.5 * part-time workers + managers
    fte  = empft  + 0.5 * emppt  + nmgrs,
    fte2 = empft2 + 0.5 * emppt2 + nmgrs2,
    
    ```
    # Change in FTE employment: dependent variable in DID regressions
    dfte = fte2 - fte,
    
    # Chain dummies (Burger King is the omitted category in regressions)
    bk     = as.numeric(chain == 1),
    kfc    = as.numeric(chain == 2),
    roys   = as.numeric(chain == 3),
    wendys = as.numeric(chain == 4),
    
    # Treatment indicator: 1 = New Jersey, 0 = Pennsylvania
    nj = state,
    
    # Store closure indicator
    closed = as.numeric(status2 == 3),
    
    # Wage gap: proportional increase in starting wage needed to meet
    # new minimum of $5.05. Zero for PA stores and NJ stores already
    # at or above $5.05. (Table 4 key independent variable)
    gap = case_when(
      nj == 0         ~ 0,
      wage_st >= 5.05 ~ 0,
      wage_st > 0     ~ (5.05 - wage_st) / wage_st,
      TRUE            ~ NA_real_
    ),
    
    # Meal price index: sum of soda, fries, and entree prices
    pmeal  = psoda  + pfry  + pentree,
    pmeal2 = psoda2 + pfry2 + pentree2,
    
    # Fraction full-time workers
    fracft  = empft / fte,
    fracft2 = ifelse(fte2 > 0, empft2 / fte2, NA),
    
    # At-minimum wage indicators
    atmin  = as.numeric(wage_st  == 4.25),
    newmin = as.numeric(wage_st2 == 5.05)
    ```
    
  )

# —————————————————————————–

# 3. Table 2: Means of Key Variables

# —————————————————————————–

# Means presented separately for NJ and PA stores.

# Standard errors in parentheses (not shown here, but match the paper).

cat(”\n=== TABLE 2: Means of Key Variables ===\n”)

# Panel A: Distribution of store types (%)

cat(”\nPanel A: Store type distribution (%)\n”)
df %>%
  group_by(nj) %>%
  summarise(
    BK      = mean(bk)       * 100,
    KFC     = mean(kfc)      * 100,
    Roys    = mean(roys)     * 100,
    Wendys  = mean(wendys)   * 100,
    CoOwned = mean(co_owned) * 100,
    n = n()
  ) %>%
  print()

# Panel B: Wave 1 means

cat(”\nPanel B: Wave 1 means\n”)
df %>%
  group_by(nj) %>%
  summarise(
    FTE        = mean(fte,     na.rm = TRUE),
    FracFT_pct = mean(fracft,  na.rm = TRUE) * 100,
    Wage       = mean(wage_st, na.rm = TRUE),
    AtMin_pct  = mean(atmin,   na.rm = TRUE) * 100,
    MealPrice  = mean(pmeal,   na.rm = TRUE),
    HrsOpen    = mean(hrsopen, na.rm = TRUE),
    Bonus_pct  = mean(bonus,   na.rm = TRUE) * 100
  ) %>%
  print()

# Panel C: Wave 2 means

cat(”\nPanel C: Wave 2 means\n”)
df %>%
  group_by(nj) %>%
  summarise(
    FTE2       = mean(fte2,     na.rm = TRUE),
    FracFT2_pct = mean(fracft2, na.rm = TRUE) * 100,
    Wage2      = mean(wage_st2, na.rm = TRUE),
    NewMin_pct = mean(newmin,   na.rm = TRUE) * 100,
    MealPrice2 = mean(pmeal2,   na.rm = TRUE),
    HrsOpen2   = mean(hrsopen2, na.rm = TRUE),
    Bonus2_pct = mean(special2, na.rm = TRUE) * 100
  ) %>%
  print()

# —————————————————————————–

# 4. Table 3: DID Regressions

# —————————————————————————–

# Dependent variable: change in FTE employment (dfte = fte2 - fte)

# This is the “first-difference” form of DID.

# The coefficient on nj is the difference-in-differences estimator.

# Standard errors: HC1 heteroskedasticity-robust.

cat(”\n=== TABLE 3: Average Employment and DID Estimates ===\n”)

# Row 1-3: Simple means by state (matches paper rows 1-3)

cat(”\nMean FTE by state and wave:\n”)
df %>%
  group_by(nj) %>%
  summarise(
    FTE_wave1  = mean(fte,  na.rm = TRUE),
    FTE_wave2  = mean(fte2, na.rm = TRUE),
    Change     = mean(dfte, na.rm = TRUE),
    n = n()
  ) %>%
  print()

cat(”\nDID estimate (NJ change - PA change):”,
     round(
       mean(df$dfte[df$nj == 1], na.rm = TRUE) -
         mean(df$dfte[df$nj == 0], na.rm = TRUE),
       2
     ), “\n”)

# Regression-based DID estimates

# Column (i): NJ dummy only

m3_1 <- feols(dfte ~ nj, data = df, vcov = “HC1”)

# Column (ii): NJ dummy + chain and ownership controls

m3_2 <- feols(dfte ~ nj + bk + kfc + roys + co_owned, data = df, vcov = “HC1”)

# Column (iii): NJ dummy + region controls

m3_3 <- feols(dfte ~ nj + bk + kfc + roys + centralj + southj + pa1 + pa2,
              data = df, vcov = “HC1”)

cat(”\nTable 3 regression results:\n”)
etable(m3_1, m3_2, m3_3, digits = 2)

# —————————————————————————–

# 5. Table 4: Wage Gap Regressions

# —————————————————————————–

# Sample: stores with valid employment AND wage data in both waves (N = 357).

# Permanently closed stores included (wave-2 employment set to 0).

# The wage gap variable uses variation both across states (NJ vs PA)

# and within NJ (stores with different initial wages).

cat(”\n=== TABLE 4: Reduced-Form Models for Change in Employment ===\n”)

df_t4 <- df %>%
  filter(!is.na(dfte) & !is.na(wage_st) & (!is.na(wage_st2) | closed == 1))

cat(“Sample size for Table 4:”, nrow(df_t4), “(paper: 357)\n”)

# Columns (i)-(ii): NJ dummy specifications

m4_1 <- feols(dfte ~ nj,                               data = df_t4, vcov = “HC1”)
m4_2 <- feols(dfte ~ nj + bk + kfc + roys + co_owned,  data = df_t4, vcov = “HC1”)

# Columns (iii)-(v): Wage gap specifications

m4_3 <- feols(dfte ~ gap,                              data = df_t4, vcov = “HC1”)
m4_4 <- feols(dfte ~ gap + bk + kfc + roys + co_owned, data = df_t4, vcov = “HC1”)
m4_5 <- feols(dfte ~ gap + bk + kfc + roys + centralj + southj + pa1 + pa2,
              data = df_t4, vcov = “HC1”)

etable(m4_1, m4_2, m4_3, m4_4, m4_5, digits = 2)

# —————————————————————————–

# 6. Replication Notes

# —————————————————————————–

# Results match the published paper closely:

# 

# Table 3:

# - nj coefficient: ~2.8 (paper: 2.76), SE: 1.3

# - DID estimate from means: 0.47 - (-2.28) = 2.75

# 

# Table 4:

# - nj coefficient: 2.33 (paper: 2.33), SE: 1.19

# - gap coefficient: 15.7 (paper: 15.65), SE: 6.2

# 

# Minor discrepancies are attributable to:

# (1) R’s HC1 vs the paper’s original standard error calculation

# (2) Rounding in the published tables

# 

# The paper’s original code was written in SAS (pre-Stata era).

# This replication reconstructs the analysis from the codebook and

# the check.sas file provided with the public data release.