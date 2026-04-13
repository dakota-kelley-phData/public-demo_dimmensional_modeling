{% macro generate_database_name(custom_database_name=none, node=none) %}
    {%- set default_database = target.database -%}
    {%- if default_database == 'SANDBOX' or custom_database_name == 'SANDBOX' %}
        SANDBOX
    {%- elif target.name in ['dev', 'test', 'prod'] -%}
        {%- if custom_database_name is none -%}
            {{ target.name | trim | upper }}_{{ default_database | trim | upper }}
        {%- else -%}
            {{ target.name | trim | upper }}_{{ custom_database_name | trim | upper }}
        {%- endif -%}
    {%- elif target.name == 'default' -%}
        {%- if custom_database_name is none -%}
            DEV_{{ default_database | trim | upper }}
        {%- else -%}
            DEV_{{ custom_database_name | trim | upper }}
        {%- endif -%}
    {%- else -%}
        {{ exceptions.raise_compiler_error("Invalid `target` can not generate database name. Got: " ~ target.name) }}
    {%- endif -%}
{%- endmacro -%}