## This is usCode
## R scripts for McMaster Bio3SA

current: target
-include target.mk
Ignore = target.mk

vim_session:
	bash -ic "vmt README.md TODO.md notes.md"

## -include makestuff/perl.def

######################################################################

Sources += $(wildcard *.md)

## avenueContent.md has header text for the Code module

######################################################################

Sources += $(wildcard *.R)

hot.Rout: hot.R

## R lecture

autopipeR = defined
R.Rout: R.R
R.final.Rout: R.final.R

######################################################################

## Data manipulation
## Downloads/ is a mirror, for things I get from elsewhere
## data/ is logically a cache for things I want to share
## post data/ things on Avenue and let them download and put into the right place

Ignore += data/
mirrors += Downloads/

data/%.csv: %.csv | data
	$(copy)
data:
	$(mkdir)

######################################################################

## https://figshare.com/articles/dataset/Portal_Project_Teaching_Database/1314459
## data/rodentData.Rout.csv:
## rodentData.Rout: rodentData.R | data

rodents.Rout: rodents.R data/rodentData.Rout.csv

## Sex ratios by plot (quasibinomial example)
rodentSex.Rout: rodentSex.R data/rodentData.Rout.csv

## complete_old from ratdat is a smaller set of rodent data
## Downloads/oldRodents.csv
data/oldRodents.csv: Downloads/oldRodents.csv
	$(copy)

## cp oldRodents.R oldRodents.final.R ##
oldRodents.Rout: oldRodents.R data/oldRodents.csv

## Not active, published this year in dplyrAsn
oldRodents.final.Rout: oldRodents.final.R data/oldRodents.csv

dplyrAsn.Rout: dplyrAsn.R data/oldRodents.csv

######################################################################

## Riparian data from Dudley lab
## data/riparianData.Rout.csv: riparianData.Rout ;
Downloads/riparianData.csv:
riparianData.Rout: riparianData.R Downloads/riparianData.csv

## cp riparian.R riparian.final.R ##
riparian.Rout: riparian.R data/riparianData.Rout.csv
riparian.final.Rout: riparian.final.R data/riparianData.Rout.csv
riparian.tmp.Rout: riparian.tmp.R data/riparianData.Rout.csv

######################################################################

## Built-in chick data as an example for classic anova
## chicks.Rout: chicks.R

######################################################################

## Fancy rounding from claude, not needed because I hadn't accumulated debt
## round.R

## okabe code, use source?
## oo.R

## Mouse activity as an example for classic t test

## mouseActivityData.Rout: mouseActivityData.R
## data/mouseActivityData.Rout.csv: mouseActivityData.R

mouseActivity.Rout: mouseActivity.R data/mouseActivityData.Rout.csv

######################################################################

## Paired t test

## https://data.mendeley.com/datasets/v396kvjf6y/3
## Downloads/bengaliDigits.xlsx
data/%.xlsx: Downloads/%.xlsx
	$(copy)

bengaliDigits.Rout: bengaliDigits.R data/bengaliDigits.xlsx

######################################################################

## Smoking example

## Downloads/fev.csv: 
## Downloaded from http://biostat.mc.vanderbilt.edu/wiki/pub/Main/DataSets/FEV.csv
## https://jse.amstat.org/datasets/fev.txt
## Downloads/fev.txt

## data/fevData.Rout.csv: fevData.R
fevData.Rout: fevData.R Downloads/fev.csv

fev.Rout: fev.R data/fevData.Rout.csv

## Quadratic fit
## fev.quad.Rout: fev.quad.R

## Multiple predictors, etc.
## fev.multi.Rout: fev.multi.R

## Extra lecture
## fev.extra.Rout: fev.extra.R fev.extra.md

## Fancier? (involves stacking)
fev.tmp.Rout: fev.tmp.R data/fevData.Rout.csv

## Smoking as a response (logistic)
smoke.Rout: smoke.R data/fevData.Rout.csv
mre.Rout: mre.R data/fevData.Rout.csv

smoke.big.Rout: smoke.big.R data/fevData.Rout.csv

## Spun version (code, output and figures in one page)
## smoke.spin.html: smoke.R
smoke.spin.html: data/fevData.Rout.csv

######################################################################

## HERE: Add banana data also, ask them about data??

######################################################################

## Penguins
## data/penguinData.Rout.csv: penguinData.R
penguinData.Rout: penguinData.R

penguins.Rout: penguins.R data/penguinData.Rout.csv

lmAsn.Rout: lmAsn.R data/penguinData.Rout.csv

classPenguins.Rout: classPenguins.R classPenguins.md

interPenguins.Rout: interPenguins.R data/penguinData.Rout.csv

## morePenguins
morePenguinsData.Rout: morePenguinsData.R Downloads/morePenguins.rds
morePenguins.Rout: morePenguinsData.R data/morePenguinsData.Rout.csv

######################################################################

## Project example
## project.Rout: project.R project.md

## Provinces
## Downloads/provinces.tsv
data/provinces.tsv: Downloads/provinces.tsv
	$(copy)

## cp provinces.R provinces.final.R
provinces.Rout: provinces.R data/provinces.tsv
provinces.final.Rout: provinces.final.R data/provinces.tsv

######################################################################

## Simulation

fishTanks.Rout: fishTanks.R

powerTest.Rout: powerTest.R

######################################################################

## Spinning: render an R script as a document (knitr::spin via rmarkdown)
## #' lines become prose; everything else is code with its output

Ignore += *.spin.html
%.spin.html: %.R
	Rscript -e 'rmarkdown::render("$<", output_file="$@", quiet=TRUE)'

######################################################################

### Makestuff

Sources += Makefile

Ignore += makestuff
msrepo = https://github.com/dushoff

Makefile: makestuff/00.stamp
makestuff/%.stamp: | makestuff
	- $(RM) makestuff/*.stamp
	cd makestuff && $(MAKE) pull
	touch $@
makestuff:
	git clone --depth 1 $(msrepo)/makestuff

-include makestuff/os.mk

-include makestuff/pipeR.mk
-include makestuff/mirror.mk

-include makestuff/git.mk
-include makestuff/visual.mk
