## Smoking as a _response_: logistic regression
## see also fev.R
library(readr)
library(dplyr)
library(broom)
library(ggplot2); theme_set(theme_bw(base_size=15))
library(splines)
source("okabe.R")

cSelect <- c("term", "estimate", "conf.low", "conf.high")

children <- read_csv("data/fevData.Rout.csv")
summary(children)

######################################################################

lmSmoke <- lm(currentSmoker ~ age, data=children)

print(
	tidy(lmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

lmPreds <- (
	augment(lmSmoke, interval="confidence", data=children)
)

plot(lmSmoke)
summary(lmPreds)
print(ggplot(lmPreds)
	+ aes(age, .fitted)
	+ geom_line()
	+ geom_ribbon(aes(ymin=.lower, ymax=.upper)
		, alpha=0.4 ## make ribbon translucent
	)
	+ ylab("Probability")
)

######################################################################

glmSmoke <- glm(currentSmoker ~ age, data=children
	, family="binomial"
)

## Usually look at diagnostics before result
## plot(glmSmoke)

print(
	tidy(glmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## Skip getting confidence intervals on predictions for now
## We want predictions on the “response” scale
glmPreds <- (
	augment(glmSmoke, data=children, type.predict = "response")
)


## Not shown anymore: predictions on the log-odds scale are on a straight line
print(ggplot(glmPreds)
	+ aes(age, .fitted)
	+ geom_line()
	+ ylab("Probability")
)

######################################################################

## Scientific question: does one sex smoke more than the other?
## We definitely want to control for age
## For now, we don't bother to find the best way
## We're just going to do a one-parameter fit to age
## this can be unstable if we go down to low probabilites, so cut off the ages with very few smokers.


hChildren <- filter(children, age>=10)

## quasibinomial is not necessary here (one observation per row)
## but it's a good idea when it does anything at all
glmFull <- glm(currentSmoker ~ age + sex, data=hChildren
	, family="quasibinomial"
)

## Usually look at diagnostics before result
plot(glmSmoke)

print(
	tidy(glmFull, conf.int=TRUE, exponentiate=TRUE)
	|> select(any_of(cSelect))
)

## Skip getting confidence intervals on predictions for now
## We want predictions on the “response” scale
glmFullPreds <- (
	augment(glmFull, data=hChildren, type.predict = "response")
)

## Not shown anymore: predictions on the log-odds scale are on a straight line
print(ggplot(glmFullPreds)
	+ aes(age, .fitted, color=sex)
	+ geom_line()
	+ ylab("Probability")
)

