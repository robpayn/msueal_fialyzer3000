# Clean the global environment to avoid bugs caused by manual artifacts
rm(list = ls())

# Create an environment for collecting input data needed by code embedded
#   in the compiled Rmarkdown
input <- new.env()


# Analyst ####

# Name of the analyst responsible for the run

input$analyst <- "Aneliya Cox"


# Notes ####

# Specify the run notes file and path
# If run notes should not appear in the report, specify the run_notes_file
#   variable to a NULL value or do not create that variable
# If a run notes file is provided, the contents of the specified text file 
#   will be inserted as markdown into the report. An error message will
#   appear in the report if the file does not exist.

input$run_notes_path <- NULL
# input$run_notes_path <- "../01_input/run_notes.md"


# Instrument and output file info ####

# Name and extension of the FIA file to be read 
#   from the pipeline input directory

input$instrument_file <- "250924_LTREB"
input$instrument_file_ext <- "csv"

# Run name to be used when constructing the names for product files

input$run_name <- "250924"


# Uncertainty ####

# This code currently requires the analyst to manually assign the reported
#   detection limits and uncertainties.
# The following code creates a character string that can be read as tabular
#   data into a data frame. The white space separates columns in the table
#   and the \n is a control character specifying a new row in the table.
# The list of analytes from the run will be extracted from this table.

table <- paste0(
  "analyte             det_limit              uncertainty      \n",
  "NO2                 0.1                    0.1              \n",
  "NH3                 0.1                    0.1              \n",
  "PO4                 0.1                    0.1              \n"
)
con <- textConnection(object = table)
input$qaqc_summary <- read.table(
  file = con,
  header = TRUE
)
close(con)
input$analytes <- input$qaqc_summary$analyte


# Calibration

# Table of IDs and known analyte concentrations of calibration standards.
# The following code creates a character string that can be read as tabular
#   data into a data frame. The white space separates columns in the table
#   and the \n is a control character specifying a new row in the table.

table <- paste0(
  "id                 analyte         value           \n",
  "Cal_Blank          NO2             0               \n",
  "Cal_1ppb           NO2             1               \n",
  "Cal_2ppb           NO2             2               \n",
  "Cal_5ppb           NO2             5               \n",
  "Cal_10ppb          NO2             10              \n",
  "Cal_50ppb          NO2             50              \n",
  "Cal_100ppb         NO2             100             \n",
  "Cal_200ppb         NO2             200             \n",
  "Cal_Blank          NH3             0               \n",
  "Cal_1ppb           NH3             1               \n",
  "Cal_2ppb           NH3             2               \n",
  "Cal_5ppb           NH3             5               \n",
  "Cal_10ppb          NH3             10              \n",
  "Cal_50ppb          NH3             50              \n",
  "Cal_100ppb         NH3             100             \n",
  "Cal_200ppb         NH3             200             \n",
  "Cal_Blank          PO4             0               \n",
  "Cal_1ppb           PO4             1               \n",
  "Cal_2ppb           PO4             2               \n",
  "Cal_5ppb           PO4             5               \n",
  "Cal_10ppb          PO4             10              \n",
  "Cal_50ppb          PO4             50              \n",
  "Cal_100ppb         PO4             100             \n",
  "Cal_200ppb         PO4             200             \n"
)
con <- textConnection(object = table)
input$calib_std <- read.table(
  file = con,
  header = TRUE
)
close(con)


# Blanks ####

# Provide the prefixes for blanks
# If this input is not provided, a summary of blanks will not be included
#   in the report.

input$blank_prefix <- c("MQ")
input$blank_uncert <- "MQ"


# Check standards ####

# Table of IDs and consensus concentrations of check standards
# The following code creates a character string that can be read as tabular
#   data into a data frame. The white space separates columns in the table
#   and the \n is a control character specifying a new row in the table.

table <- paste0(
  "id                analyte          value         \n",
  "'low QC'          NO2              6             \n",
  "'low QC'          NH3              6             \n",
  "'low QC'          PO4              3             \n",
  "'high QC'         NO2              71            \n",
  "'high QC'         NH3              67            \n",
  "'high QC'         PO4              60            \n"
)
con <- textConnection(object = table)
input$check_std <- read.table(
  file = con,
  header = TRUE
)
close(con)


# Duplicates ####

