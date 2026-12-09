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

## The binomial family uses log-odds link by default
## log-odds is also called logit
## log-odds binomial regression is called logistic regression
glmSmoke <- glm(currentSmoker ~ age, data=children, family="quasibinomial")

print(
	tidy(glmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

## CIs on predictions are even harder here than CIs on parameters; skip for now
## If we don't use type.predict, we would see a straight-line response on the log-odds scale
glmPreds <- (
	augment(glmSmoke, data=children, type.predict="response")
)

plot(glmSmoke)

print(ggplot(glmPreds)
	+ aes(age, .fitted)
	+ geom_line()
	+ ylab("Probability")
)

######################################################################

## Scientific question: which sex smokes more?
## Avoid saying: is there a difference between the sexes?

## We absolutely want to control for age
## In a real study, we might want to explore spline or poly to get a good idea of what the best form to control for is before bringing in the sex
## We are worried about the very young children

oldChildren <- filter(children, age>=10)

glmFull <- glm(currentSmoker ~ age+sex
	, data=oldChildren, family="binomial"
)

print(
	tidy(glmFull, conf.int=TRUE, exponentiate=TRUE)
	|> select(any_of(cSelect))
)

## CIs on predictions are even harder here than CIs on parameters; skip for now
## If we don't use type.predict, we would see a straight-line response on the log-odds scale
glmPreds <- (
	augment(glmFull, data=oldChildren, type.predict="response")
)

plot(glmFull)

print(ggplot(glmPreds)
	+ aes(age, .fitted, color=sex)
	+ geom_line()
	+ ylab("Probability")
)

######################################################################
