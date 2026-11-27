{#
  dbt varsayılan olarak şema adlarını "analytics_staging" gibi birleştirir.
  Bu macro ile şemalar doğrudan "staging" ve "marts" adıyla oluşturulur.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
