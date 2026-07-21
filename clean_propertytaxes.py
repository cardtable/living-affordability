import csv

INPUT_FILE  = "database/csv/PROPERTY_TAX_RATES_COUNTY_ID.csv"
OUTPUT_FILE = "database/csv/PROPERTY_TAX_RATES_COUNTY_ID_cleaned.csv"

with open(INPUT_FILE, "r", newline="", encoding="utf-8") as infile, \
     open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as outfile:

    reader = csv.DictReader(infile)
    fieldnames = reader.fieldnames
    writer = csv.DictWriter(outfile, fieldnames=fieldnames)
    writer.writeheader()

    for row in reader:
        raw_value = row["Median_Property_Taxes_Paid"]

        # Remove commas like "5,121" → "5121"
        if raw_value is not None:
            clean_value = raw_value.replace(",", "").strip()
        else:
            clean_value = ""

        # Write cleaned value back
        row["Median_Property_Taxes_Paid"] = clean_value

        writer.writerow(row)

print("✅ Cleaned file written to:", OUTPUT_FILE)
