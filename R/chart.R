# Stacked dot plot. One dot per item, placed at its held-out accuracy.
item_chart <- function(items, r=7, gap=17) {
  bin <- floor(100*items$accuracy/2 + 1e-9)*2 + 1
  items <- items[order(bin, !items$short, items$accuracy),]
  bin <- sort(bin)
  level <- ave(bin, bin, FUN=seq_along)
  px <- function(v) 20 + (v-50)*14.4
  base <- 14 + gap*max(level)
  ticks <- seq(50,100,10)
  num <- function(v) sub(".",",",sprintf("%.1f",v),fixed=TRUE)
  axis <- paste0(sprintf('<line x1="%.1f" x2="%.1f" y1="%d" y2="%d" class="tick"/><text x="%.1f" y="%d" text-anchor="middle">%d %%</text>',
                         px(ticks),px(ticks),base,base+5,px(ticks),base+21,ticks),collapse="")
  dots <- paste0(sprintf('<circle cx="%.1f" cy="%.1f" r="%s" class="%s"><title>%s : %s %%</title></circle>',
                         px(bin),base-r-2-gap*(level-1),r,ifelse(items$short,"in","off"),items$id,num(100*items$accuracy)),collapse="")
  paste0('<svg class="dots" role="img" aria-label="Exactitude de chacune des 54 questions utilisée seule" viewBox="0 0 760 ',base+28,'">',
         '<line x1="20" x2="740" y1="',base,'" y2="',base,'" class="tick"/>',axis,dots,'</svg>',
         '<div class="key"><span class="in"></span>Liste de 15 questions<span class="off"></span>Autres questions</div>')
}
