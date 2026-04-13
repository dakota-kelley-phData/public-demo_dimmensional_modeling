{% macro running_totals(running_total_cols, partition_col, order_col) %}
    {%- for col in running_total_cols %}
    sum({{ col }}) OVER (PARTITION BY {{ partition_col }} ORDER BY {{ order_col }} ROWS UNBOUNDED PRECEDING) AS {{ col }}_running_total{% if not loop.last %},{% endif %}
    {%- endfor %}
{% endmacro %}