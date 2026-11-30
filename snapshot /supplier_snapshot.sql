/*
===============================================================================
dbt Snapshot: Track Historical Changes (SCD Type 2)
===============================================================================
Script Purpose:
    This snapshot captures historical changes in suppliers source/silver tables
    by implementing Slowly Changing Dimensions (SCD Type 2).
    It automatically tracks record updates over time using valid_from and
    valid_to timestamps.

Usage:
    - Executed via `dbt snapshot` to preserve historical states of records.
    - Used by downstream Silver/Gold models for point-in-time historical analysis.
===============================================================================
*/

{% snapshot suppliers_snapshot%}
{{config (target_schema = 'globalflow_snapshots', unique_key = 'supplier_id', strategy = 'check' , check_cols = ['supplier_name', 'country', 'city', 'supplier_type', 'lead_time_days', 'status', 'payment_term', 'supplier_rating1'])}}

select
supplier_id,
SUPPLIER_NAME,
COUNTRY,
CITY,
SUPPLIER_TYPE,
CREATED_AT,
LEAD_TIME_DAYS,
STATUS,
PAYMENT_TERM,
SUPPLIER_RATING1
from {{ref("silver_suppliers")}}
{% endsnapshot%}
