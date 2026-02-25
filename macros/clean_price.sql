{% macro clean_price(column_name) %}

    TRY_TO_NUMBER(REPLACE({{ column_name }}, '$', ''))

{% endmacro %}