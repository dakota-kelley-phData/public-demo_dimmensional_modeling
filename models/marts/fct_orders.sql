WITH src_order_details AS (
    SELECT
        order_hk,
        product_hk,
        quantity_ordered,
        price_each,
        order_line_number
    FROM {{ ref('int_order_details') }}
),

src_orders AS (
    SELECT
        order_hk,
        customer_hk,
        order_date,
        required_date,
        shipped_date,
        status
    FROM {{ ref('int_orders') }}
)

SELECT
    det.order_hk AS order_pk,
    det.product_hk AS product_pk,
    ord.customer_hk AS customer_pk,
    det.order_line_number,
    det.quantity_ordered,
    det.price_each,
    det.quantity_ordered * det.price_each AS line_total,
    ord.order_date,
    ord.required_date,
    ord.shipped_date,
    ord.status
FROM src_order_details AS det
    INNER JOIN src_orders AS ord
        ON det.order_hk = ord.order_hk
