## Quasibinomial example: rodent sex ratios on Portal plots
## see also rodents.R
library(readr)
library(dplyr)
library(broom)
library(ggplot2); theme_set(theme_bw(base_size=15))

source("okabe.R")

dat <- read_csv("data/rodentData.Rout.csv")

cSelect <- c("term", "estimate", "std.error", "conf.low", "conf.high", "p.value")

## One row per plot: how many females and males were caught?
## Treatments are applied to plots, so plots are the units of replication
plots <- (dat
	|> filter(sex %in% c("F", "M"))
	|> group_by(plot_id, plot_type)
	|> summarise(
		females = sum(sex=="F")
		, males = sum(sex=="M")
		, .groups="drop"
	)
	|> mutate(
		total = females + males
		, propF = females/total
		, krat = ifelse(grepl("Krat", plot_type), "exclosure", "other")
	)
)
print(plots, n=Inf)

## Look at the plots: lots of animals per plot, but plots still vary a lot
print(ggplot(plots)
	+ aes(krat, propF)
	+ geom_point(aes(size=total, color=plot_type), alpha=0.6)
	+ geom_hline(yintercept=0.5, linetype=2)
	+ ylab("proportion female")
)

######################################################################

## Binomial: every animal is an independent coin flip
binMod <- glm(cbind(females, males) ~ krat, family=binomial, data=plots)
print(
	tidy(binMod, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## Quasibinomial: same model, but estimate the dispersion from the data
quasiMod <- glm(cbind(females, males) ~ krat, family=quasibinomial, data=plots)
print(
	tidy(quasiMod, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## The dispersion factor; standard errors are multiplied by its square root
phi <- summary(quasiMod)$dispersion
print(phi)
print(sqrt(phi))

## Tests for the whole variable; use F tests for quasi models
print(drop1(binMod, test="Chisq"))
print(drop1(quasiMod, test="F"))

######################################################################

## Compare the CIs for each group on the probability scale
## Compute on the log-odds scale, then back-transform
groupFrame <- data.frame(krat=c("exclosure", "other"))

groupPreds <- bind_rows(
	binomial = augment(binMod, newdata=groupFrame, type.predict="link", se_fit=TRUE)
	, quasibinomial = augment(quasiMod, newdata=groupFrame, type.predict="link", se_fit=TRUE)
	, .id = "family"
) |> mutate(
	propF = plogis(.fitted)
	, lwr = plogis(.fitted - 1.96*.se.fit)
	, upr = plogis(.fitted + 1.96*.se.fit)
)
print(groupPreds)

print(ggplot(groupPreds)
	+ aes(krat, propF, color=family)
	+ geom_point(data=plots, color="gray", aes(size=total), alpha=0.6)
	+ geom_pointrange(aes(ymin=lwr, ymax=upr)
		, position=position_dodge(width=0.3)
	)
	+ ylab("proportion female")
)

######################################################################

## The full version: a GLMM with a random effect for each plot (not in class)
## library(lme4)
## glmmMod <- glmer(cbind(females, males) ~ krat + (1|plot_id), family=binomial, data=plots)
## print(summary(glmmMod))
