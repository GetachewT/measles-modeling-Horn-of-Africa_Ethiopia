# Run once to install the packages used by this project.
# Afterwards, record the exact versions with renv (see README):
#   renv::init()      # first time only
#   renv::snapshot()  # after installing/updating packages

pkgs <- c("deSolve", "yaml", "here", "ggplot2", "testthat", "renv", "knitr", "rmarkdown")
missing <- pkgs[!pkgs %in% rownames(installed.packages())]
if (length(missing)) install.packages(missing)
message("All required packages are installed.")
