# File processing program

## Goal
Check sample file names, compare source and target counts, and print a load summary.

## Status
The notebook runs on the sample lists in Notebooks/01_file_processing.ipynb. A reviewer can rerun the notebook and compare the printed summary.

## Tools and inputs
Python notebook. The input is the in-notebook sample lists `files` and `files_2`. No external data file is required.

## Setup
Open Notebooks/01_file_processing.ipynb in Databricks or Jupyter.

## How to run
1. Run the function cell.
2. Run the processing cell.
3. Read the printed SUMMARY.

## Expected result
The sample run treats `.csv` files without `backup` in the name as valid. Invalid names are skipped. Count mismatches are listed as failed loads.

## Validation
The stored notebook output is:

```
SUMMARY:
Total Files: 5
Total Processed Files: 3
Total Skipped Files: 2
Total Successful Loads: 1
Total Failed Loads: 2
Failed Files: ['sales.csv', 'employee.csv']
Unique File Extensions: {'csv', 'txt'}
```

Actual result: The stored notebook output matches that summary.

## File map
| Path | What it is |
| --- | --- |
| Notebooks/01_file_processing.ipynb | File checks, count validation, and summary |

## Owner
Aman
