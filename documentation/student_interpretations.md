# Student interpretations

## summary
In this project, I was tasked with building predictive models to try to help answer the following business problem: understanding which musical characteristics are associated with hip-hop popularity to inform production and recording decisions. Two AI assistants and I used 991 unique hip-hop songs from the Spotify Tracks Dataset to construct these models. Our main findings were that explicit status (-0.303), acousticness (+0.277), and danceability (-0.276) had the strongest correlations with popularity among the characteristics examined. Model 1 explained 17.4% of the variation in popularity scores, with an RMSE of 29.54 points. Model 2 achieved 66.7% classification accuracy compared with a 51.3% baseline. I would recommend that artists and A&Rs consider our findings but not rely entirely on the models during the creative process until the dataset and models themselves are improved.

## model1_slopes
1. Explicit status: Holding all other predictors constant, if a song is explicit it has a predicted change in popularity of -14.82 points compared to a song not marked explicit.
2. Acousticness: Holding all other predictors constant, adding 0.1 to the level of acousticness of a song results in a predicted popularity change of +3.41 points.
3. Danceability: Holding all other predictors constant, adding 0.1 to the level of danceability of a song results in a predicted popularity change of -4.55 points.
4. Duration: Holding all other predictors constant, increasing a song's duration by 1 minute results in a predicted popularity change of +0.11 points.
5. Musical mode: Holding all other predictors constant, changing a song's mode from minor to major results in a predicted popularity change of -1.74 points.
6. Energy: Holding all other predictors constant, adding 0.1 to the level of energy of a song results in a predicted popularity change of +1.32 points.

## model2_slopes
1. Holding all other predictors constant, changing a song that is not marked explicit to explicit results in a 24.6 percentage point decrease in the predicted probability of the song achieving a popularity score of 58 or higher.
2. Holding all other predictors constant, increasing a song's acousticness level by 0.1 results in a 3.7 percentage point increase in the predicted probability of the song achieving a popularity score of 58 or higher.
3. Holding all other predictors constant, increasing a song's danceability by 0.1 results in a 6.5 percentage point decrease in the predicted probability of the song achieving a popularity score of 58 or higher.
4. Holding all other predictors constant, increasing a song's duration by 1 minute results in a 1.7 percentage point increase in the predicted probability of the song achieving a popularity score of 58 or higher.
5. Holding all other predictors constant, changing a song's musical mode from minor to major results in a 6.6 percentage point decrease in the predicted probability of the song achieving a popularity score of 58 or higher.
6. Holding all other predictors constant, increasing a song's energy by 0.1 results in a 1.0 percentage point increase in the predicted probability of the song achieving a popularity score of 58 or higher.

## model_reading
The R² and RMSE in Model 1 tell us that our six musical characteristics explain 17.4% of the variation in popularity scores, and that our model has a typical prediction error of roughly 29.54 popularity points on a scale of 0–100. My interpretation of this is that using the given characteristics, our model is not very effective at explaining differences in popularity scores based on musical characteristics, and that our model is not very accurate when predicting popularity scores on a scale of 0–100.

Our model having a classification accuracy of 66.7% compared to the baseline accuracy of 51.3% shows an improvement of 15.4 percentage points. This means that 66.7% of the time, using the predictors, our model correctly classified a song in our dataset as being below or at or above the median. I think having a model accuracy of 66.7% is something that might make this model attractive to artists and A&Rs, but not necessarily a must-have in the artistic process.

A song that was more acoustic, less danceable, and non-explicit had the highest predicted popularity score (49.7) and highest probability of reaching a score of 58 or higher (69.5%) compared to a typical explicit and a typical non-explicit song. This supports my earlier findings of relatively stronger correlations between increased acousticness, lower danceability, non-explicit classification, and higher popularity scores.

We used 991 songs to develop our models and then used the same 991 songs to evaluate their accuracy.

## findings
As an A&R, using the information provided by this model, I would recommend that the artist consider making their lyrics non-explicit, selecting instrumentals with more of an acoustic quality when choosing the instrumental, and not worrying about focusing on danceability. I would also consider experimenting with less vocal processing, although vocal processing itself was not directly measured in our dataset.

