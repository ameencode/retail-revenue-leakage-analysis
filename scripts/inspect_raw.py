import pandas as pd

file_path = "data/raw/online_retail_II.xlsx"

print("Reading the Excel file... this can take a minute or two.")
sheets = pd.read_excel(file_path, sheet_name=None)

for sheet_name, table in sheets.items():
    print(f"Sheet: {sheet_name} | Rows: {table.shape[0]} | Columns: {table.shape[1]}")

first_table = sheets["Year 2009-2010"]

print()
print("First 5 rows:")
print(first_table.head())

print()
print("Column types:")
print(first_table.dtypes)