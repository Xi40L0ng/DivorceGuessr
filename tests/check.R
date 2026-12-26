source("R/models.R")
d <- read_survey()
stopifnot(nrow(d)==170, sum(d$Divorce)==84, nrow(unique(d[short]))==126,
          nrow(unique(d[all_items]))==150,identical(read.csv("data/items.csv")$id,short))
for (seed in 1:10) {
  f <- make_folds(d,seed)
  stopifnot(identical(f,make_folds(d,seed)),length(unique(f))==5L,
            all(tapply(f,profile_id(d[short]),function(x) length(unique(x)))==1))
}
s <- read.csv("results/folds.csv")
z <- summarize_runs(s)
expected <- read.csv("results/summary.csv")
observed <- aggregate(cbind(accuracy,balanced_accuracy) ~ items+model,z,mean)
stopifnot(nrow(s)==600L,all(z$tp+z$fn==84), all(z$tn+z$fp==86),
          isTRUE(all.equal(expected,observed,tolerance=1e-10)))
# Simple baselines: positive coding, exact recomputation, cut-off learned on training rows.
stopifnot(all(cor(d[all_items],d$Divorce)>0),
          isTRUE(all.equal(read.csv("results/items.csv"),evaluate_items(d),tolerance=1e-10)),
          identical(fit_cutoff(c(0,1,3,4),c(0,0,1,1))$accuracy,1))
x <- as.matrix(d[short])
m <- fit_svm(x,d$Divorce)
stopifnot(all(class_int(predict(m,x[c(1,170),])) %in% 0:1))
cat("PASS | data, profile grouping, model, confusion counts and reported metrics\n")
