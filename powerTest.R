
library(dplyr)

## Imagine we're just trying to estimate the mean height of a population

set.seed(1123)
x <- rnorm(20, mean=67, sd=5) ## height in inches of Mac students
m <- lm(x~1)
confint(m)
coef(m)

## That was one experiment; what do we expect from a real experiment?
## Let's do the same experiment 1000 times or so?

## A function to do a fake study
study <- function(n, meanEffect, sdEffect){
	x <- rnorm(n, mean=meanEffect, sd=sdEffect) ## height in inches of Mac students
	m <- lm(x~1)
	ci <- confint(m)
	est <- coef(m)
	return(tibble(low=ci[[1]], est=est[[1]], high=ci[[2]]))
}
## Redo the study once
study(n=20, meanEffect=67, sdEffect=5)
## Why do we get a slightly different answer?

## Do the fake study many times
## NB: I wrote simplify=TRUE here is what went wrong in class -- you rarely want R to automatically simplify
experiment <- function(n, meanEffect, sdEffect, reps){
	return(
		replicate(reps, study(n, meanEffect, sdEffect), simplify=FALSE)
		|> bind_rows()
	)
}

ex <- experiment(n=500, meanEffect=67, sdEffect=5, reps=1000)

## Now make a function to evaluate the study
evaluate <- function(ex){
	return(ex
		|> summarize(
			widthCI = mean(high-low)
			, meanEst = mean(est)
			, probHigh = mean(low>0)
			, probLow = mean(high<0)
			, meanClearEst = mean(est[low>0])
		)
	)
}
print(ex
	|> evaluate()
)

## If we do this study, we expect to get CI width of about 4.6 in, which seems pretty high. How big a random sample would we need to get within an inch? Can you experiment?

## To make CI 5 times smaller we should need a sample size 25 times bigger.

## What is the distributions of CIs we might expect? What would be a good way to visualize that?

######################################################################

## Finger experiments
## Just for fun, let's say that we think a difference of 1mm in finger lengths is biologically or clinically important
## For the experiment, assume that true differences are normal with a sd of 2mm

## Validity: in the counterfactual of no effect, I should rarely think I've seen a clear effect

ex <- experiment(n=50, meanEffect=0, sdEffect=2, reps=1000)
print(ex
	|> evaluate()
)

## Experiment is valid (as expected)

## What is our power to detect a difference of 1mm?
ex <- experiment(n=12, meanEffect=1, sdEffect=2, reps=1000)
print(ex
	|> evaluate()
)

