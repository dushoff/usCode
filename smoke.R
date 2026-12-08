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

## specify family is binomial will give a log odds link by default
glmSmoke <- glm(currentSmoker ~ age, data=children
	, family="binomial"
)

plot(glmSmoke)

print(
	tidy(glmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## It is not so easy to get confidence intervals for the parameters here, so we'll skip for now
glmPreds <- (
	augment(glmSmoke, data=children, type.predict="response")
)

plot(glmSmoke)
summary(glmPreds)
print(ggplot(glmPreds)
	+ aes(age, .fitted)
	+ geom_line()
	+ ylab("Probability")
)

######################################################################

## Scientific questions: which sex smokes more?

## We obviously want to control for age -- it's less obvious how
## Do we want a polynomial or a spline?
## We're free to play with the model above without looking at sex

## I am worried the very low probabilities for young children
## So let's cut the children below age 10.
hChildren <- filter(children, age>=10)
glmFull <- glm(currentSmoker ~ age + sex, data=hChildren
	, family="quasibinomial"
)

plot(glmFull)

print(
	tidy(glmFull, conf.int=TRUE, exponentiate=TRUE)
	|> select(any_of(cSelect))
)

## It is not so easy to get confidence intervals for the parameters here, so we'll skip for now
glmPreds <- (
	augment(glmFull, data=hChildren, type.predict="response")
)

summary(glmPreds)
print(ggplot(glmPreds)
	+ aes(age, .fitted, color=sex)
	+ geom_line()
	+ ylab("Probability")
)
