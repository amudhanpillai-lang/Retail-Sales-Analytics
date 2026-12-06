# Data Cleaning Log

## Dataset
Superstore Retail Transactions

## Source
Original CSV dataset stored in data/raw/.

## Cleaning Objective
Prepare the retail transaction dataset for exploratory analysis, PostgreSQL storage, SQL analysis, and Power BI dashboard development.

## Cleaning Operations

### 1. Original Data Preservation
The original dataset was retained without modification. All cleaning operations were performed on a working copy.

### 2. Column Standardization
Column names were converted into lowercase snake_case format to improve consistency and compatibility with Python and SQL.

### 3. Text Standardization
Leading and trailing spaces were removed from text fields. Empty strings were converted into missing values.

### 4. Data Type Conversion
Date fields were converted into datetime format.

Numerical columns including sales, quantity, discount, and profit were converted into numerical data types.

Identifiers were treated as identifiers rather than numerical measures.

### 5. Missing Values
Missing values were investigated.

Postal code missing values were retained where the remaining transaction information was usable.

Missing values in critical analytical columns were investigated rather than blindly removed.

### 6. Duplicate Records
Exact duplicate records were identified and removed where appropriate.

Repeated order IDs were retained because an order can contain multiple product line items.

### 7. Numerical Validation
Sales, quantity, discount, and profit were investigated for suspicious or invalid values.

Negative profits were retained because they represent legitimate business losses.

### 8. Date Validation
Order dates and ship dates were converted to datetime format.

Shipping duration was calculated for analytical purposes.

Date inconsistencies were flagged for investigation.

### 9. Outlier Analysis
The IQR method was used to identify potentially unusual numerical observations.

Outliers were retained unless they were proven to be invalid records.

### 10. Export
The final cleaned dataset was exported to:

data/cleaned/superstore_cleaned.csv

## Validation

The cleaned dataset was checked for:

- Correct data types
- Remaining missing values
- Remaining exact duplicates
- Numerical consistency
- Date consistency
- Dataset dimensions

## Data Cleaning Principles

- Preserve valid business records.
- Never remove data blindly.
- Distinguish missing information from invalid information.
- Retain legitimate negative profits.
- Document all transformations.
- Maintain reproducibility.