# The short list comes from the classroom project. It is not a new feature search.
short <- paste0("Q", c(1,33,34,36,37,10,15,17,21,22,23,25,26,27,28))
all_items <- paste0("Q", 1:54)
read_survey <- function(path = "data/responses.csv") {
  d <- read.csv2(path, dec = ".", check.names = FALSE)
  stopifnot(identical(names(d), c(all_items, "Divorce")), !anyNA(d),
            all(as.matrix(d[all_items]) %in% 0:4), all(d$Divorce %in% 0:1))
  d
}
profile_id <- function(x) do.call(paste, c(x, sep = "|"))

# Assign equal short profiles together, including when evaluating the long form.
# Balance row counts separately for the two classes, with randomized ties.
make_folds <- function(d, seed, k = 5L) {
  set.seed(seed)
  key <- profile_id(d[short])
  groups <- split(seq_len(nrow(d)), key)
  labs <- vapply(groups, function(g) {
    stopifnot(length(unique(d$Divorce[g])) == 1L)
    as.integer(d$Divorce[g[1]])
  }, integer(1))
  fold <- integer(nrow(d))
  for (label in 0:1) {
    g <- groups[labs == label]
    stopifnot(length(g) >= k)
    g <- g[order(-lengths(g), runif(length(g)))]
    counts <- integer(k)
    for (ix in g) {
      options <- which(counts == min(counts))
      j <- options[sample.int(length(options), 1)]
      fold[ix] <- j
      counts[j] <- counts[j] + length(ix)
    }
  }
  fold
}

# Penalize slopes only. Standardization is estimated on training rows only.
logit_predict <- function(x, y, test) {
  mu <- colMeans(x)
  s <- apply(x, 2, sd)
  s[s == 0] <- 1
  design <- function(z) cbind(1, scale(z, center = mu, scale = s))
  X <- design(x)
  loss <- function(b) {
    z <- drop(X %*% b)
    sum(pmax(z, 0) + log1p(exp(-abs(z))) - y*z) + sum(b[-1]^2)/2
  }
  grad <- function(b) drop(crossprod(X, plogis(drop(X %*% b)) - y)) + c(0, b[-1])
  fit <- optim(numeric(ncol(X)), loss, grad, method = "BFGS",
               control = list(maxit = 500))
  stopifnot(fit$convergence == 0)
  as.integer(design(test) %*% fit$par >= 0)
}

fit_svm <- function(x,y) {
  e1071::svm(x, factor(y, levels = 0:1), kernel = "radial", cost = 10,
             gamma = 1/ncol(x), scale = TRUE)
}
class_int <- function(x) as.integer(as.character(x))

# Simple rules used as baselines. A row is labelled divorced when its value
# reaches a cut-off learned on training rows. Every item is coded so that higher
# answers go with the divorced group. Ties keep the middle cut-off.
fit_cutoff <- function(v, y) {
  cuts <- seq(min(v), max(v) + 1)
  acc <- vapply(cuts, function(k) mean((v >= k) == (y == 1)), numeric(1))
  best <- cuts[acc == max(acc)]
  list(cut = best[ceiling(length(best)/2)], accuracy = max(acc))
}
# Choose the single best item inside the training rows, then apply it.
single_predict <- function(x, y, test) {
  fits <- lapply(colnames(x), function(q) fit_cutoff(x[,q], y))
  j <- which.max(vapply(fits, function(z) z$accuracy, numeric(1)))
  as.integer(test[,j] >= fits[[j]]$cut)
}
sum_predict <- function(x, y, test) {
  as.integer(rowSums(test) >= fit_cutoff(rowSums(x), y)$cut)
}
# Held-out accuracy of each item used alone, on the same folds.
evaluate_items <- function(d, reps = 10L, k = 5L) {
  hits <- setNames(numeric(length(all_items)), all_items)
  for (r in seq_len(reps)) {
    f <- make_folds(d, r, k)
    for (j in seq_len(k)) for (q in all_items) {
      cut <- fit_cutoff(d[f != j, q], d$Divorce[f != j])$cut
      hits[q] <- hits[q] + sum((d[f == j, q] >= cut) == (d$Divorce[f == j] == 1))
    }
  }
  data.frame(id = all_items, short = all_items %in% short,
             accuracy = unname(hits)/(reps*nrow(d)))
}

evaluate <- function(d, reps = 10L, k = 5L) {
  out <- list()
  for (r in seq_len(reps)) {
    f <- make_folds(d, r, k)
    for (cols in list(short, all_items)) for (j in seq_len(k)) {
      x <- as.matrix(d[f != j, cols])
      y <- d$Divorce[f != j]
      xt <- as.matrix(d[f == j, cols])
      yt <- d$Divorce[f == j]
      set.seed(1000*r + 100*j + length(cols))
      forest <- randomForest::randomForest(x, factor(y), ntree = 301)
      pred <- list(Majority = rep(as.integer(mean(y) > .5), length(yt)),
                   Single = single_predict(x, y, xt),
                   Sum = sum_predict(x, y, xt),
                   Logistic = logit_predict(x, y, xt),
                   Forest = class_int(predict(forest, xt)),
                   SVM = class_int(predict(fit_svm(x, y), xt)))
      for (m in names(pred)) {
        z <- pred[[m]]
        out[[length(out)+1]] <- data.frame(
          run = r, fold = j, items = length(cols), model = m,
          tn = sum(yt == 0 & z == 0), fp = sum(yt == 0 & z == 1),
          fn = sum(yt == 1 & z == 0), tp = sum(yt == 1 & z == 1))
      }
    }
  }
  do.call(rbind, out)
}
summarize_runs <- function(scores) {
  v <- aggregate(cbind(tn, fp, fn, tp) ~ run + items + model, scores, sum)
  v$accuracy <- with(v, (tn + tp)/(tn+fp+fn+tp))
  v$balanced_accuracy <- with(v, (tn/(tn+fp) + tp/(tp+fn))/2)
  v
}