However, I would also say that explicit lyrics can be removed after the recording process, so unless the premise of the song is inherently explicit, I wouldn't necessarily steer them away from their instincts during the artistic process. I would also say that until the model becomes more comprehensive and is fed more data, it's not a make-or-break decision to stray from its findings.

## limitations
There are a couple of noticeable limitations in our model. Firstly, we haven't tested the model on new songs. We used 991 songs to develop our models and then used the same 991 songs to evaluate their accuracy, and the prediction error for the same data we built the model on being high definitely raises concerns regarding the effectiveness of the model. Secondly, we could not account for other important characteristics. The dataset did not provide important factors such as marketing spending and the size of the artist's existing audience. Because, in my opinion, the musical characteristic ratings alone are not sufficient to explain popularity, these are very important factors. Thirdly, association also does not mean causation, and just because acoustic songs tended to be more popular doesn't mean making a song more acoustic will necessarily make it more successful.

There are also several data limitations. Firstly, we don't know exactly when the data was collected, and musical trends and popularity scores change over time, meaning our findings might not reflect today's hip-hop genre. The 991 songs are not definitively representative of all hip-hop songs on Spotify, and we don't know how the publisher selected the songs, which could introduce selection bias.

Our findings were also sensitive to whether zero-popularity songs were included. A total of 283 songs had a score of 0. The popularity gap between explicit songs and songs not marked explicit was originally 21.16 points, but when we excluded zero scores, that gap fell to 4.87 points.

Also, the linear probability model predicted probabilities above 100% for four tracks, and we cannot actually say that something has a greater than 100% chance of happening. This is a limitation of linear regression being used to predict probabilities.

Songs not marked explicit might also have included songs whose explicit status is unknown, meaning it is quite possible that the category of songs not marked explicit could have included explicit songs.

The biggest data limitation in my eyes is that it is also not clear which characteristics of a completed song came from the instrumental itself or the artist's vocals. This matters because our prescriptive problem assumes the instrumental is predetermined, and the only thing we have the power to change is the vocals.

## next_steps
Having finished the model and seeing the results, here is how I would improve it:

1. Incorporating actual song stream counts to help determine the validity of the popularity score.
2. Incorporating the song's respective artist's monthly listeners at the time of recording.
3. Incorporating a verified binary yes-or-no value for instrumentalness, rather than relying solely on a measurement, so we can actually know definitively if a song is an instrumental or not.
4. Possibly finding the marketing campaign expenditure for the songs, although I suspect this information would not be easily accessible.
5. Either raising the threshold for the designation of "popular" or adding another metric of whether or not a song will be a "hit" with extreme popularity, because I believe that to be the goal of artists and A&Rs.

I would use only some of the songs to develop the model and then use the remaining songs to test it, so that I could better evaluate its predictive accuracy on songs it hasn't seen before. I would also increase the popularity score threshold that I was targeting to better reflect what artists and A&Rs would consider a commercially successful song.

## prescriptive_data
If I was designing a new dataset specifically for recording artists, I would collect more data from both popular and less popular songs, such as classifications of vocal timbre, classifications of cadence, the amount of noticeable vocal effects (such as reverb and distortion), and assign a catchiness level to choruses. I would measure these characteristics separately from the instrumental so that artists could make more informed vocal decisions even if the instrumental was predetermined.

## ai_statement
The two AI assistants I used were ChatGPT and Claude Code. During the process, ChatGPT was extremely helpful in the conceptual formation of the model as well as the cleaning process and strategy. Claude Code helped with both predictive models and managed the GitHub repository, built the reports and replication package, and completed the later R work at a much faster pace than ChatGPT, mainly because of its ability to work directly inside the project folder and execute scripts. I myself selected the research topic, approved and formulated cleaning and objective decisions, provided expectations, interpreted results and suggested improvements, and independently verified two statistics in Excel. I also had to review outputs of both assistants and help ChatGPT refrain from looping its workflow, as well as question some of the AI's recommendations and correct issues throughout the project. The AI interactions are documented in the project's prompt log.
