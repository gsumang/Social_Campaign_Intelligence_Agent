# Lionsgate Social Campaign Intelligence Agent

## Architecture

```
Ad Platforms (Meta, Snapchat, Reddit, TikTok, X/Twitter)
        ↓
Snowflake (SUMAN_LIONSGATE_CAMPAIGNS_DB.CAMPAIGN_ANALYTICS)
        ↓
Agentic AI Layer (Cortex Agent + Semantic View)
        ↓
Chatbot Portal          |    Analytics Dashboard
(Cortex Agent)          |    (Streamlit-in-Snowflake)
        ↓                        ↓
        Lionsgate Analytics Team
```

## Connection Details

- **Connection**: `SNOWFLAKE_ILABS_EMERGEPR`
- **Role**: `SNOWFLAKE-ILABS-EMERGEPR`
- **Warehouse**: `EMERGEPR_WH_M`
- **Database**: `SUMAN_LIONSGATE_CAMPAIGNS_DB`
- **Schema**: `CAMPAIGN_ANALYTICS`

## Snowflake Objects

### Tables
| Object | Description |
|--------|-------------|
| `ACCOUNTS` | 6 Lionsgate titles (John Wick 5, Hunger Games, Saw XI, Ballerina, The Continental S2, Now You See Me 3) |
| `CAMPAIGNS` | 29 campaigns across 5 platforms |
| `CAMPAIGN_DAILY_METRICS` | 1,209 daily metric rows |
| `AUDIENCE_SEGMENTS` | 667 audience segment records |
| `CREATIVE_PERFORMANCE` | 406 creative-level metrics |

### Views
| Object | Description |
|--------|-------------|
| `VW_CAMPAIGN_FACTS` | Denormalized fact view (accounts + campaigns + daily metrics) - used by semantic view |
| `VW_AUDIENCE_FACTS` | Denormalized audience view (accounts + campaigns + segments) - used by semantic view |
| `VW_CAMPAIGN_PERFORMANCE_SUMMARY` | Campaign KPIs aggregated by campaign/platform |
| `VW_SPEND_BY_PLATFORM_DAILY` | Daily spend trends with cumulative tracking |
| `VW_AUDIENCE_INSIGHTS` | Segment performance with ROAS ranking |
| `VW_CAMPAIGN_RECOMMENDATIONS` | Performance tiers with budget reallocation suggestions |
| `VW_ACCOUNT_EXECUTIVE_SUMMARY` | Per-account executive summary |

### AI & App Objects
| Object | Type | Description |
|--------|------|-------------|
| `LIONSGATE_CAMPAIGN_SEMANTIC_VIEW` | Semantic View | Powers Cortex Analyst text-to-SQL |
| `LIONSGATE_CAMPAIGN_AGENT` | Cortex Agent | Chatbot with Analyst + Charts + Code Execution |
| `LIONSGATE_CAMPAIGN_DASHBOARD` | Streamlit | Multi-page analytics dashboard |

## Project Files

```
Social_Campaign_Intelligence_Agent/
├── README.md
├── sql/
│   ├── 01_setup_database.sql              # DDL: Database, schema, 5 tables
│   ├── 02_generate_data.sql               # DML: Synthetic data (6 titles, 5 platforms, 6 months)
│   ├── 03_analytics_views.sql             # DDL: 7 views (5 analytics + 2 denormalized facts)
│   ├── 04_semantic_view.sql               # Semantic view creation via YAML
│   ├── 05_cortex_agent_and_streamlit.sql  # Cortex Agent + Streamlit deployment
│   └── semantic_model.yaml                # Full semantic model YAML specification
└── streamlit/
    └── lionsgate_dashboard.py             # Multi-page Streamlit dashboard
```

## Setup (Run in Order)

```sql
-- 1. Create database, schema, tables
-- Run: sql/01_setup_database.sql

-- 2. Generate synthetic campaign data
-- Run: sql/02_generate_data.sql

-- 3. Create analytics views (includes denormalized fact views)
-- Run: sql/03_analytics_views.sql

-- 4. Create semantic view
-- Run: sql/04_semantic_view.sql

-- 5. Create Cortex Agent + deploy Streamlit dashboard
-- Upload streamlit file first:
PUT 'file://streamlit/lionsgate_dashboard.py' @STREAMLIT_STAGE AUTO_COMPRESS=FALSE OVERWRITE=TRUE;
-- Then run: sql/05_cortex_agent_and_streamlit.sql
```

## Access

- **Chatbot**: Snowsight → AI & ML → Agents → "Lionsgate Campaign Intelligence"
- **Dashboard**: Snowsight → Streamlit → `LIONSGATE_CAMPAIGN_DASHBOARD`

## Sample Questions for the Agent

- "What is total spend by platform?"
- "Which campaigns have the best ROAS?"
- "Show me the spend breakdown by account"
- "Which campaigns are underperforming?"
- "Compare Meta vs TikTok performance"
- "What should our budget allocation look like for Hunger Games?"
- "Which audience segments perform best?"

## Design Decisions

1. **Denormalized Fact Views**: The semantic view uses `VW_CAMPAIGN_FACTS` and `VW_AUDIENCE_FACTS` (pre-joined views) instead of normalized tables with relationships. This avoids a known SQL parser issue where the `relationships` keyword in YAML triggers a `REFERENCES` parsing error with `SYSTEM$CREATE_SEMANTIC_VIEW_FROM_YAML`.

2. **execution_environment**: The Cortex Agent specifies `execution_environment.type: warehouse` with `warehouse: EMERGEPR_WH_M` in `tool_resources.CampaignAnalyst` to ensure SQL queries execute correctly.

3. **Verified Queries**: 6 pre-verified queries are included to improve Cortex Analyst accuracy for common questions.

## Platforms Covered

- **Meta** (Facebook/Instagram)
- **Snapchat**
- **Reddit**
- **TikTok**
- **X (Twitter)**

## Lionsgate Titles

1. John Wick 5
2. The Hunger Games: Sunrise on the Reaping
3. Saw XI
4. Ballerina
5. The Continental Season 2
6. Now You See Me 3
