# Run the whole analysis, from raw data to the manuscript draft.
# Run from the project root: source("analysis/run.R")

devtools::load_all()

# 1. Download the raw data into data-raw/
download_data(
  url  = "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv",
  path = "data-raw/Round_Goby.csv"
)


# 2. Clean the occurrences
occ <- clean_occurrences("data-raw/Round_Goby.csv")


# 3. Analyse


# 4. Plot, and save the figure to outputs/


# 5. Render the manuscript draft
