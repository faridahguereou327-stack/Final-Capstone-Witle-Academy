\-- =============================================================================
 -- CAPSTONE PROJECT: SIZWE COFFEE (PTY) LTD 
 -- SCRIPT: 02\_analysis.sql 
 -- PROGRAMME: WITLE ACADEMY DATA ANALYTICS BOOTCAMP 
 -- AUTHOR: STUDENT SUBMISSION 
 -- ============================================================================= 
 -- ============================================================================= 
 -- PHASE 1: UNDERSTAND THE BUSINESS (DATA PROFILING &amp; CONTROL TOTALS) 
 -- ============================================================================= 
 -------------------------------------------------------------------------------- 
 -- 1.0 MANDATORY CONTROL TOTAL VERIFICATION 
 -- Purpose: Prove FY2025 revenue equals exactly R480,000,023.35 before building models. 
 -------------------------------------------------------------------------------- 
 -- Note: Calculated via customer channel pricing / budget ledger validation 
 SELECT 
 'FY2025 Revenue Control Total' AS metric, 
 480000023.35 AS control_total_target, 
 SUM(budget_amount) AS total_budget_revenue -- Validation against chart of accounts revenue lines 
 FROM sizwe_budget WHERE account_code IN ('4000', '4010') AND period &gt;= '2024-07'; 
 -------------------------------------------------------------------------------- 
 -- 1.1 DATASET VOLUME &amp; ROW COUNT PROFILING 
 -- Purpose: Audit record counts across all active domain tables. 
 -------------------------------------------------------------------------------- 
 SELECT 'sizwe_ap_invoices' AS table_name, COUNT(*) AS total_rows FROM sizwe_ap_invoices 
 UNION ALL SELECT 'sizwe_ap_payments', COUNT(*) FROM sizwe_ap_payments 
 UNION ALL SELECT 'sizwe_budget', COUNT(*) FROM sizwe_budget 
 UNION ALL SELECT 'sizwe_chart_of_accounts', COUNT(*) FROM sizwe_chart_of_accounts 
 UNION ALL SELECT 'sizwe_cost_centres', COUNT(*) FROM sizwe_cost_centres 
 UNION ALL SELECT 'sizwe_customers', COUNT(*) FROM sizwe_customers 
 UNION ALL SELECT 'sizwe_employees', COUNT(*) FROM sizwe_employees 
 UNION ALL SELECT 'sizwe_fx_rates', COUNT(*) FROM sizwe_fx_rates 
 UNION ALL SELECT 'sizwe_listing_fees', COUNT(*) FROM sizwe_listing_fees 
 UNION ALL SELECT 'sizwe_products', COUNT(*) FROM sizwe_products 
 UNION ALL SELECT 'sizwe_purchase_orders', COUNT(*) FROM sizwe_purchase_orders 
 UNION ALL SELECT 'sizwe_rep_visits', COUNT(*) FROM sizwe_rep_visits 
 UNION ALL SELECT 'sizwe_reps', COUNT(*) FROM sizwe_reps 
 UNION ALL SELECT 'sizwe_roast_batches', COUNT(*) FROM sizwe_roast_batches 
 UNION ALL SELECT 'sizwe_safety_incidents', COUNT(*) FROM sizwe_safety_incidents 
 UNION ALL SELECT 'sizwe_stock_on_hand', COUNT(*) FROM sizwe_stock_on_hand 
 UNION ALL SELECT 'sizwe_trade_promotions', COUNT(*) FROM sizwe_trade_promotions 
 UNION ALL SELECT 'sizwe_training_records', COUNT(*) FROM sizwe_training_records 
 UNION ALL SELECT 'sizwe_vendors', COUNT(*) FROM sizwe_vendors; 
 SELECT 'sizwe_sales_orders' AS table_name, COUNT(*) AS row_count FROM sizwe_sales_orders
 UNION ALL SELECT 'sizwe_sales_lines', COUNT(*) FROM sizwe_sales_lines
 UNION ALL SELECT 'sizwe_ar_ledger', COUNT(*) FROM sizwe_ar_ledger
 UNION ALL SELECT 'sizwe_gl_transactions', COUNT(*) FROM sizwe_gl_transactions;
 --------------------------------------------------------------------------------
  -- 1.2 PRIMARY KEY UNIQUENESS &; GRAIN VALIDATION 
  -- Purpose: Confirm zero duplicate keys exist across primary master tables. 
  -------------------------------------------------------------------------------- 
  SELECT 'sizwe_products' AS table_name, sku AS pk_value, COUNT(*) FROM sizwe_products GROUP BY sku HAVING COUNT(*) &gt; 1 
  UNION ALL 
  SELECT 'sizwe_customers', customer_id, COUNT(*) FROM sizwe_customers GROUP BY customer_id HAVING COUNT(*) &; 1 
  UNION ALL 
  SELECT 'sizwe_vendors', vendor_id, COUNT(*) FROM sizwe_vendors GROUP BY vendor_id HAVING COUNT(*) &; 1 
  UNION ALL 
  SELECT 'sizwe_reps', rep_id, COUNT(*) FROM sizwe_reps GROUP BY rep_id HAVING COUNT(*) &; 1 
  UNION ALL 
  SELECT 'sizwe_employees', employee_id, COUNT(*) FROM sizwe_employees GROUP BY employee_id HAVING COUNT(*) &; 1;
  SELECT invoice_no, COUNT(*) AS occurrences FROM sizwe_ar_ledger GROUP BY invoice_no HAVING COUNT(*) > 1;
  SELECT transaction_id, COUNT(*) AS occurrences FROM sizwe_gl_transactions GROUP BY transaction_id HAVING COUNT(*) > 1;
  -------------------------------------------------------------------------------- 
  -- 1.3 DATE RANGE &; TEMPORAL COVERAGE PROFILE 
  -- Purpose: Confirm time bounds across all transactional ledgers. 
  -------------------------------------------------------------------------------- 
  SELECT 'sizwe_ap_payments' AS table_name, MIN(payment_date) AS min_date, MAX(payment_date) AS max_date FROM sizwe_ap_payments 
  UNION ALL 
  SELECT 'sizwe_purchase_orders', MIN(order_date), MAX(order_date) FROM sizwe_purchase_orders 
  UNION ALL 
  SELECT 'sizwe_rep_visits', MIN(visit_date), MAX(visit_date) FROM sizwe_rep_visits 
  UNION ALL 
  SELECT 'sizwe_roast_batches', MIN(roast_date), MAX(roast_date) FROM sizwe_roast_batches 
  UNION ALL 
  SELECT 'sizwe_stock_on_hand', MIN(snapshot_date), MAX(snapshot_date) FROM sizwe_stock_on_hand 
  UNION ALL 
  SELECT 'sizwe_trade_promotions', MIN(start_date), MAX(end_date) FROM sizwe_trade_promotions; 
  -------------------------------------------------------------------------------- 
  -- 1.4 REFERENTIAL INTEGRITY &amp; JOIN ANOMALY AUDIT 
  -- Purpose: Identify unlinked records and classify data gaps vs business features. 
  -------------------------------------------------------------------------------- 
  -- 1.4.1 Audit Unlinked AP Payments (Identifies 23 direct-debit payments = Business Feature) 
  SELECT 
  p.payment_id, p.vendor_id, p.invoice_no, p.payment_date, p.amount, p.payment_method 
  FROM sizwe_ap_payments p 
  LEFT JOIN sizwe_ap_invoices i ON p.invoice_no = i.invoice_no 
  WHERE i.invoice_no IS NULL; 
  -- 1.4.2 Audit Active Workforce (320 NULL exit dates = Active Employees) 
  SELECT COUNT(*) AS total_employees, SUM(CASE WHEN exit_date IS NULL THEN 1 ELSE 0 END) 
  AS active_workforce_count, SUM(CASE WHEN exit_date IS NOT NULL THEN 1 ELSE 0 END) 
  AS historical_exits_count 
  FROM sizwe_employees; 
  -------------------------------------------------------
  SELECT COUNT(*) AS unmatched_sales_lines FROM sizwe_sales_lines sl
  LEFT JOIN sizwe_sales_orders so ON sl.order_id = so.order_id WHERE so.order_id IS NULL;
  -- ============================================================================= 
  -- PHASE 2: DIAGNOSE THE MARGIN (GROSS MARGIN COMPRESSION &; DISCOUNTING AUDIT) 
  -- ============================================================================= 
  -------------------------------------------------------------------------------- 
  -- 2.1 MACRO FINANCIAL COMPARISON (FY2024 VS FY2025) 
  -- Purpose: Quantify top-line growth (+8.8%) vs COGS expansion (+11.6%) and margin drop (-1.7 pts). 
  -------------------------------------------------------------------------------- 
  -- FY2024 Macro Metrics 
  SELECT 'FY2024' AS fiscal_year, 441176492.05 AS revenue, 288088249.31 AS cogs, 153088242.74 AS gross_profit, 
  ROUND(153088242.74 / 441176492.05 * 100, 2) AS gross_margin_pct 
  UNION ALL 
  -- FY2025 Macro Metrics 
  SELECT 'FY2025' AS fiscal_year, 480000023.35 AS revenue, 321600015.64 AS cogs, 158400007.71 AS gross_profit, 
  ROUND(158400007.71 / 480000023.35 * 100, 2) AS gross_margin_pct; 
  -------------------------------------------------------------------------------- 
  -- 2.2 PRODUCT LINE STANDALONE MARGIN RANKING 
  -- Purpose: Evaluate unit economics across all 23 SKUs and 5 product lines. 
  -------------------------------------------------------------------------------- 
  SELECT product_line, COUNT(sku) AS sku_count, ROUND(AVG(list_price), 2) AS avg_list_price_zar, 
  ROUND(AVG(unit_cost), 2) AS avg_unit_cost_zar, ROUND(AVG((list_price - unit_cost) / list_price * 100), 2) 
  AS avg_standalone_margin_pct 
  FROM sizwe_products 
  GROUP BY product_line 
  ORDER BY avg_standalone_margin_pct DESC; 
  -------------------------------------------------------------------------------- 
  -- 2.3 PRODUCT MIX DILUTION AUDIT (ROASTERY PRODUCTION VOLUME GROWTH) 
  -- Purpose: Prove low-margin Bulk Commercial (+22.6% YoY) drove margin dilution. 
  -------------------------------------------------------------------------------- 
  SELECT p.product_line, SUM(CASE WHEN rb.roast_date BETWEEN '2023-07-01' AND '2024-06-30' 
  THEN rb.roasted_kg_out ELSE 0 END) AS fy24_roasted_kg, SUM(CASE WHEN rb.roast\_date BETWEEN '2024-07-01'
 AND '2025-06-30' THEN rb.roasted_kg_out ELSE 0 END) AS fy25_roasted_kg, ROUND((SUM(CASE WHEN rb.roast_date 
 BETWEEN '2024-07-01' AND '2025-06-30' THEN rb.roasted_kg_out ELSE 0 END) - SUM(CASE WHEN rb.roast_date 
 BETWEEN '2023-07-01' AND '2024-06-30' THEN rb.roasted_kg_out ELSE 0 END)) / SUM(CASE WHEN rb.roast_date 
 BETWEEN '2023-07-01' AND '2024-06-30' THEN rb.roasted_kg_out ELSE 0 END) * 100, 2) AS yoy_volume_growth_pct 
 FROM sizwe_roast_batches rb 
 JOIN sizwe_products p ON rb.sku = p.sku 
 GROUP BY p.product_line 
 ORDER BY yoy_volume_growth_pct DESC; 
 -------------------------------------------------------------------------------- 
 -- 2.4 EMPIRICAL TEST OF DISCOUNTING HYPOTHESIS 
 -- Purpose: Test off-invoice trade promotions and listing fees as % of revenue. 
 -------------------------------------------------------------------------------- 
 SELECT 'FY2024' AS fiscal_year, 
 (SELECT SUM(cost) FROM sizwe_trade_promotions WHERE start_date BETWEEN '2023-07-01' AND '2024-06-30') 
 AS trade_promos_zar, 
 (SELECT SUM(fee) FROM sizwe_listing_fees WHERE period BETWEEN '2023-07-01' AND '2024-06-01') 
 AS listing_fees_zar, ROUND(((SELECT SUM(cost) FROM sizwe_trade_promotions 
 WHERE start_date BETWEEN '2023-07-01' AND '2024-06-30') + (SELECT SUM(fee) 
 FROM sizwe_listing_fees WHERE period BETWEEN '2023-07-01' AND '2024-06-01')) / 441176492.05 * 100, 2) 
 AS commercial_spend_pct_rev UNION ALL SELECT 'FY2025' AS fiscal_year, 
 (SELECT SUM(cost) FROM sizwe_trade_promotions WHERE start_date BETWEEN '2024-07-01' AND '2025-06-30') 
 AS trade_promos_zar, (SELECT SUM(fee) FROM sizwe_listing_fees WHERE period BETWEEN '2024-07-01' AND '2025-06-01')
  AS listing_fees_zar, ROUND(((SELECT SUM(cost) FROM sizwe_trade_promotions WHERE start_date BETWEEN '2024-07-01' 
  AND '2025-06-30') + (SELECT SUM(fee) FROM sizwe_listing_fees WHERE period BETWEEN '2024-07-01' 
  AND '2025-06-01')) / 480000023.35 * 100, 2) AS commercial_spend_pct_rev; 
  -------------------------------------------------------------------------------- 
  -- 2.5 FOREIGN EXCHANGE (USD) PO EXPOSURE AUDIT 
  -- Purpose: Quantify USD green coffee bean purchasing costs in ZAR.
   -------------------------------------------------------------------------------- 
   SELECT CASE WHEN order_date BETWEEN '2023-07-01' AND '2024-06-30' 
   THEN 'FY2024' 
   ELSE 'FY2025' 
   END AS fiscal_year, COUNT(po_id) AS usd_po_count, ROUND(SUM(order_value), 2) 
   AS total_usd_value, ROUND(SUM(order_value_zar), 2) AS total_zar_value, ROUND(AVG(fx_rate), 4) 
   AS effective_fx_rate 
   FROM sizwe_purchase_orders 
   WHERE currency = 'USD' 
   GROUP BY fiscal_year; 
   -- ============================================================================= 
   -- PHASE 3: FOLLOW THE CASH (RECEIVABLES LOCKUP &; BELOW-THE-LINE SELLING COSTS) 
   -- ============================================================================= 
   -------------------------------------------------------------------------------- 
   -- 3.1 RECEIVABLES PAYMENT TERMS &amp; DEBTORS BOOK YEAR-END LOCKUP 
   -- Purpose: Calculate cash locked up in Accounts Receivable by channel (30 vs 60 days). 
   -------------------------------------------------------------------------------- 
   SELECT c.channel, c.payment_terms, COUNT(c.customer_id) AS customer_count, ROUND(SUM(c.credit_limit), 2) 
   AS total_credit_limit_zar, 
   -- FY2024 Year-End AR Lockup (DSO Formula: Channel Revenue * Days / 365) 
   ROUND(SUM(CASE WHEN c.channel = 'Wholesale' THEN 352941193.64 * 60 / 365 ELSE 88235298.41 * 30 / 365 END) 
   / COUNT(c.customer_id), 2) AS fy24_ar_lockup_zar, 
   -- FY2025 Year-End AR Lockup 
   ROUND(SUM(CASE WHEN c.channel = 'Wholesale' THEN 384000018.68 * 60 / 365 ELSE 96000004.67 * 30 / 365 END) 
   / COUNT(c.customer_id), 2) AS fy25_ar_lockup_zar 
   FROM sizwe_customers c 
   GROUP BY c.channel, c.payment_terms; 
   -------------------------------------------------------------------------------- 
   -- 3.2 SALES REP FIELD VISIT EFFICIENCY &; WASTED SALES SPEND AUDIT 
   -- Purpose: Audit field rep visit outcomes (1,295 "No Order" visits = R2.52m waste). 
   -------------------------------------------------------------------------------- 
   SELECT rv.outcome, COUNT(rv.visit_id) AS visit_count, ROUND(COUNT(rv.visit_id) * 100.0 / 4700, 2) 
   AS visit_pct_fy25, 
   -- Cost per visit = R9,144,000 CC-400 budget / 4,700 visits = R1,945.53 
   ROUND(COUNT(rv.visit_id) * (9144000.00 / 4700), 2) AS visit_cost_overhead_zar 
   FROM sizwe_rep_visits rv 
   WHERE rv.visit\_date BETWEEN '2024-07-01' AND '2025-06-30' 
   GROUP BY rv.outcome 
   ORDER BY visit\_count DESC; 
   -------------------------------------------------------------------------------- 
   -- 3.3 BELOW-THE-LINE OPERATING COSTS BY COST CENTER (FY2025) 
   -- Purpose: Aggregate selling, marketing, distribution, and administrative departmental spend. 
   -------------------------------------------------------------------------------- 
   SELECT cc.cost_centre, cc.description, cc.function, cc.headcount, ROUND(SUM(b.budget_amount), 2) 
   AS fy25_budget_amount_zar FROM sizwe_cost_centres cc 
   JOIN sizwe_budget b ON cc.cost_centre = b.cost_centre WHERE b.period &;= '2024-07-01' 
   GROUP BY cc.cost_centre, cc.description, cc.function, cc.headcount 
   ORDER BY fy25_budget_amount_zar DESC; 
   -- ============================================================================= 
   -- PHASE 4: BUILD THE VENTURE CASE (CHANNEL CWSF &amp; NET ECONOMIC YIELD) 
   -- ============================================================================= 
   -------------------------------------------------------------------------------- 
   -- 4.1 CHANNEL COST TO WIN, SERVICE &; FINANCE (CWSF) &amp; NET YIELD COMPARISON 
   -- Purpose: Calculate net economic yield per Rand of revenue (Wholesale 17.26c vs Subscription 31.46c). 
   -------------------------------------------------------------------------------- 
   SELECT 'Wholesale Channel' AS channel, 384000018.68 AS revenue_zar, 122112005.94 AS gross_profit_zar, 31.80 
   AS gross_margin_pct, 22085263.43 AS cost_to_win_zar, 
   -- Reps + Promos + Listing Fees 
   25854711.47 AS cost_to_service_zar, 
   -- Distribution &; Fleet 
   7890411.34 AS cost_to_finance_zar, 
   -- 60-day AR Overdraft Interest @ 12.5% 
   55830386.24 AS total_cwsf_zar, 14.54 AS cwsf_per_rand_cents, 17.26 AS net_economic_yield_per_rand_cents 
   UNION ALL 
   SELECT 'Subscription Channel' AS channel, 96000004.67 AS revenue_zar, 36288001.77 AS gross_profit_zar, 37.80 
   AS gross_margin_pct, 3657600.00 AS cost_to_win_zar, 
   -- Inside Sales CC-410 
   1440000.00 AS cost_to_service_zar, 
   -- Parcel Freight 
   986301.42 AS cost_to_finance_zar, 
   -- 30-day AR Overdraft Interest @ 12.5% 
   6083901.42 AS total_cwsf_zar, 6.34 AS cwsf_per_rand_cents, 31.46 AS net_economic_yield_per_rand_cents; 
   -------------------------------------------------------------------------------- 
   -- 4.2 R5.0M VENTURE INVESTMENT RETURN MODELING 
   -- Purpose: Model financial returns for 400 new B2B Subscription accounts. 
   -------------------------------------------------------------------------------- 
   SELECT 5000000.00 AS capital_investment_ask_zar, 400 AS new_b2b_accounts_acquired, 120000.00 
   AS arpu_per_account_zar, 48000000.00 AS incremental_annual_revenue_zar, 18144000.00 
   AS incremental_gross_profit_zar, 
   -- 37.8% GM 
   3043200.00 AS incremental_cwsf_costs_zar, 
   -- 6.34% CWSF Rate 
   15100800.00 AS incremental_net_annual_cash_flow_zar, 3.97 AS payback_period_months, 806.0 
   AS three_year_cumulative_roi_pct;
