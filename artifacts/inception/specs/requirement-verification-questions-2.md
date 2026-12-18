# Requirement Verification Questions — Version 2 (dbt code)

## Question 1
Which dbt adapter and target should the project use?

A) dbt-redshift (matches the Redshift design)

B) dbt-postgres (for local testing only)

C) Other (please describe after [Answer]: tag below)

[Answer]: A) dbt-redshift (matches the Redshift design)

## Question 2
The design document has no column-level source schemas. How should the staging models treat the source columns?

A) Use the common columns and key fields named in specs.md, and declare each source as a dbt source with placeholder column names marked TODO

B) I will provide column lists for each source

C) Other (please describe after [Answer]: tag below)

[Answer]: A) Use the common columns and key fields named in specs.md, and declare each source as a dbt source with placeholder column names marked TODO

## Question 3
How deep should the match-flag logic go?

A) Full logic: Rx hash + NDC + NPI within plus or minus 5 days (PBM-from-BRG without NPI), setting flags on both sides

B) Skeleton only: flag columns present with simple placeholder logic and TODO comments

C) Other (please describe after [Answer]: tag below)

[Answer]: A) Full logic: Rx hash + NDC + NPI within plus or minus 5 days (PBM-from-BRG without NPI), setting flags on both sides

## Question 4
How should the Soda checks and the MWAA DAG be scoped?

A) Soda checks on Bronze, Silver and Gold (row counts, unique key, not-null); one daily DAG running dbt then Soda, with retries and failure alerts

B) Gold-only Soda checks and a simple DAG

C) Other (please describe after [Answer]: tag below)

[Answer]: A) Soda checks on Bronze, Silver and Gold (row counts, unique key, not-null); one daily DAG running dbt then Soda, with retries and failure alerts
