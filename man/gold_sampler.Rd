\name{gold_sampler}
\alias{gold_sampler}
\title{Minimum gold-standard size calculator}
\usage{
gold_sampler(p, h, a = 0.9, min_class = 30, z = 1.96)
}
\arguments{
\item{p}{expected base rate of the positive class}
\item{h}{target CI half-width}
\item{a}{expected within-class agreement rate (conservative default 0.9)}
\item{min_class}{per-class floor}
\item{z}{critical value}
}
\value{
List with mode_A_n (natural-sampling total), the statistical and floor
components, and mode_B_per_class (stratified per-class count).
}
\description{
Two sampling modes: natural (estimating prevalence or overall agreement) and
stratified (within-class statistic precision, independent of base rate).
}
\examples{
gold_sampler(p = 0.078, h = 0.03)
}
