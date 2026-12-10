{% test date_not_before(model, column_name, compare_column) %}

select
    {{ column_name }},
    {{ compare_column }}
from {{ model }}
where {{ column_name }} < {{ compare_column }}

{% endtest %}