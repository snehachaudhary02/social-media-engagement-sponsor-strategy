import streamlit as st
import pandas as pd
import plotly.express as px

# Page configuration
st.set_page_config(
    page_title="Social Media Content Performance Dashboard",
    page_icon="📊",
    layout="wide"
)

# Load dataset with caching for fast reload
@st.cache_data
def load_data():
    df = pd.read_excel('master_data_cleaned.xlsx')
    return df

df = load_data()

# ---------------------------------------------------------
# SIDEBAR FILTERS
# ---------------------------------------------------------
st.sidebar.header("🔍 Global Filters")

platform_filter = st.sidebar.multiselect(
    "Select Platform(s):",
    options=df['platform'].unique(),
    default=df['platform'].unique()
)

category_filter = st.sidebar.multiselect(
    "Select Category:",
    options=df['category'].unique(),
    default=df['category'].unique()
)

sponsor_filter = st.sidebar.multiselect(
    "Sponsor Status:",
    options=df['sponsor_status'].unique(),
    default=df['sponsor_status'].unique()
)

time_filter = st.sidebar.multiselect(
    "Time Category:",
    options=df['time_category'].unique(),
    default=df['time_category'].unique()
)

# Filter Dataframe
filtered_df = df[
    (df['platform'].isin(platform_filter)) &
    (df['category'].isin(category_filter)) &
    (df['sponsor_status'].isin(sponsor_filter)) &
    (df['time_category'].isin(time_filter))
]

# ---------------------------------------------------------
# MAIN DASHBOARD HEADING & KPIS
# ---------------------------------------------------------
st.title("📊 Social Media Performance Dashboard")
st.markdown("An interactive breakdown of creator metrics, content dynamics, and monetization performance.")

col1, col2, col3, col4 = st.columns(4)
col1.metric("Total Views", f"{filtered_df['views'].sum():,}")
col2.metric("Total Likes", f"{filtered_df['likes'].sum():,}")
col3.metric("Avg Engagement %", f"{filtered_df['engagement %'].mean():.2f}%")
col4.metric("Total Analyzed Posts", f"{len(filtered_df):,}")

st.divider()

# ---------------------------------------------------------
# TABS ARCHITECTURE
# ---------------------------------------------------------
tab1, tab2, tab3, tab4 = st.tabs([
    "🚀 Platform & Content", 
    "💰 Sponsorship Impact", 
    "👥 Audience & Demographics", 
    "🏆 Top Creators"
])

# --- TAB 1: Platform & Content Performance ---
with tab1:
    st.subheader("Platform Efficiency & Format Distribution")
    col_a, col_b = st.columns(2)
    
    with col_a:
        fig_platform = px.box(
            filtered_df, 
            x='platform', 
            y='engagement %', 
            color='content_type',
            title="Engagement Rate Distribution by Platform & Format",
            labels={'engagement %': 'Engagement Rate (%)', 'platform': 'Platform'}
        )
        st.plotly_chart(fig_platform, use_container_width=True)
        
    with col_b:
        fig_time = px.histogram(
            filtered_df, 
            x='time_category', 
            y='views', 
            color='content_type',
            barmode='group',
            title="Total Views across Time Category Slots",
            labels={'views': 'Total Views', 'time_category': 'Time Category'}
        )
        st.plotly_chart(fig_time, use_container_width=True)

# --- TAB 2: Sponsorship & Monetization ---
with tab2:
    st.subheader("Sponsored vs Organic Content Breakdown")
    col_c, col_d = st.columns(2)
    
    with col_c:
        fig_sponsor_bar = px.bar(
            filtered_df, 
            x='category', 
            y='engagement %', 
            color='sponsor_status',
            barmode='group',
            title="Average Engagement Rate: Sponsored vs Non-Sponsored",
            labels={'engagement %': 'Avg Engagement %', 'category': 'Content Category'}
        )
        st.plotly_chart(fig_sponsor_bar, use_container_width=True)
        
    with col_d:
        sponsored_only = filtered_df[filtered_df['sponsor_status'] == 'Sponsored']
        if not sponsored_only.empty:
            fig_sponsor_cat = px.pie(
                sponsored_only, 
                names='sponsor_category', 
                values='views',
                title="Sponsor Category Share of Views"
            )
            st.plotly_chart(fig_sponsor_cat, use_container_width=True)
        else:
            st.info("No sponsored content in current filter selection.")

# --- TAB 3: Audience Demographics ---
with tab3:
    st.subheader("Audience Segmentation & Language Insights")
    col_e, col_f = st.columns(2)
    
    with col_e:
        fig_age = px.bar(
            filtered_df, 
            x='Audience_Age', 
            y='views', 
            color='Gender',
            barmode='group',
            title="Total Reach by Age Group & Gender",
            labels={'views': 'Total Views', 'Audience_Age': 'Age Bracket'}
        )
        st.plotly_chart(fig_age, use_container_width=True)
        
    with col_f:
        fig_lang = px.histogram(
            filtered_df, 
            x='langauge', 
            y='engagement %', 
            color='platform',
            histfunc='avg',
            title="Average Engagement Rate by Language",
            labels={'engagement %': 'Avg Engagement Rate (%)', 'langauge': 'Language'}
        )
        st.plotly_chart(fig_lang, use_container_width=True)

# --- TAB 4: Creator Leaderboard ---
with tab4:
    st.subheader("Top Performing Creators")
    creator_summary = filtered_df.groupby(['Creator_Name', 'Location']).agg(
        Total_Views=('views', 'sum'),
        Total_Likes=('likes', 'sum'),
        Avg_Engagement=('engagement %', 'mean'),
        Post_Count=('engagement_id', 'count')
    ).reset_index().sort_values(by='Total_Views', ascending=False)
    
    st.dataframe(
        creator_summary.style.format({
            'Total_Views': '{:,}',
            'Total_Likes': '{:,}',
            'Avg_Engagement': '{:.2f}%'
        }),
        use_container_width=True
    )