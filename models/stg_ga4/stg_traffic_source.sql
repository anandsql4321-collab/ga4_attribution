{{ config(materialized='view') }}

with source as (
  select
    event_date,
    user_pseudo_id,
    traffic_source.source as source,
    traffic_source.medium as medium,
    traffic_source.name as campaign,
    max(timestamp_micros(event_timestamp)) as last_event_ts
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  group by event_date, user_pseudo_id, source, medium, campaign
)

select
  event_date,
  user_pseudo_id,
  source,
  medium,
  campaign,
  last_event_ts
from source

