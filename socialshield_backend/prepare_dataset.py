import pandas as pd

# Kaggle dataset read
df = pd.read_csv("kaggle_dataset.csv", encoding="utf-8")

# Required columns
df = df[["Comment", "Label"]]

# Rename columns for SocialShield
df = df.rename(columns={
    "Comment": "comment",
    "Label": "label"
})

# Clean Kaggle dataset
df = df.dropna(subset=["comment", "label"])
df["comment"] = df["comment"].astype(str).str.strip()
df["label"] = df["label"].astype(str).str.strip()
df = df[df["comment"] != ""]

# Convert Kaggle labels
label_map = {
    "Positive": "positive",
    "Negative": "negative",
    "Normal": "neutral"
}

df["label"] = df["label"].map(label_map)
df = df.dropna(subset=["label"])

# Remove duplicate comments from Kaggle data
df = df.drop_duplicates(subset=["comment"])

# Read custom Facebook-style comments
custom_df = pd.read_csv("custom_comments.csv", encoding="utf-8-sig")

custom_df = custom_df[["comment", "label"]]
custom_df = custom_df.dropna(subset=["comment", "label"])
custom_df["comment"] = custom_df["comment"].astype(str).str.strip()
custom_df["label"] = custom_df["label"].astype(str).str.strip().str.lower()
custom_df = custom_df[custom_df["comment"] != ""]

# Keep only valid labels
custom_df = custom_df[custom_df["label"].isin(["positive", "negative", "neutral"])]

# Merge Kaggle + custom comments
final_df = pd.concat([df, custom_df], ignore_index=True)

# Remove duplicates after merging
final_df = final_df.drop_duplicates(subset=["comment"])

# Save final dataset
final_df.to_csv("comments_dataset.csv", index=False, encoding="utf-8-sig")

print("Dataset prepared successfully!")
print("Kaggle rows after cleaning:", df.shape[0])
print("Custom rows after cleaning:", custom_df.shape[0])
print("Final total rows:", final_df.shape[0])
print(final_df["label"].value_counts())
print("Saved as comments_dataset.csv")