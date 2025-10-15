{{ config(materialized='view') }}

with base as (
  select
    user_pseudo_id,
    event_date,
    event_timestamp,
    event_name,
    (
      select value.int_value
      from unnest(event_params)
      where key = "ga_session_id"
    ) as session_id
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
),

sessions as (
  select
    user_pseudo_id,
    session_id,
    min(timestamp_micros(event_timestamp)) as session_start_ts,
    max(timestamp_micros(event_timestamp)) as session_end_ts,
    count(*) as total_events,
    count(distinct event_name) as unique_event_types
  from base
  where session_id is not null
  group by user_pseudo_id, session_id
)

select
  user_pseudo_id,
  session_id,
  session_start_ts,
  session_end_ts,
  total_events,
  unique_event_types
from sessions
