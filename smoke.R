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

glmSmoke <- glm(currentSmoker ~ age, data=children, family="binomial")
plot(glmSmoke)

print(
	tidy(glmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## augment can't actually automatically confidence intervals to a glm

## Predictor scale will be a straight line (not currently shown)
glmPredsPredictorScale <- (
	augment(glmSmoke, interval="confidence", data=children)
)

## ... corresponds to a curve on the probability scale
glmPredsResponseScale <- (
	augment(glmSmoke, interval="confidence", data=children, type.predict="response")
)

print(ggplot(glmPredsResponseScale)
	+ aes(age, .fitted)
	+ geom_line()
	+ ylab("Probability")
)

######################################################################

## Do boys or girls smoke more?
## Controlling for age
## How much more?

## Try to get a good fit for our covariate
## Then add main predictor

hChildren <- filter(children, age>=10)

glmAge <- glm(currentSmoker ~ + ns(age, 3), data=hChildren, family="binomial")
plot(glmAge)

predsAge <- (
	augment(glmAge, interval="confidence", data=hChildren, type.predict="response")
)

print(
	tidy(glmAge, conf.int=TRUE)
	|> select(any_of(cSelect))
)

glmFinal <- glm(currentSmoker ~ sex + ns(age, 3), data=hChildren, family="binomial")
plot(glmFinal)

predsFinal <- (
	augment(glmFinal, interval="confidence", data=hChildren, type.predict="response")
)

summary(predsFinal)

print(
	tidy(glmFinal, conf.int=TRUE, exponentiate=TRUE)
	|> select(any_of(cSelect))
)

print(ggplot(predsFinal)
	+ aes(age, .fitted, color=sex)
	+ geom_line()
)
