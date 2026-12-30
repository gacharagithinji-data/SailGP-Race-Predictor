# %% [markdown]
# ### Block 1: Connecting to SSMS & Ingest Feature View

# %%
import pyodbc
import pandas as pd

# Establish a connection to the SQL Server database
conn = pyodbc.connect(
    'Driver={SQL Server};'
    'Server=.\\SQLEXPRESS;'
    'Database=SailGP;'
    'Trusted_Connection=yes;'
)

# Execute a SQL query to retrieve data from the FeatureView table
query = "Select * From dbo.v_ModelTrainingFeatures"
df = pd.read_sql(query, conn)

# Display the first few rows of the DataFrame
df.head()  


# ===========================================================


# %% [markdown]
# ### Block 2: Production Feature Selection & Data Preprocessing

# %%
from sklearn.model_selection import GroupShuffleSplit
# 1. Drop rows with NULL values (first event rows with no historical data)
df_cleaned = df.dropna(subset=['Rolling_Avg_Finish_Last5', 'Historical_Venue_Avg_Finish']).copy()

# 2. Define Input Features (X)
feature_columns = [
    'Rolling_Avg_Finish_Last5',
    'Historical_Venue_Avg_Finish',
    'Recent_Podiums_Last5',
    'AvgWindSpeedKnots',
    'WaterType_Encoded' ]

X = df_cleaned[feature_columns]

# 3. Define Target Variable (y)
y = df_cleaned['Target_Actual_Finish'] 

# 4. Display summary verification of the input features and target variable
print("--- Full Production Data Split Success ---")
print(f"Total historical entries available for model training: {X.shape[0]}")
print(f"Features configured for learning: {list(X.columns)}")
X.head()

# 5.Identify which rows belong to which unique event fleet race
# Group by EventID and RaceNumber to isolate each individual fleet race
df_cleaned['RaceGroupID'] = df_cleaned.groupby(['EventID', 'RaceNumber']).ngroup()

# Sort the dataset by group ID so all boats in the same race are together
df_sorted = df_cleaned.sort_values(by='RaceGroupID').copy()

# Re-extract the input features and target variable after sorting
X_sorted = df_sorted[feature_columns]
y_sorted = df_sorted['Target_Actual_Finish']

# 6. Calculate the group sizes (how many boats in each race) for LightGBM ranking
race_groups = df_sorted.groupby('RaceGroupID').size().values

# 7. Perform a GroupShuffleSplit (80% train, 20% test)
gss = GroupShuffleSplit(n_splits=1, test_size=0.2, random_state=42)
train_index, test_index = next(gss.split(X_sorted, y_sorted, groups=df_sorted['RaceGroupID']))

X_train, X_test = X_sorted.iloc[train_index], X_sorted.iloc[test_index]
y_train, y_test = y_sorted.iloc[train_index], y_sorted.iloc[test_index]

# 8. Calculate the precise group arrays required for LightGBM ranking for both training and testing sets
train_groups = df_sorted.iloc[train_index].groupby('RaceGroupID').size().values
test_groups = df_sorted.iloc[test_index].groupby('RaceGroupID').size().values

print("--- Production Train/Test Split Complete ---")
print(f"Training set size: {X_train.shape[0]} rows, Testing set size: {X_test.shape[0]} rows")

# ===========================================================


# %% [markdown]
# ### Block 3: Training the LightGBM Ranking Model

# %%
import lightgbm as lgb
from sklearn.model_selection import train_test_split

# 1. Initialize the LightGBM Ranker using the LambdaMART framework
lgb_ranker = lgb.LGBMRanker(
    objective='lambdarank',
    metric='ndcg',          # Normalized Discounted Cumulative Gain for ranking evaluation
    boosting_type='gbdt',
    n_estimators=100,
    learning_rate=0.05,
    random_state=42       
)

# 2. Train the model by explicitly providing the group sizes to the fit method
print("--- Training the ranking intelligence engine ---")
lgb_ranker.fit(
    X=X_train,
    y=y_train,
    group=train_groups,
    eval_set=[(X_test, y_test)],
    eval_group=[test_groups]
)

# 3. Pull and display accuracy report
print("\n =================================")
print(" MODEL RANKING ACCURACY REPORT ")
print(" =================================")
best_ndcg_score = lgb_ranker.evals_result_['valid_0']['ndcg@1'][-1]
print(f"Validation NDCG Accuracy Score: {best_ndcg_score:.4f}")
print(f"Interpretation: The model's ability to rank the top finishers is {best_ndcg_score * 100:.1f}% accurate based on the validation set.")
print(" =================================\n")


# %%
