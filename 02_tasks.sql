-- Olist: sprzedaż, kategorie i dostawy
---------------------------------------------------------------------------------------------------------------------------------------------------
-- 1. Sprzedaż miesięczna w 2017 roku
-- Zapytanie sprawdza, jak zmieniała się liczba zamówień i przychód (suma price) z miesiąca
-- na miesiąc. Wziąłem pod uwagę tylko zamówienia o statusie 'delivered'.
-- Analizuję dane z 2017, ponieważ dane z roku 2016 są szczątkowe.
---------------------------------------------------------------------------------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS purchase_month,
        COUNT(DISTINCT o.order_id) AS orders_count,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON oi.order_id = o.order_id
    WHERE o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp < '2018-01-01'
      AND o.order_status = 'delivered'
    GROUP BY purchase_month
)

SELECT
    purchase_month,
    orders_count,
    revenue,
    revenue - LAG(revenue) OVER (ORDER BY purchase_month) AS revenue_change_mom,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY purchase_month)) * 100.0
        / LAG(revenue) OVER (ORDER BY purchase_month),
    2) AS revenue_growth_pct
FROM monthly_sales
ORDER BY purchase_month;

-- Wnioski:
-- Liczba dostarczonych zamówień ogólnie rosła przez cały 2017 rok. Największe wzrosty procentowe przychodu
-- były w lutym (109,51%), marcu (53,36%), maju (43,64%) i w listopadzie (52,37%).
-- Z 750 zamówień w styczniu do 5 513 w grudniu - widać szybki rozwój platformy.
-- Szczyt przypadł na listopad (7 289 zamówień), najpewniej przez Black Friday
-- (24.11.2017). Grudzień (pomimo spadku przychodu m/m 26,50%) był drugim najlepszym
-- miesiącem, jeśli chodzi o liczbę zamówień, prawdopodobnie dzięki zakupom świątecznym.

---------------------------------------------------------------------------------------------------------------------------------------------------
-- 2. Top 10 kategorii produktów według przychodu
-- Zapytanie pokazuje kategorie, które przynoszą największy przychód wraz z liczbą sprzedanych sztuk.
-- Część produktów nie ma przypisanej kategorii (swoją decyzję opisałem pod zapytaniem).
-- Tak samo jak wcześniej, wziąłem pod uwagę tylko zamówienia o statusie 'delivered'.
---------------------------------------------------------------------------------------------------------------------------------------------------
SELECT
    COALESCE(ptr.product_category_name_english, p.product_category_name, 'unknown') AS category_name,
    COUNT(oi.order_item_id) AS items_sold,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN products p
    ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation ptr
    ON ptr.product_category_name = p.product_category_name
JOIN orders o
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY category_name
ORDER BY revenue DESC
LIMIT 10;

---------------------------------------------------------------------------------------------------------------------------------------------------
-- Dodatkowe zapytanie do sprawdzenia wpływu sprzedaży produktów bez kategorii:
--
-- SELECT
--     SUM(oi.price) FILTER (WHERE p.product_category_name IS NULL) AS revenue_from_unknown_category,
--     SUM(oi.price) AS total_revenue,
--     ROUND(
--         SUM(oi.price) FILTER (WHERE p.product_category_name IS NULL) * 100.0
--         / SUM(oi.price),
--     2) AS unknown_category_revenue_pct
-- FROM order_items oi
-- JOIN products p
--     ON p.product_id = oi.product_id
-- LEFT JOIN product_category_name_translation ptr
--     ON ptr.product_category_name = p.product_category_name
-- JOIN orders o
--     ON o.order_id = oi.order_id
-- WHERE o.order_status = 'delivered';
---------------------------------------------------------------------------------------------------------------------------------------------------
-- Produkty bez kategorii oznaczyłem jako osobną grupę 'unknown'.
-- Wnioski:
-- Największy przychód przyniosły produkty z kategorii zdrowie i uroda (ok. 1,23 mln BRL),
-- zegarki i prezenty (ok. 1,17 mln BRL) oraz tekstylia domowe (ok. 1,02 mln BRL).
-- Grupa 'unknown' to ok. 170k BRL, czyli 1,29% przychodu. Nie mieści się w top 10,
-- więc nie wpływa na ranking. Jest to jednak luka w jakości danych.
-- Moja rekomendacja: wprowadzić obowiązkowy wybór kategorii przy dodawaniu produktu.
---------------------------------------------------------------------------------------------------------------------------------------------------
-- 3. Opóźnione dostawy według stanu klienta
-- Sprawdzam, w których stanach zamówienia najczęściej docierają po przewidywanym
-- terminie dostawy (order_delivered_customer_date > order_estimated_delivery_date).
-- Niezmiennie biorę pod uwagę tylko zamówienia o statusie 'delivered'.
---------------------------------------------------------------------------------------------------------------------------------------------------
WITH state_stats AS (
    SELECT
        c.customer_state,
        COUNT(*) AS delivered_orders,
        SUM(CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
                 THEN 1 ELSE 0 END) AS late_delivery_orders,
        ROUND(AVG(o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date)
              FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date), 2) AS avg_days_late,
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date
        ) FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS median_days_late,
        MAX(o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date)
              FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS max_days_late
    FROM orders o
    JOIN customers c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)

SELECT
    customer_state,
    delivered_orders,
    late_delivery_orders,
    ROUND(late_delivery_orders::numeric / delivered_orders * 100, 2) AS late_pct,
    avg_days_late,
    median_days_late,
    max_days_late
FROM state_stats
WHERE delivered_orders >= 1000
ORDER BY late_pct DESC;

-- Moje założenia:
-- - opóźnienie liczyłem z dokładnością do dnia. Zamówienia dostarczone w dniu
--   przewidywanej dostawy potraktowałem jako terminowe.
-- - jako główną miarę długości opóźnienia przyjąłem medianę, ponieważ średnią
--   zawyżają nieliczne skrajne przypadki (do 188 dni opóźnienia).
-- - pominąłem stany z < 1000 dostarczonych zamówień.
-- Wnioski:
-- - Opóźnienia są ok. 3 razy częstsze w stanach północno-wschodnich (CE 13,8%, BA 12,2%)
--   oraz w RJ (12,1%) niż w stanach wokół São Paulo (SP 4,5%, MG 4,6%, PR 4,0%).
-- - W tych stanach spóźnione paczki spóźniają się też dłużej: mediana 7-10 dni
--   wobec 5 dni w SP, MG i PR.
---------------------------------------------------------------------------------------------------------------------------------------------------