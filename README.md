# Nutrient targets in the Swan–Canning catchments

I compared total nitrogen and total phosphorus against DBCA’s published targets for the 2016–2020 KPI years. Across 74 assessable catchment-years per nutrient, nitrogen met the long-term target 26 times and phosphorus met it 60 times. Ellen Brook repeatedly missed the first assessment stage. Southern River passed that stage but missed the stricter targets.

[Read the catchment report](https://acaitx00-coder.github.io/Swan-Canning-Nutrients/) · [Annual results](results/annual.csv)

The input table preserves DBCA’s published decisions and source page references. From the repository root, run `source("analysis.R")` in R to regenerate the summaries. To rebuild both public HTML entry points, render `report.Rmd` to `index.html` and copy it to `report.html`.

```r
rmarkdown::render("report.Rmd", output_file="index.html")
file.copy("index.html", "report.html", overwrite=TRUE)
```
