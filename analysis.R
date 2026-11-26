# Run from the project folder. Only base R is required.
x <- read.csv("data/assessments.csv", stringsAsFactors = FALSE)
stopifnot(nrow(x) == 150, !anyDuplicated(x[c("catchment","year","nutrient")]),
          all(table(x$catchment, x$year, x$nutrient) == 1),
          all(x$short %in% c("pass","fail","nd")), all(x$long %in% c("pass","fail","nd")),
          all((x$short == "nd") == (x$long == "nd")),
          !any(x$short == "fail" & x$long == "pass"))
# Each cell has a published long-term status, but a failed first gate
# prevents separate assessment of the second target.
x$stage <- ifelse(x$short == "nd", "Missing",
           ifelse(x$short == "fail", "Short failed",
           ifelse(x$long == "fail", "Long only failed", "Both passed")))
x$stage <- factor(x$stage, levels=c("Both passed","Long only failed","Short failed","Missing"))
scores <- function(d) {
  assessed <- sum(d$short != "nd")
  eligible <- sum(d$short == "pass")
  passed <- sum(d$long == "pass")
  data.frame(assessed=assessed, short_pass=eligible, long_pass=passed,
    long_pass_all_pct=round(100*passed/assessed,1),
    long_pass_after_gate_pct=round(100*passed/eligible,1))
}
by_nutrient <- do.call(rbind,lapply(split(x,x$nutrient),scores))
annual <- do.call(rbind,lapply(split(x,list(x$year,x$nutrient),drop=TRUE),
  function(d) cbind(year=d$year[1],nutrient=d$nutrient[1],scores(d))))
# Reconcile with the official catchment score in Table 1.
stopifnot(sum(x$short=="pass")+sum(x$long=="pass")==224,
          2*sum(x$short!="nd")==296)
site_counts <- as.data.frame(xtabs(~catchment+nutrient+stage,x))
dir.create("results",showWarnings=FALSE)
write.csv(x,"results/audited_assessments.csv",row.names=FALSE)
write.csv(annual,"results/annual.csv",row.names=FALSE)
write.csv(cbind(nutrient=rownames(by_nutrient),by_nutrient),"results/nutrients.csv",row.names=FALSE)
write.csv(site_counts,"results/catchment_counts.csv",row.names=FALSE)
print(by_nutrient)

