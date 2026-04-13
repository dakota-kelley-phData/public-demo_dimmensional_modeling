SELECT *
  FROM {{ ref('fct_orders') }}
 WHERE quantity_ordered < 0 OR 
       price_each < 0