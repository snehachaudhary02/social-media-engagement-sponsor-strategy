import pandas as pd
import os

# 1. Create Output directory
os.makedirs('cleaned_data', exist_ok=True)

folder_path = r"C:\Users\hp\Desktop\NIIT\Python\Python\Capstone Project Social Media\uncleaned_data"

files = [
    'creator.xlsx', 
    'post.xlsx', 
    'engagement.xlsx', 
    'audience_demographics.xlsx', 
    'sponsorship.xlsx'
]

for file in files:
    file_path = os.path.join(folder_path, file)
    print(f"\n--- Processing: {file} ---")
    
    df = pd.read_excel(file_path)
    print(f"Original Shape: {df.shape}")
    
    # Check & Drop Duplicates
    duplicates = df.duplicated().sum()
    if duplicates > 0:
        df = df.drop_duplicates()
        print(f"Dropped {duplicates} duplicate rows.")
    else:
        print("No duplicate rows found.")
        
    # Missing Values 
    missing = df.isnull().sum()
    print("Missing values per column:\n", missing[missing > 0])
    
    # Cleaning per file
    if file == 'post.xlsx':
        # Fill hashtags missing values with 'No Hashtag'
        df['hashtags'] = df['hashtags'].fillna('No Hashtag')
    
    elif file == 'engagement.xlsx':
        # Fill missing values Comments to 'No Comments' 
        df['comments_text'] = df['comments_text'].fillna('No Comments')
        
    # Cleaned file
    output_filename = f"cleaned_data/cleaned_{file.replace('.xlsx', '.csv')}"
    df.to_csv(output_filename, index=False)
    print(f"Saved cleaned file to: {output_filename}")

print("\n--- Data Cleaning Complete via Python! ---")