## Smoking as a _response_: logistic regression
## see also fev.R
library(readr)
library(dplyr)
library(broom)
library(ggplot2); theme_set(theme_bw(base_size=15))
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
)

######################################################################

library(splines)

hChildren <- filter(children, age>=10)

glmSmoke <- glm(currentSmoker ~ sex + ns(age, 3), data=hChildren, family="binomial")

plot(glmSmoke)

print(
	tidy(glmSmoke, conf.int=TRUE, exponentiate=TRUE)
	|> select(any_of(cSelect))
)

glmPreds <- (
	augment(glmSmoke, data=hChildren, type.predict="response")
)

summary(glmPreds)

print(ggplot(glmPreds)
	+ aes(age, .fitted, color=sex)
	+ geom_line()
	+ ylab("Smoking probability")
)
