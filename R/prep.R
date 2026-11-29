# Build the small derived tables the story reads.
# Run from the project root:  Rscript R/prep.R
# Each derived table comes from ONE source file, because the source files are
# randomly rounded independently and their totals differ slightly.

suppressMessages({
  library(readr); library(dplyr); library(tidyr); library(stringr)
})

raw <- "data"
out <- file.path("data", "derived")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

rd <- function(f) read_csv(file.path(raw, f), show_col_types = FALSE,
                           col_types = cols(.default = "c", Count = "d"))

year_info <- function(x) {
  x |> mutate(
    year    = as.integer(str_sub(`Calendar Year`, 1, 4)),
    partial = str_detect(`Calendar Year`, "PARTIAL"),
    year_label = case_when(year == 2016 ~ "2016 (Jul-Dec)",
                           year == 2026 ~ "2026 (Jan-Sep)",
                           TRUE ~ as.character(year))
  )
}

W_SKILL  <- "W3_Work_Occupations_by_Decision_Type_and_Nationality_and_Occupation_Skill_Level_and_Occupation.csv"
W_REGION <- "W3_Work_Occupations_by_Decision_Type_and_Occupation_and_Nationality_and_Region.csv"
W_JOB    <- "W3_Work_Occupations_by_Decision_Type_and_Occupation_and_Region_and_Received_Job_Offer_.csv"
W_LMC    <- "W3_Work_Occupations_by_Decision_Type_and_Occupation_and_Nationality_and_Labour_Market_Check.csv"
R_GROUP  <- "R4_Residence_Occupations_by_Decision_Type_and_Nationality_and_Occupation_Major_Group_and_Occupation_Submajor_Group.csv"
REF      <- "Reference_Nationality_World_Region.csv"

ws  <- rd(W_SKILL) |> year_info()
ref <- read_csv(file.path(raw, REF), show_col_types = FALSE)
NR  <- "(not recorded)"

# 1. Volume and decline rate (skill-level file) ------------------------------
volume <- ws |>
  count(year, year_label, partial, decision = `Decision Type`, wt = Count) |>
  pivot_wider(names_from = decision, values_from = n) |>
  mutate(total = Approved + Declined, decline_rate = Declined / total)
write_csv(volume, file.path(out, "volume.csv"))

# 2. Skill mix of approved decisions with an occupation recorded --------------
skill <- ws |>
  filter(`Decision Type` == "Approved", `Occupation Skill Level` != NR) |>
  count(year, year_label, partial, skill = `Occupation Skill Level`, wt = Count) |>
  group_by(year) |> mutate(share = n / sum(n)) |> ungroup()
write_csv(skill, file.path(out, "skill_mix.csv"))

# 3. Occupation trajectories (approved) ---------------------------------------
occ <- ws |>
  filter(`Decision Type` == "Approved", Occupation != NR) |>
  count(year, year_label, partial, occupation = Occupation,
        skill = `Occupation Skill Level`, wt = Count)
write_csv(occ, file.path(out, "occupation_by_year.csv"))

# 4. Nationality and world region ----------------------------------------------
nat <- ws |>
  count(year, year_label, partial, nationality = Nationality, wt = Count) |>
  group_by(year) |> mutate(share = n / sum(n)) |> ungroup()
write_csv(nat, file.path(out, "nationality_by_year.csv"))

wreg <- ws |>
  left_join(ref, by = "Nationality") |>
  count(year, year_label, partial, world_region = `World Region`,
        decision = `Decision Type`, wt = Count) |>
  pivot_wider(names_from = decision, values_from = n, values_fill = 0) |>
  mutate(total = Approved + Declined, decline_rate = Declined / total)
write_csv(wreg, file.path(out, "world_region_by_year.csv"))

# 5. Region (region file; "Unknown" kept so shares can be stated both ways) ---
wr <- rd(W_REGION) |> year_info()
region <- wr |> count(year, year_label, partial, region = Region, wt = Count)
write_csv(region, file.path(out, "region_by_year.csv"))

# 6. Job offer (job-offer file) -------------------------------------------------
job <- rd(W_JOB) |> year_info() |>
  count(year, year_label, partial, job_offer = `Received Job Offer?`, wt = Count) |>
  group_by(year) |> mutate(share = n / sum(n)) |> ungroup()
write_csv(job, file.path(out, "job_offer_by_year.csv"))

# 7. Labour market check (LMC file) --------------------------------------------
wl <- rd(W_LMC) |> year_info()
lmc <- wl |> count(year, year_label, partial, lmc = `Labour Market Check`, wt = Count)
write_csv(lmc, file.path(out, "lmc_by_year.csv"))

# 8. Data completeness: share "not recorded" / "Unknown" by year ---------------
completeness <- bind_rows(
  ws |> group_by(year, year_label, partial) |>
    summarise(missing = sum(Count[Occupation == NR]), total = sum(Count), .groups = "drop") |>
    mutate(field = "Occupation"),
  wr |> group_by(year, year_label, partial) |>
    summarise(missing = sum(Count[Region == "Unknown"]), total = sum(Count), .groups = "drop") |>
    mutate(field = "Region"),
  wl |> group_by(year, year_label, partial) |>
    summarise(missing = sum(Count[`Labour Market Check` == NR]), total = sum(Count), .groups = "drop") |>
    mutate(field = "Labour market check")
) |> mutate(share_missing = missing / total)
write_csv(completeness, file.path(out, "completeness.csv"))

# 9. Residence decisions (R4 major-group file, as in metrics.yaml) -------------
res <- rd(R_GROUP) |> year_info() |>
  count(year, year_label, partial, decision = `Decision Type`, wt = Count) |>
  pivot_wider(names_from = decision, values_from = n, values_fill = 0) |>
  mutate(total = Approved + Declined, approval_rate = Approved / total)
write_csv(res, file.path(out, "residence_by_year.csv"))

# 10. Cross-file check: yearly totals in every W3 file -------------------------
w3_files <- list.files(raw, pattern = "^W3_.*csv$")
xcheck <- bind_rows(lapply(w3_files, function(f)
  rd(f) |> year_info() |> count(year, wt = Count) |> mutate(file = f)))
write_csv(xcheck, file.path(out, "crossfile_totals.csv"))

message("Derived tables written to ", out)
