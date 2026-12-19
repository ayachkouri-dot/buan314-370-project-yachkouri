# Hip-Hop Dataset Codebook

| Variable | Description | Type | Units | Allowed_values | Missing_percent | Raw_column | Transformation | Notes | Observed_values | Definition_source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| track_id | Unique Spotify track identifier | Identifier | None | Unique text | 0 | track_id | None |  | 991 unique values | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| artists | Performing artists | Categorical | None | Text | 0 | artists | None |  | 414 unique values | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| album_name | Name of the album | Categorical | None | Text | 0 | album_name | None |  | 569 unique values | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| track_name | Name of the track | Categorical | None | Text | 0 | track_name | None |  | 730 unique values | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| popularity | Spotify popularity score | Numeric | Points | 0 to 100 | 0 | popularity | None | Numeric prediction target; zero scores retained | 0 to 99 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| duration_ms | Track duration | Numeric | Milliseconds | Greater than 0 | 0 | duration_ms | None |  | 45055 to 620320 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| explicit | Whether the track contains explicit content | Binary | None | True or False | 0 | explicit | None |  | False, True | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| danceability | Suitability of the track for dancing | Numeric | Index | 0 to 1 | 0 | danceability | None |  | 0.329 to 0.964 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| energy | Perceived intensity and activity | Numeric | Index | 0 to 1 | 0 | energy | None |  | 0.298 to 0.994 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| key | Estimated musical key | Categorical | Pitch class | -1 to 11 | 0 | key | None | Pitch class encoding; -1 indicates no detected key | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| loudness | Overall track loudness | Numeric | Decibels | Typically -60 to 0 | 0 | loudness | None |  | -15.918 to -0.079 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| mode | Major or minor musical mode | Binary | None | 0 or 1 | 0 | mode | None | 0 = minor; 1 = major | 0, 1 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| speechiness | Presence of spoken words | Numeric | Index | 0 to 1 | 0 | speechiness | None |  | 0.0241 to 0.621 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| acousticness | Confidence that a track is acoustic | Numeric | Index | 0 to 1 | 0 | acousticness | None |  | 2e-04 to 0.857 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| instrumentalness | Likelihood of absence of vocals | Numeric | Index | 0 to 1 | 0 | instrumentalness | None | No instrumentalness cutoff applied | 0 to 0.912 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| liveness | Likelihood of a live audience | Numeric | Index | 0 to 1 | 0 | liveness | None |  | 0.0226 to 0.922 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| valence | Musical positivity | Numeric | Index | 0 to 1 | 0 | valence | None |  | 0.0372 to 0.965 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| tempo | Estimated musical tempo | Numeric | Beats per minute | Greater than 0 | 0 | tempo | None |  | 62.995 to 214.016 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| time_signature | Estimated musical time signature | Categorical | Beats per measure | Documented range 3 to 7 | 0 | time_signature | None | 11 tracks contain code 1, outside documented range. Meaning of code 1 is uncertain. Original values and all tracks retained. Excluded from regression models. Decision approved by student. | 1, 3, 4, 5 | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| track_genre | Genre assigned to the track | Categorical | None | hip-hop | 0 | track_genre | Filtered to hip-hop |  | hip-hop | https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset |
| duration_minutes | Track duration in minutes | Numeric | Minutes | Greater than 0 | 0 | duration_ms | duration_ms divided by 60000 |  | 0.7509 to 10.3387 | Researcher-defined in scripts/03_clean.R |
| high_popularity | Median-based popularity classification | Binary | None | 0 or 1 | 0 | popularity | 1 if popularity is at least 58; otherwise 0 | Binary prediction target | 0, 1 | Researcher-defined in scripts/03_clean.R |