# Define the codes indicating duplicate samples for QAQC
#   If this input is not provided, no report on QAQC duplicates will be
#   provided.
# The code indicated duplicates can be appended at the beginning or end of
#   the sample ID. If it is at the beginning then the duplicate location
#   should be "prefix". If it is at the end then the duplicate location
#   should be "suffix". Note the finding duplicates will only work if the
#   rest of the sample ID other than the prefix or suffix is exactly the
#   same as the sample ID of the first record.

input$dup_code <- c("rep")
input$dup_location <- "suffix"


# Lab codes ####

# Any additional lab codes should be specified here to differentiate lab
#   QAQC data from investigator data.
# Note this code will have no effect on the filtering of investigator data
#   if an investigator prefix is provided below.

# input$lab_codes <- NULL
input$lab_codes <- c("Stabilizing", "wash")

# If a consistent prefix is used for investigator data,
#   it can be specified here and will be used to differentiate
#   the table rows saved to the investigator data file.
# Setting this to NULL will result in the investigator data being filtered
#   by process of elimination assuming that investigator data records are
#   those that are not calibrations, blanks, check standards, or records 
#   specified by lab codes 

input$inv_prefix <- NULL
# input$inv_prefix <- "Site_"


# Pipeline ####

# Define the pipeline directory names

input$path_input <- "../01_input"
input$path_protocol <- "../02_protocol"
input$path_incremental <- "../03_incremental"
if (!dir.exists(paths = input$path_incremental)) {
  dir.create(path = input$path_incremental)
}
input$path_product <- "../04_product"
if (!dir.exists(paths = input$path_product)) {
  dir.create(path = input$path_product)
}


# Time zone ####

# Define the time zone code and label

input$tz_code <- "America/Denver"
input$tz_label <- "US Mountain Time"


# QAQC flag function ####

# Description:
#   Function that will be applied to the qaqc summary table
#   to determine the QAQC flag of a given investigator data point
#
# Arguments:
#   qaqc_summary
#     The qaqc summary data frame with the data necessary for determining the
#     QAQC flag
#   analyte
#     The character string designating the analyte for which the QAQC flag
#     should be determined
#   value
#     The numerical concentration for the analyte that should be 
#     assessed for designating a QAQC flag
#
# Returns:
#   The character sting designating the QAQC flag based on the 
#     provided information

input$getQAQCFlag <- function(qaqc_summary, analyte, value) {
  
  if (value > qaqc_summary[analyte, "upper_cal"]) {
    return("aql")
  } else if (value > qaqc_summary[analyte, "lower_cal"]) {
    return("ok")
  } else if (value > qaqc_summary[analyte, "det_limit"]) {
    return("bql")
  } else {
    return("bdl")
  } 
  
}


# Uncertainty function ####

# Description:
#   Function that will be applied to the qaqc summary table
#   to determine the relative uncertainty of a given investigator data point
#
# Arguments:
#   qaqc_summary
#     The qaqc summary data frame with the data necessary for determining the
#     uncertainty
#   analyte
#     The character string designating the analyte for which the uncertainty
#     should be determined
#   value
#     The numerical concentration for the analyte that should be 
#     assessed for uncertainty
#   flag
#     The character string qaqc flag for determining the uncertainty
#
# Returns:
#   The numeric value of the uncertainty in analyte concentration based on the 
#     provided information

input$getUncertainty <- function(qaqc_summary, analyte, value, flag) {
  
  if (flag == "ok") {
    return(value * qaqc_summary[analyte, "uncertainty"])
  } else if (flag == "bdl") {
    return(qaqc_summary[analyte, "det_limit"])
  } else {
    return(2 * value * qaqc_summary[analyte, "uncertainty"])
  }
  
}


# Save the input ####

# Save the input that configures the operation of the code in the Rmarkdown

saveRDS(
  object = input, 
  file = paste0(input$path_incremental, "/input.RData")
)


# Render report ####

# Render the QAQC report to the product directory

rmarkdown::render(
  input = "./run_qaqc.Rmd",
  output_format = rmarkdown::html_document(
    toc = TRUE,
    toc_depth = 3,
    toc_float = list(
      collapsed = TRUE,
      print = FALSE
    ),
    theme = "simplex"
  ),
  output_file = paste0(
    input$path_product, "/",
    input$run_name, "_qaqc_report"
  ),
  knit_root_dir = getwd()
)
