# Trade Reconciliation System

## Project Overview
This is a personal SQL-based project developed using MySQL to identify and analyze differences between internal trade records and custodian trade records.

## Technologies Used
- MySQL
- SQL
- Microsoft Excel
- VBA

## Project Objectives
- Compare internal and custodian trade records.
- Identify missing trades.
- Detect quantity and price mismatches.
- Handle duplicate and missing records.
- Generate reconciliation reports.

## Key SQL Concepts
- SELECT and filtering
- Aggregate functions
- JOIN operations
- CASE statements
- Views
- Data cleaning and validation

## Project Workflow
1. Imported internal and custodian trade datasets.
2. Loaded raw records into staging tables.
3. Cleaned duplicate and incomplete records.
4. Created clean trade tables.
5. Compared both datasets using SQL joins.
6. Identified reconciliation breaks.
7. Analyzed mismatches using Excel reports.

## Project Outcome
Identified missing trades, quantity differences, and price mismatches between the two datasets and summarized the reconciliation breaks using Excel.

## Project Screenshots

### Reconciliation Break Summary
<img src="output_screenshots/02_Break_Summary.png" width="500">

### Age Bucket Analysis
<img src="output_screenshots/03_Age_Bucket_Analysis.png" width="500">

## Note
This is a personal learning project using sample datasets.
