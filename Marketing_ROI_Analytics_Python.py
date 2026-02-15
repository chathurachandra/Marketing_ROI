from sqlalchemy import create_engine
import urllib.parse
username = "root"
password = urllib.parse.quote_plus("----")
host = "localhost"
port = ---
database = "marketing_roi_analytics"
engine = create_engine(
    f"mysql+mysqlconnector://{username}:{password}@{host}:{port}/{database}")
import pandas as pd
import numpy as np
df = pd.read_sql("SELECT * FROM ml_monthly_feature_table", engine)
print(df.head())
print(df.info())
print(df.describe())
print(df.isnull().sum())
print("Loaded Shape:", df.shape)
np.random.seed(42)
base_revenue = 4_000_000
alpha = 3.5
beta = 1_500_000
gamma = 1_200_000
noise = np.random.normal(0, 300_000, len(df))
df["monthly_revenue"] = (
    base_revenue
    + alpha * df["monthly_spend"]
    + beta * df["seasonality_index"]
    - gamma * df["competitor_pressure_index"]
    + noise)
print("\nCorrelation:")
print(df[["monthly_spend", "monthly_revenue"]].corr())
df = df.sort_values(by=["campaign_id", "Y_M"])
X = df.drop(columns=["campaign_id", "Y_M", "monthly_revenue"])
y = df["monthly_revenue"]
print("X shape:", X.shape)
print("y shape:", y.shape)
train_size = int(len(df) * 0.8)
X_train = X.iloc[:train_size]
X_test = X.iloc[train_size:]
y_train = y.iloc[:train_size]
y_test = y.iloc[train_size:]
print("Train size:", X_train.shape)
print("Test size:", X_test.shape)
from sklearn.linear_model import LinearRegression
model = LinearRegression()
model.fit(X_train, y_train)
print("Model trained successfully")
from sklearn.metrics import mean_squared_error, r2_score
y_pred = model.predict(X_test)
print("\nModel Performance:")
print("R2 Score:", r2_score(y_test, y_pred))
print("MSE:", mean_squared_error(y_test, y_pred))
coefficients = pd.DataFrame({
    "Feature": X.columns,
    "Coefficient": model.coef_})
print(coefficients)
noise = np.random.normal(0, 800_000, len(df))
from sklearn.ensemble import RandomForestRegressor
rf = RandomForestRegressor(
    n_estimators=200,
    max_depth=6,
    random_state=42
)
rf.fit(X_train, y_train)
rf_pred = rf.predict(X_test)
print("Random Forest R2:", r2_score(y_test, rf_pred))
print("Random Forest MSE:", mean_squared_error(y_test, rf_pred))
from sklearn.ensemble import GradientBoostingRegressor
gbr = GradientBoostingRegressor(
    n_estimators=200,
    learning_rate=0.05,
    max_depth=3,
    random_state=42)
gbr.fit(X_train, y_train)
gbr_pred = gbr.predict(X_test)
print("Gradient Boosting R2:", r2_score(y_test, gbr_pred))
print("Gradient Boosting MSE:", mean_squared_error(y_test, gbr_pred))
from xgboost import XGBRegressor
xgb = XGBRegressor(
    n_estimators=300,
    learning_rate=0.05,
    max_depth=4,
    random_state=42)
xgb.fit(X_train, y_train)
xgb_pred = xgb.predict(X_test)
print("XGBoost R2:", r2_score(y_test, xgb_pred))
print("XGBoost MSE:", mean_squared_error(y_test, xgb_pred))

#```````````prediction of ROI by taking input from users````````````#
print("\nAvailable Marketing Channels:")
channels = ["TV", "Social Media", "Online Stores", "Newspaper", "Mobile Apps", "Billboards"]
for i, ch in enumerate(channels, 1):
    print(f"{i}. {ch}")
selected = input("\nEnter channel numbers separated by comma (e.g., 2,3,5): ")
selected_indices = [int(x.strip()) - 1 for x in selected.split(",")]
total_spend = 0
channel_rois = []
for idx in selected_indices:
    spend = float(input(f"Enter investment amount for {channels[idx]}: "))
    total_spend += spend
    if channels[idx] in ["Social Media", "Online Stores"]:
        roi = 1.4
    elif channels[idx] in ["Mobile Apps"]:
        roi = 1.2
    elif channels[idx] in ["TV"]:
        roi = 1.1
    else:
        roi = 0.9
    channel_rois.append(roi)
avg_roi = sum(channel_rois) / len(channel_rois)
max_roi = max(channel_rois)
min_roi = min(channel_rois)
seasonality_index = 1.0
competitor_pressure_index = 1.0
input_df = pd.DataFrame([{
    "monthly_spend": total_spend,
    "avg_channel_roi": avg_roi,
    "max_channel_roi": max_roi,
    "min_channel_roi": min_roi,
    "seasonality_index": seasonality_index,
    "competitor_pressure_index": competitor_pressure_index
}])
predicted_revenue = gbr.predict(input_df)[0]
predicted_roi = (predicted_revenue - total_spend) / total_spend
print("\n Prediction Result: ")
print(f"Total Investment: {total_spend:,.2f}")
print(f"Predicted Revenue: {predicted_revenue:,.2f}")
print(f"Predicted ROI: {predicted_roi:.2f}")
importance = pd.DataFrame({
    "Feature": X.columns,
    "Importance": gbr.feature_importances_
}).sort_values(by="Importance", ascending=False)
print("\nFeature Importance:")
print(importance)
import matplotlib.pyplot as plt
plt.figure()
plt.scatter(y_test, gbr_pred)
plt.xlabel("Actual Revenue")
plt.ylabel("Predicted Revenue")
plt.title("Actual vs Predicted Revenue")
plt.show()
df["predicted_revenue"] = gbr.predict(X)
df["predicted_roi"] = (df["predicted_revenue"] - df["monthly_spend"]) / df["monthly_spend"]
df.to_csv("final_model_output.csv", index=False)
print("Exported to final_model_output.csv")

