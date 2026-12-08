## Smoking as a _response_: logistic regression
## see also fev.R
library(readr)
library(dplyr)
library(broom)
library(ggplot2); theme_set(theme_bw(base_size=15))
library(splines)

cSelect <- c("term", "estimate", "conf.low", "conf.high")

children <- (read_csv("data/fevData.Rout.csv")
	|> filter(age>=10)
	|> filter(age<=16)
)
summary(children)
hist(children$age)


######################################################################

## 

glmSmoke <- glm(currentSmoker ~ ns(age, 3), data=children, family="binomial")
print(
	tidy(glmSmoke, conf.int=TRUE)
	|> select(any_of(cSelect))
)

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

predsAge <- (
	augment(glmAge, interval="confidence", data=hChildren, type.predict="response")
)

print(
	tidy(glmAge, conf.int=TRUE)
	|> select(any_of(cSelect))
)

glmFinal <- glm(currentSmoker ~ sex + bs(age, 3), data=hChildren, family="binomial")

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
