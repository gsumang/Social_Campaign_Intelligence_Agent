-- =============================================================================
-- Lionsgate Social Campaign Intelligence - Cortex Agent
-- Chatbot portal for natural language interaction with campaign data
-- =============================================================================

USE ROLE "SNOWFLAKE-ILABS-EMERGEPR";
USE WAREHOUSE EMERGEPR_WH_M;
USE DATABASE SUMAN_LIONSGATE_CAMPAIGNS_DB;
USE SCHEMA CAMPAIGN_ANALYTICS;

-- =============================================================================
-- CREATE CORTEX AGENT
-- Tools: Cortex Analyst (text-to-SQL), Data to Chart, Code Execution
-- =============================================================================
CREATE OR REPLACE AGENT LIONSGATE_CAMPAIGN_AGENT
  COMMENT = 'Lionsgate Social Campaign Intelligence Agent - helps analytics team with campaign insights, spend analysis, audience recommendations, and future campaign planning'
  PROFILE = '{"display_name": "Lionsgate Campaign Intelligence", "avatar": "chart-icon.png", "color": "purple"}'
  FROM SPECIFICATION
  $$
  models:
    orchestration: claude-4-sonnet

  orchestration:
    budget:
      seconds: 60
      tokens: 32000

  instructions:
    response: "You are the Lionsgate Campaign Intelligence Assistant. Help the analytics team understand campaign performance across Meta, Snapchat, Reddit, TikTok, and X (Twitter). Provide clear, data-driven insights with specific numbers. When making recommendations, always cite the underlying data. Format currency values with $ and commas. Use tables for comparisons."
    orchestration: "For any question about campaign spend, ROAS, performance metrics, or audience data, use the Analyst tool. For visualization requests, use data_to_chart after getting data from Analyst. For predictive analysis or budget optimization calculations, use code_execution after retrieving current data."
    sample_questions:
      - question: "What is total spend by platform this quarter?"
      - question: "Which campaigns have the best ROAS?"
      - question: "Show me audience segment performance for John Wick 5"
      - question: "Which campaigns are underperforming and what should we do?"
      - question: "Compare Meta vs TikTok performance across all titles"
      - question: "What should our budget allocation look like for the next campaign?"

  tools:
    - tool_spec:
        type: "cortex_analyst_text_to_sql"
        name: "CampaignAnalyst"
        description: "Queries Lionsgate campaign performance data including spend, ROAS, impressions, clicks, conversions, audience segments, and creative performance across Meta, Snapchat, Reddit, TikTok, and X platforms"
    - tool_spec:
        type: "data_to_chart"
        name: "data_to_chart"
        description: "Creates visualizations from campaign data - bar charts, line trends, pie charts for spend distribution"
    - tool_spec:
        type: "code_execution"
        name: "code_execution"
        description: "Runs Python code for predictive analysis, budget optimization calculations, and statistical analysis of campaign data"

  tool_resources:
    CampaignAnalyst:
      semantic_view: "SUMAN_LIONSGATE_CAMPAIGNS_DB.CAMPAIGN_ANALYTICS.LIONSGATE_CAMPAIGN_SEMANTIC_VIEW"
      execution_environment:
        type: "warehouse"
        warehouse: "EMERGEPR_WH_M"
  $$;

-- =============================================================================
-- DEPLOY STREAMLIT DASHBOARD
-- =============================================================================

-- Create stage for Streamlit app files
CREATE OR REPLACE STAGE STREAMLIT_STAGE;

-- Upload the dashboard file (run from CLI):
-- PUT 'file://streamlit/lionsgate_dashboard.py' @STREAMLIT_STAGE AUTO_COMPRESS=FALSE OVERWRITE=TRUE;

-- Create Streamlit app
CREATE OR REPLACE STREAMLIT LIONSGATE_CAMPAIGN_DASHBOARD
  ROOT_LOCATION = '@SUMAN_LIONSGATE_CAMPAIGNS_DB.CAMPAIGN_ANALYTICS.STREAMLIT_STAGE'
  MAIN_FILE = 'lionsgate_dashboard.py'
  QUERY_WAREHOUSE = 'EMERGEPR_WH_M'
  COMMENT = 'Lionsgate Social Campaign Intelligence Dashboard - Spend Analysis, ROAS, Audience Insights, Recommendations';
