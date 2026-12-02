## Smoking as a _response_: logistic regression
## see also fev.R
library(readr)
library(dplyr)
library(broom)
library(ggplot2); theme_set(theme_bw(base_size=15))
source("okabe.R")

children <- read_csv("data/fevData.Rout.csv")
summary(children)

######################################################################

lmSmoke <- lm(currentSmoker ~ age, data=children)

lmResult <- 

lmPreds <- (
	augment(lmSmoke, interval="confidence", data=children)
)

summary(lmPreds)
plot(lmSmoke)
print(ggplot(lmPreds)
	+ aes(age, .fitted)
	+ geom_line()
	+ geom_ribbon(aes(ymin=.lower, ymax=.upper)
		, alpha=0.4 ## make ribbon translucent
	)
)

######################################################################

glmSmoke <- glm(currentSmoker ~ poly(age, 3), data=children
	, family="binomial"
)

summary(glmSmoke)

glmPreds <- (
	augment(glmSmoke, data=children, type.predict="link")
)

summary(glmPreds)
plot(glmSmoke)
print(ggplot(glmPreds)
	+ aes(age, .fitted)
	+ geom_line()
)
