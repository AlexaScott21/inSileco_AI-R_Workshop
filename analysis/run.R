# Run the whole analysis, from raw data to the manuscript draft.
# Run from the project root: source("analysis/run.R")

devtools::load_all()

# 1. Download the raw data into data-raw/
download_data(
  url  = "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv",
  path = "data-raw/Round_Goby.csv"
)


# 2. Clean the occurrences
# Read every column as text, so codes such as key and hybas_id stay text;
# clean_occurrences() converts the coordinates to numbers.
occurrences <- readr::read_csv(
  "data-raw/Round_Goby.csv",
  col_types = readr::cols(.default = readr::col_character()),
  progress = FALSE
)
occ <- clean_occurrences(
  occurrences,
  exclude_status = c("failed", "extirpated", "eradicated")
)


# 3. Analyse
# Count the records by year, status, and record type.
records <- summarise_records(occ)
dir.create("outputs", showWarnings = FALSE)
readr::write_csv(records, "outputs/records.csv")


# 4. Plot, and save the figure to outputs/


# 5. Render the manuscript draft
