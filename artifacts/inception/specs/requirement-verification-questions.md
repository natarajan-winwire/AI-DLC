# Requirements Clarification Questions

The attached solution design is detailed. These questions only cover what is needed to produce the architecture diagram.

## Question 1
What should the architecture diagram show?

A) The data platform pipeline only (Raw S3, Fivetran, Redshift layers, dbt, Soda, MWAA, Tableau and Census)

B) The pipeline plus the Consolidated Claims logical data model (five sources, keys, flags)

C) The pipeline plus deployment and security view (networking, IAM, encryption, monitoring and alerting)

D) Other (please describe after [Answer]: tag below)

[Answer]: B) The pipeline plus the Consolidated Claims logical data model (five sources, keys, flags)

## Question 2
The document marks failure handling/alerts and data retention as "to confirm". How should the architecture treat them?

A) Show them as open items on the diagram, with no assumptions

B) Propose a default (retry and alert through MWAA and Soda, rolling retention window) and flag it as an assumption

C) Leave them out of the diagram

D) Other (please describe after [Answer]: tag below)

[Answer]: B) Propose a default (retry and alert through MWAA and Soda, rolling retention window) and flag it as an assumption

## Question 3
Which diagram format do you prefer?

A) Mermaid diagram in markdown

B) ASCII diagram in markdown

C) Both Mermaid and ASCII

D) Other (please describe after [Answer]: tag below)

[Answer]: C) Both Mermaid and ASCII
