# Data Wrangling Log

All data preparation decisions were approved by the student.

| Step | Action | Reason | Rows_before | Rows_after | Script | Rows_removed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Filter for hip-hop | Match the research population | 114000 | 1000 | scripts/03_clean.R | 113000 |
| 2 | Remove duplicate track IDs | Avoid counting identical tracks more than once |   1000 |  991 | scripts/03_clean.R |      9 |
| 3 | Check missing values | No missing or blank values identified |    991 |  991 | scripts/03_clean.R |      0 |
| 4 | Retain zero popularity scores | Zero is a valid popularity score |    991 |  991 | scripts/03_clean.R |      0 |
| 5 | Retain instrumentalness | Avoid incorrectly excluding tracks with vocals |    991 |  991 | scripts/03_clean.R |      0 |
| 6 | Remove original row index | Row index is not a musical characteristic |    991 |  991 | scripts/03_clean.R |      0 |
| 7 | Create duration in minutes | Make song duration easier to interpret |    991 |  991 | scripts/03_clean.R |      0 |
| 8 | Create binary popularity variable | Create median-based classification target |    991 |  991 | scripts/03_clean.R |      0 |
