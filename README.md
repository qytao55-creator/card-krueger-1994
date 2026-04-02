\# Replication: Card \& Krueger (1994)



\*\*Minimum Wages and Employment: A Case Study of the Fast-Food Industry 

in New Jersey and Pennsylvania\*\*  

\*American Economic Review\*, Vol. 84, No. 4, pp. 772–793



\---



\## Overview



This repository replicates the core empirical results of Card \& Krueger (1994),

one of the most influential papers in labor economics. The paper uses a

difference-in-differences design to estimate the employment effect of New

Jersey's 1992 minimum wage increase, comparing fast-food restaurants in NJ

(treatment) to those in eastern Pennsylvania (control) before and after the

policy change.



Tables replicated: \*\*Table 2\*\* (descriptive statistics), \*\*Table 3\*\* (DID

regressions), \*\*Table 4\*\* (wage gap regressions).



\---



\## Data



\*\*Source:\*\* Card, D. (1994). New Jersey–Pennsylvania Minimum Wage Data.  

Retrieved from https://davidcard.berkeley.edu/data\_sets/njmin.zip



The raw data (`public.dat`) is a fixed-width format file with no column

headers, typical of pre-Stata era social science data. Variable definitions

and column positions are taken from the accompanying `codebook` file.

Variable construction logic follows the original `check.sas` program

provided with the data release.



\*\*Sample:\*\* 410 fast-food restaurants (331 NJ, 79 PA), surveyed in two

waves: February–March 1992 (before the minimum wage increase) and

November–December 1992 (after).



\---



\## Replication Notes



The original analysis was conducted in SAS. This replication reconstructs

the full pipeline in R from the raw fixed-width data file, including:



\- Manual specification of column positions for `read\_fwf()`

\- Recoding of period-coded missing values (`"."`) to `NA`

\- Variable construction matching the SAS definitions (FTE employment,

&#x20; wage gap, meal price index)

\- HC1 heteroskedasticity-robust standard errors via `fixest`



Key results match the published paper closely:



| Estimate | Paper | This replication |

|---|---|---|

| DID (NJ–PA employment change) | 2.76 | 2.75 |

| Table 4 NJ dummy | 2.33 | 2.33 |

| Table 4 wage gap coefficient | 15.65 | 15.65 |



Minor discrepancies in some specifications are attributable to rounding

in the published tables.



\---



\## Repository Structure

```



card-krueger-1994/

├── data/

│   └── public.dat          # Raw data (from Card’s website)

├── card\_krueger\_replication.R

└── README.md



```

\---



\## Dependencies



R packages: `tidyverse`, `fixest`



\---



\## Author



Undergraduate researcher, Tsinghua University.  

Research interests: quantitative political science, causal inference,

computational social science.

