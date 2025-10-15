{{ config(materialized='view') }}

with source as (
  select
    event_date,
    event_timestamp,
    event_name,
    user_pseudo_id,
    traffic_source.source as source,
    traffic_source.medium as medium,
    traffic_source.name as campaign,
    (select value.string_value from unnest(event_params) where key='page_location') as page_location
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
)
select
  event_date,
  timestamp_micros(event_timestamp) as event_ts,
  event_name,
  user_pseudo_id,
  concat(user_pseudo_id,'_',cast(event_timestamp as string)) as event_id,
  source,
  medium,
  campaign,
  page_location
from source
