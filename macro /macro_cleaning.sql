/*
===============================================================================
dbt Macro: Reusable SQL Logic & Transformations
===============================================================================
Script Purpose:
    This macro encapsulates reusable SQL and Jinja logic to standardize
    common transformations across the data warehouse (DRY principle).
    It dynamically generates SQL snippets to reduce code duplication and
    ensure consistency across Silver and Gold models.

Usage:
    - Called dynamically inside dbt models using `{{ macro_name(args) }}`.
    - Compiled at runtime into standard SQL before execution.
===============================================================================
*/


{% macro clean_null(column_name, defult_value )%}
coalesce({{column_name}}, {{defult_value}})
{% endmacro%}
===============================================================================

{% macro clean_column(column_name, default_value=none) %}
    {% if default_value is none %}
        {{ column_name }}
    {% else %}
        coalesce({{ column_name }}, {{ default_value }})
    {% endif %}
{% endmacro %}

===============================================================================

{% macro coalesce_columns(columns, default_value) %}
    {% for column in columns %}
        coalesce({{ column }}, {{ default_value }})  as column_{{loop.index}}
        {% if not loop.last %},{% endif %}
    {% endfor %}
{% endmacro %}
