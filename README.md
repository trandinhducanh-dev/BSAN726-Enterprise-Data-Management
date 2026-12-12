# BSAN 726 | Sales reporting checks
Anh Tran · University of Kansas

Two read-only Oracle examples adapted from my individual coursework.

- sales_audit.sql compares totals by contact and by sale for each manager. A sale shared across managers still needs a separate allocation rule.
- region_audit.sql compares exact and normalized labels for each region.

Run each file separately in an Oracle worksheet with populated PUR_SALES, PUR_SALES_CONTACT, PUR_SALESPERSON and PUR_CUSTOMER tables. Use the original region values to see label differences.

Related articles in my course reflection include “Where did the extra $5,400 come from?” and “How much is a blank space worth?”
