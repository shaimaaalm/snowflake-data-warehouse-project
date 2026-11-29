/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (galaxy Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/


  
===============================================================================
create dimension: gold_dim_customers
===============================================================================
with customer_table as (
    select *
    from {{ref("silver_customers")}})

    select
    row_number() over (order by customer_id) as customer_key,
    *
    from customer_table
  
===============================================================================
create dimension: gold_dim_products
===============================================================================
with product_table as (
    select *
    from {{ref("silver_products")}})

    select
    row_number() over (order by product_id) as product_key, 
    product_id,
P_NAME,
CATEGORY,
CREATED_AT,
IS_ACTIVE,
REC_LEVEL,
SELLING_PRICE,
UNIT_COST,
BRAND1,
SUBCATEGORY1,
WEIGHT_KG1
    from product_table

  
===============================================================================
create dimension: gold_dim_suppliers
===============================================================================

  with supplier_table as(
    select *
    from {{ref("silver_suppliers")}})

    select
    row_number() over (order by supplier_id) as supplier_key,
    *
    from supplier_table

===============================================================================
create dimension: gold_dim_warehouse
===============================================================================

  with warehouse_table as (
    select *
    from {{ref("silver_warehouse")}})

    select
    row_number() over (order by warehouse_id) as warehouse_key,
    *
    from warehouse_table
  
===============================================================================
create fact: gold_fact_delivery
===============================================================================

with deilvery_table as (
    select *
    from {{ref("silver_delivery")}})

    , shipment_table as (
        select *
        from  {{ref("gold_fact_shipments")}})

        , main_table as (
        select
        d.DELIVERY_ID,
        d.DELIVERY_STATUS,
         d.EXPECTED_DATE,
          d.ACTUAL_DATE,
         d.DELAY_DAYS,
          d.DELIVERY_ATTEMPT,
         d.DELIVERY_COST,
            d.SHIPMENT_ID,
            s.SHIPMENT_KEY,
           s.ACTUAL_DELIVERY_DATE,
       s.EXPECTED_DELIVERY_DATE,
        s.ORDER_ID,
       s.SHIP_DATE,
         s.SHIPMENT_STATUS,
           s.SHIPPING_COST,
                   s.WAREHOUSE_ID,
                    s.ORDER_KEY,
                    s.CUSTOMER_ID,
                       s.ORDER_DATE,
                       s.ORDER_STATUS,
                          s.PRIORITY,
                       s.SHIPMENT_METHOD,
                          s.CUURENCY,
                          s.TOTAL_AMOUNT,
                        s.CUSTOMER_KEY,
                          s.NAME,
                           s.COUNTRY,
                           s.CITY,
                        s.SEGMENT,
                            s.STATUS,
                               s.DATE,
                               s.WAREHOUSE_KEy,
                               s.WAREHOUSE_NAME,
                           s.WAREHOUSE_TYPE,
                            s.CAPCITY_UNITS,
                                s.country1,
                                 s.status1,
                                 s.city1
         from deilvery_table as d 
        left join shipment_table as s 
        on d.shipment_id = s.shipment_id)

        select
        row_number() over (order by delivery_id) as delivery_key,
         DELIVERY_ID,
        DELIVERY_STATUS,
         EXPECTED_DATE,
          ACTUAL_DATE,
         DELAY_DAYS,
         DELIVERY_ATTEMPT,
        DELIVERY_COST,
            SHIPMENT_ID,
            SHIPMENT_KEY,
         ACTUAL_DELIVERY_DATE,
       EXPECTED_DELIVERY_DATE,
        ORDER_ID,
       SHIP_DATE,
         SHIPMENT_STATUS,
           SHIPPING_COST,
                WAREHOUSE_ID,
                ORDER_KEY,
                    CUSTOMER_ID,
                      ORDER_DATE,
                      ORDER_STATUS,
                          PRIORITY,
                       SHIPMENT_METHOD,
                         CUURENCY,
                          TOTAL_AMOUNT,
                        CUSTOMER_KEY,
                          NAME,
                           COUNTRY,
                           CITY,
                        SEGMENT,
                            STATUS,
                               DATE,
                               WAREHOUSE_KEy,
                               WAREHOUSE_NAME,
                           WAREHOUSE_TYPE,
                            CAPCITY_UNITS,
                                country1,
                                 status1,
                                 city1
         from main_table

===============================================================================
create fact: gold_fact_inventory
===============================================================================

with inventory_table as (
    select *
    from {{ref("silver_inventory")}})

    , warehouse_table as (
        select *
        from {{ref("gold_dim_warehouse")}})

        , product_table as (
            select *
            from {{ref("gold_dim_products")}})
             
             , main_table as (
            select
            i.iNVENTORY_ID,
            i.CLOSING_STOCK,
             i.DAMAGED_QTY,
             i.OPENING_STOCK,
             i.PRODUCT_ID,
             i.RECEIVED_QTY,
             i.SNAPSHOT_DATE,
           i.SOLD_QTY,
          i.WAREHOUSE_ID,
           i.STOCKOUT_FLAG,
           w.WAREHOUSE_KEY,
            w.WAREHOUSE_NAME,
            w.WAREHOUSE_TYPE,
            w.CAPCITY_UNITS,
                 w.CITY,
                 w.COUNTRY,
                    w.STATUS,
                p.product_key, 
                 p.P_NAME,
                p.CATEGORY,
                p.CREATED_AT,
                 p.IS_ACTIVE,
                 p.REC_LEVEL,
               p.SELLING_PRICE,
                 p.UNIT_COST,
                p.BRAND1,
              p.SUBCATEGORY1,
                  p.WEIGHT_KG1

           from inventory_table as i 
           left join warehouse_table as w 
           on i.warehouse_id = w.warehouse_id 
           left join product_table as p 
           on i.product_id = p.product_id)

           select 
           row_number() over (order by inventory_id) as inventory_key,
              iNVENTORY_ID,
            CLOSING_STOCK,
             DAMAGED_QTY,
             OPENING_STOCK,
             PRODUCT_ID,
             RECEIVED_QTY,
             SNAPSHOT_DATE,
           SOLD_QTY,
          WAREHOUSE_ID,
           STOCKOUT_FLAG,
          WAREHOUSE_KEY,
            WAREHOUSE_NAME,
           WAREHOUSE_TYPE,
           CAPCITY_UNITS,
            CITY,
            COUNTRY,
            STATUS,
               product_key, 
                 P_NAME,
                CATEGORY,
                CREATED_AT,
                 IS_ACTIVE,
                 REC_LEVEL,
               SELLING_PRICE,
                UNIT_COST,
               BRAND1,
              SUBCATEGORY1,
            WEIGHT_KG1
            from main_table

===============================================================================
create fact: gold_fact_order_items
===============================================================================

with order_items as (
    select *
    from {{ref("silver_order_items")}})

    , order_table as (
        select *
        from {{ref("gold_fact_orders")}})
    
    , product_table as (
        select *
        from {{ref("gold_dim_products")}})
        , main_table as (
        select
        oi.order_id,
        oi.order_item_id,
        oi.product_id,
        oi.quantity,
        oi.unit_price,
        oi.amount,
        oi.discount1,
        o.order_key,
        o.customer_id,
        o.order_Date,
        o.order_status,
        o.priority,
        o.shipment_method,
        o.cuurency,
        o.total_amount,
        o.name,
        o.country,
        o.city,
        o.segment,
        o.status,
        o.date,
        p.product_key,
        p.p_name,
        p.brand1,
        p.category,
        p.SUBCATEGORY1,
         p.created_at,
            p.is_active,
          p.rec_level,
           p.selling_price,
          p.unit_cost,
            p.weight_kg1
       
        from order_items as oi
        left join order_table as o 
        on oi.order_id = o.order_id
        left join product_table as p 
        on oi.product_id = p.product_id )

        select
        row_number() over (order by order_id ) as order_item_key,
        order_id,
      order_item_id,
       product_id,
        quantity,
        unit_price,
        amount,
        discount1,
       order_key,
        customer_id,
        order_Date,
        order_status,
        priority,
        shipment_method,
       cuurency,
       total_amount,
        name,
        country,
        city,
       segment,
        status,
        date,
        product_key,
        p_name,
        brand1,
        category,
        SUBCATEGORY1,
         created_at,
            is_active,
          rec_level,
           selling_price,
          unit_cost,
           weight_kg1
           from main_table

===============================================================================
create fact: gold_fact_orders
===============================================================================

  with orders_table as (
    {{config (matrialized = 'incremental', unique_key = 'order_id', incremental_strategy = 'merge')}}
    select *
    from {{ref("silver_orders")}})
{% if is_incremental() %}
where order_Date > (select max(order_Date)) from {{this}}
         {% endif %}

    , customers_table as (
        select *
        from {{ref("gold_dim_customers")}})
        , main_table as (
        select
        o.order_id,
        o.customer_id,
        o.order_Date,
        o.order_status,
        o.priority,
        o.shipment_method,
        o.cuurency,
        o.total_amount,
        c.customer_key,
        c.name,
        c.country,
        c.city,
        c.segment,
        c.status,
        c.date
        from orders_table as o
        left join customers_table as c  
        on o.customer_id = c.customer_id)

        select
        row_number() over (order by order_id) as order_key,
          order_id,
        customer_id,
        order_Date,
        order_status,
        priority,
        shipment_method,
        cuurency,
        total_amount,
        customer_key,
        name,
        country,
        city,
        segment,
        status,
        date
        from main_table

===============================================================================
create fact: gold_fact_purchase_order
===============================================================================

  with purchase_table as (
    select *
    from {{ref("silver_purchase_orders")}})
     
     , product_table as (
        select *
        from {{ref("gold_dim_products")}})

        , warehouse_table as (
            select *
            from {{ref("gold_dim_warehouse")}})

            , supplier_table as (
                select *
                from {{ref("gold_dim_suppliers")}})
       
       , main_table as (
          select
          po.PURCHASE_ORDER_ID,
         po.PURCHASE_STATUS,
          po.ORDER_DATE,
         po.ORDERED_QUANTITY,
          po.PROMISED_DATE,
           po.RECEIVED_DATE,
           po.RECEIVED_QUANTITY1,
            po.SUPPLIER_ID,
             po.UNIT_COST,
            po.WAREHOUSE_ID,
             po.PRODUCT_ID,
            p.product_key, 
             p.P_NAME,
             p.CATEGORY,
            p.CREATED_AT,
           p.IS_ACTIVE,
            p.REC_LEVEL,
           p.SELLING_PRICE,
           p.UNIT_COST as unit_cost2,
           p.BRAND1,
           p.SUBCATEGORY1,
            p.WEIGHT_KG1,
            w.WAREHOUSE_KEY,
         w.WAREHOUSE_NAME,
        w.WAREHOUSE_TYPE,
       w.CAPCITY_UNITS,
        w.CITY,
          w.COUNTRY,
          w.STATUS,
          s.SUPPLIER_KEY,
         s.SUPPLIER_NAME,
           s.COUNTRY as country2,
           s.CITY as city2,
         s.SUPPLIER_TYPE,
         s.CREATED_AT as created_at2,
          s.LEAD_TIME_DAYS,
          s.STATUS as status2,
         s.PAYMENT_TERM,
         s.SUPPLIER_RATING1
             from purchase_table as po 
             left join product_table as p 
             on po.product_id = p.product_id
             left join warehouse_table as w 
             on po.warehouse_id = w.warehouse_id
             left join supplier_table as s 
             on po.supplier_id = s.supplier_id)

             select 
             row_number() over (order by PURCHASE_ORDER_ID) as purchase_order_key,
              PURCHASE_ORDER_ID,
         PURCHASE_STATUS,
          ORDER_DATE,
         ORDERED_QUANTITY,
          PROMISED_DATE,
        RECEIVED_DATE,
           RECEIVED_QUANTITY1,
            SUPPLIER_ID,
             UNIT_COST,
            WAREHOUSE_ID,
             PRODUCT_ID,
            product_key, 
             P_NAME,
             CATEGORY,
            CREATED_AT,
           IS_ACTIVE,
            REC_LEVEL,
           SELLING_PRICE,
           UNIT_COST as unit_cost2,
           BRAND1,
           SUBCATEGORY1,
            WEIGHT_KG1,
            WAREHOUSE_KEY,
         WAREHOUSE_NAME,
        WAREHOUSE_TYPE,
    CAPCITY_UNITS,
        CITY,
          COUNTRY,
          STATUS,
          SUPPLIER_KEY,
        SUPPLIER_NAME,
           COUNTRY as country2,
           CITY as city2,
         SUPPLIER_TYPE,
         CREATED_AT as created_at2,
          LEAD_TIME_DAYS,
          STATUS as status2,
         PAYMENT_TERM,
         SUPPLIER_RATING1
         from main_table

===============================================================================
create fact: gold_fact_returns
===============================================================================

with return_table as (
    select *
    from {{ref("silver_returns")}})

    , order_item_table as (
        select *
        from {{ref("gold_fact_order_items")}})

        , main_table as (
        select
        r.RETURN_ID,
        r.ORDER_ITEM_ID,
        r.REFUND_AMOUNT1,
        r.RETURN_DATE,
        r.RETURN_QUANTITY,
         r.RETURN_REASON,
        r.RETURN_STATUS,
         o.order_item_key,
        o.order_id,
       o.product_id,
        o.quantity,
        o.unit_price,
        o.amount,
        o.discount1,
       o.order_key,
        o.customer_id,
        o.order_Date,
        o.order_status,
        o.priority,
        o.shipment_method,
       o.cuurency,
       o.total_amount,
        o.name,
        o.country,
        o.city,
       o.segment,
        o.status,
        o.date,
        o.product_key,
        o.p_name,
        o.brand1,
        o.category,
        o.SUBCATEGORY1,
         o.created_at,
            o.is_active,
          o.rec_level,
           o.selling_price,
          o.unit_cost,
           o.weight_kg1
           from return_table as r 
           left join order_item_table as o 
           on r.order_item_id = o.order_item_id)

           select
           row_number() over (order by return_id ) as return_key,
               RETURN_ID,
        ORDER_ITEM_ID,
       REFUND_AMOUNT1,
        RETURN_DATE,
        RETURN_QUANTITY,
         RETURN_REASON,
        RETURN_STATUS,
        order_item_key,
        order_id,
      product_id,
        quantity,
        unit_price,
        amount,
        discount1,
       order_key,
        customer_id,
        order_Date,
        order_status,
        priority,
        shipment_method,
       cuurency,
       total_amount,
        name,
        country,
        city,
      segment,
        status,
        date,
        product_key,
        p_name,
        brand1,
        category,
        SUBCATEGORY1,
         created_at,
          is_active,
          rec_level,
           selling_price,
          unit_cost,
           weight_kg1
           from main_table

===============================================================================
create fact: gold_fact_shipments
===============================================================================

  with shipment_table as(
    select *
    from {{ref("silver_shipments")}})

    , order_table as(
        select *
        from {{ref("gold_fact_orders")}})

        , warehouse_table as(
            select *
            from {{ref("gold_dim_warehouse")}})

           , main_table as (
            select
            s.SHIPMENT_ID,
            s.ACTUAL_DELIVERY_DATE,
           s.EXPECTED_DELIVERY_DATE,
            s.ORDER_ID,
            s.SHIP_DATE,
             s.SHIPMENT_STATUS,
                s.SHIPPING_COST,
                    s.WAREHOUSE_ID,
                    o.ORDER_KEY,
                    o.CUSTOMER_ID,
                       o.ORDER_DATE,
                       o.ORDER_STATUS,
                          o.PRIORITY,
                        o.SHIPMENT_METHOD,
                          o.CUURENCY,
                          o.TOTAL_AMOUNT,
                         o.CUSTOMER_KEY,
                           o.NAME,
                           o.COUNTRY,
                            o.CITY,
                                o.SEGMENT,
                              o.STATUS,
                               o.DATE,
                               w.WAREHOUSE_KEy,
                               w.WAREHOUSE_NAME,
                            w.WAREHOUSE_TYPE,
                             w.CAPCITY_UNITS,
                                 w.COUNTRY as country1,
                                 w.STATUS as status1,
                                 w.city as city1
                                 from shipment_table as s
                                 left join order_table as o
                                 on s.order_id = o.order_id
                                 left join warehouse_table as w 
                                 on s.warehouse_id = w.warehouse_id)

            select
            row_number() over (order by shipment_id) as shipment_key,
           SHIPMENT_ID,
            ACTUAL_DELIVERY_DATE,
           EXPECTED_DELIVERY_DATE,
            ORDER_ID,
            SHIP_DATE,
             SHIPMENT_STATUS,
               SHIPPING_COST,
                   WAREHOUSE_ID,
                    ORDER_KEY,
                    CUSTOMER_ID,
                       ORDER_DATE,
                       ORDER_STATUS,
                          PRIORITY,
                       SHIPMENT_METHOD,
                          CUURENCY,
                          TOTAL_AMOUNT,
                        CUSTOMER_KEY,
                          NAME,
                           COUNTRY,
                           CITY,
                        SEGMENT,
                            STATUS,
                               DATE,
                               WAREHOUSE_KEy,
                               WAREHOUSE_NAME,
                           WAREHOUSE_TYPE,
                            CAPCITY_UNITS,
                                country1,
                                 status1,
                                 city1
                                 from  main_table

===============================================================================
create fact: gold_fact_supplier_performance
===============================================================================

  with supp_performance_table as (
    select *
    from {{ref("silver_supp_performance")}})

    , supplier_table as (
        select *
        from {{ref("gold_dim_suppliers")}})

    , purchase_table as (
        select *
        from {{ref("gold_fact_purchase_order")}})
 
        , main_table as (
        select
        sp.SUPPLIER_PERFORMANCE_ID,
         sp.SUPPLIER_ID,
          sp.RECEIVED_QUANTITY,
            sp.QUALITY_SCORE1,
           sp.PURCHASE_ORDER_ID,
        sp.PROMISED_DATE,
        sp.OVERALL_SCORE1,
       sp.ORDERED_QUANTITY,
         sp.EVALUATION_DATE,
         sp.DELIVERY_SCORE1,
          sp.DEFECTIVE_QUANTITY,
          sp.ACTUAL_DATE,
          s.SUPPLIER_KEY,
         s.SUPPLIER_NAME,
         s.COUNTRY,
        s.CITY,
         s.SUPPLIER_TYPE,
         s.CREATED_AT as created_at2,
           s.LEAD_TIME_DAYS,
           s.STATUS,
        s.PAYMENT_TERM,
       s.SUPPLIER_RATING1,
      p.PURCHASE_ORDER_key,
         p.PURCHASE_STATUS,
          p.ORDER_DATE,
         p.ORDERED_QUANTITY as ordered_quantity2,
          p.PROMISED_DATE as promised_date2,
           p.RECEIVED_DATE,
           p.RECEIVED_QUANTITY1,
             p.UNIT_COST,
            p.WAREHOUSE_ID,
             p.PRODUCT_ID,
            p.product_key, 
             p.P_NAME,
             p.CATEGORY,
            p.CREATED_AT,
           p.IS_ACTIVE,
            p.REC_LEVEL,
           p.SELLING_PRICE,
           p.unit_cost2,
           p.BRAND1,
           p.SUBCATEGORY1,
            p.WEIGHT_KG1
            from supp_performance_table as sp 
            left join supplier_table as s 
            on sp.supplier_id = s.supplier_id
            left join purchase_table as p 
            on sp.PURCHASE_ORDER_ID = p.PURCHASE_ORDER_ID)

            select 
            row_number() over (order by SUPPLIER_PERFORMANCE_ID) as SUPPLIER_PERFORMANCE_key,
            SUPPLIER_PERFORMANCE_ID,
         SUPPLIER_ID,
          RECEIVED_QUANTITY,
           QUALITY_SCORE1,
          PURCHASE_ORDER_ID,
        PROMISED_DATE,
        OVERALL_SCORE1,
       ORDERED_QUANTITY,
         EVALUATION_DATE,
         DELIVERY_SCORE1,
          DEFECTIVE_QUANTITY,
          ACTUAL_DATE,
         SUPPLIER_KEY,
        SUPPLIER_NAME,
        COUNTRY,
        CITY,
         SUPPLIER_TYPE,
         CREATED_AT as created_at2,
          LEAD_TIME_DAYS,
          STATUS,
        PAYMENT_TERM,
       SUPPLIER_RATING1,
      PURCHASE_ORDER_key,
         PURCHASE_STATUS,
          ORDER_DATE,
         ORDERED_QUANTITY as ordered_quantity2,
         PROMISED_DATE as promised_date2,
           RECEIVED_DATE,
          RECEIVED_QUANTITY1,
           UNIT_COST,
          PRODUCT_ID,
           product_key, 
            P_NAME,
            CATEGORY,
           CREATED_AT,
          IS_ACTIVE,
            REC_LEVEL,
           SELLING_PRICE,
           unit_cost2,
           BRAND1,
           SUBCATEGORY1,
            WEIGHT_KG1
            from main_table

===============================================================================
create fact: gold_fact_transportation
===============================================================================

  with transport_table as (
    select *
    from {{ref("silver_transportation")}})

    , shipment_table as (
        select *
        from {{ref("gold_fact_shipments")}})

        , main_table as (
        select
        t.TRANSPORTATION_ID,
        t.ARRIVAL_DATE,
         t.DEPARTURE_DATE,
       t.DESTINATION_LOCATION,
       t.DISTANCE_KM,
       t.FUEL_COST,
       t.ORIGIN_WAREHOUSE_ID,
        t.SHIPMENT_ID,
          t.TRANSPORT_COST,
       t.TRANSPORT_MODE,
      t.TRANSPORT_STATUS,
      s.shipment_key,
        s.ACTUAL_DELIVERY_DATE,
        s.EXPECTED_DELIVERY_DATE,
        s.ORDER_ID,
        s.SHIP_DATE,
        s.SHIPMENT_STATUS,
       s.SHIPPING_COST,
         s.WAREHOUSE_ID,
        s.ORDER_KEY,
        s.CUSTOMER_ID,
        s.ORDER_DATE,
        s.ORDER_STATUS,
        s.PRIORITY,
       s.CUURENCY,     
        s.TOTAL_AMOUNT,
        s.CUSTOMER_KEY,
        s.shipment_method,
        s.NAME,
       s.COUNTRY,
        s.CITY,
        s.SEGMENT,
        s.STATUS,
         s.DATE,
        s.WAREHOUSE_KEy,
        s.WAREHOUSE_NAME,
        s.WAREHOUSE_TYPE,
        s.CAPCITY_UNITS,
            s.country1,
         s.status1,
        s.city1
        from transport_table as t 
        left join shipment_table as s 
        on t.shipment_id = s.shipment_id)

        select
        row_number() over (order by transportation_id) as transport_key,
           TRANSPORTATION_ID,
        ARRIVAL_DATE,
         DEPARTURE_DATE,
       DESTINATION_LOCATION,
       DISTANCE_KM,
       FUEL_COST,
       ORIGIN_WAREHOUSE_ID,
        SHIPMENT_ID,
          TRANSPORT_COST,
       TRANSPORT_MODE,
      TRANSPORT_STATUS,
      shipment_key,
        ACTUAL_DELIVERY_DATE,
        EXPECTED_DELIVERY_DATE,
        ORDER_ID,
        SHIP_DATE,
        SHIPMENT_STATUS,
       SHIPPING_COST,
         WAREHOUSE_ID,
        ORDER_KEY,
        CUSTOMER_ID,
        ORDER_DATE,
        ORDER_STATUS,
        PRIORITY,
       CUURENCY,     
        TOTAL_AMOUNT,
        CUSTOMER_KEY,
        shipment_method,
        NAME,
       COUNTRY,
       CITY,
       SEGMENT,
        STATUS,
         DATE,
        WAREHOUSE_KEy,
        WAREHOUSE_NAME,
        WAREHOUSE_TYPE,
        CAPCITY_UNITS,
      country1,
         status1,
       city1
       from main_table

